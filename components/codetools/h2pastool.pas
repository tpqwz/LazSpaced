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
    A tool to help converting C header files to pascal bindings.
    
    enum            ->  enum
    int i           ->  var i: integer
    struct          ->  var plus record
    union           ->  var plus record case
    typedef         ->  type
    void func()     -> procedure
    int func()      -> function
    implicit types  -> explicit types
    #ifdef,if,ifndef,undef,elif,else,endif
                    ->  $ifdef,if,ifndef,...
    #define macroname
                    -> $define macroname
    #define macroname constant
                    -> const macroname = constant
    simplifies conditional directives (e.g. deletes #ifdef nonexisting)
}
(*
  ToDos:
    add comments for skipped items
    insert auto generated types in front of current node
    c comments
    const char a; -> const a: char;
    #define name value  ->  alias  (const, var, type, proc)
    more complex expressions and statements

A basic record type definition in C is

  struct structname { <struct_definition> };

The full name of this type is "struct structname". If you want to avoid typing the extra "struct" everywhere, you can create an alias for the type name using typedef:

  typedef struct structname aliasname;

You can combine both statements into one:

  typedef struct structname { <struct_definition> } aliasname;

You can also create multiple type aliases using a single typedef statement:

  typedef struct structname aliasname, anotheraliasname;
  typedef struct structname { <struct_definition> } aliasname, anotheraliasname; // same as line above

You can also create pointer type names at the same time:

  typedef struct structname aliasname, anotheraliasname, *pointeraliasname;
  typedef struct structname { <struct_definition> } aliasname, anotheraliasname, *pointeraliasname; // same as line above
  typedef struct structname aliasname, anotheraliasname; typedef aliasname *pointeraliasname; // same as line above

If you want to declare a variable whose type is a struct, it works the same as with any other C type: the type definition/name followed by the variable name (and in case of multiple variables, those are in turn separated by commas).

  struct structname structvar1, *structvar2;
  aliasname structvar1, *strucvar2; // same as line above
  aliasname structvar1; pointeraliasname structvar2; // same as line above
  struct structname { <struct_definition> } structvar1, *structvar2; // same as line above

It is also possible to define anonymous structs (without any identifier following the "struct" keyword). In that case it should either be used in a variable definition, or in a typedef declaration. Otherwise the statement has no meaning, since there is no way to refer to that struct definition later on:

struct { <struct_definition> }; // no meaning: does not define a variable, and no name to refer to the type again in later declarations; gcc will warn
struct { <struct_definition> } structvar; // same as "var structvar: record <struct_definition> end;"
typedef struct { <struct_definition> } aliasname; // same as *** above, except that you can only use "aliasname" to refer to this type, rather than also "struct structname"

*)
unit H2PasTool

{$mode objfpc}
{$H+}

{off $DEFINE VerboseH2PasTool}

interface

// LazUtils
// Codetools
uses Classes , SysUtils , AVL_Tree , AvgLvlTree , FileProcs , BasicCodeTools , CCodeParserTool , NonPascalCodeTools , KeywordFuncLists , CodeCache , CodeTree , CodeAtom

const
    DefaultMaxPascalIdentLen = 70

    h2pdnBase = 1000
    h2pdnNone = 0 + h2pdnBase
    h2pdnRoot = 1 + h2pdnBase

    h2pdnDefine = 11 + h2pdnBase
    h2pdnUndefine = 12 + h2pdnBase

    h2pdnIf = 21 + h2pdnBase
    h2pdnIfDef = 22 + h2pdnBase
    h2pdnIfNDef = 23 + h2pdnBase
    h2pdnElseIf = 24 + h2pdnBase
    h2pdnElse = 25 + h2pdnBase
    h2pdnEndIf = 26 + h2pdnBase

    h2pdnError = 31 + h2pdnBase

type
    { TH2PBaseNode }

    TH2PBaseNode = class:
        public
        Parent , FirstChild , LastChild , NextBrother , PriorBrother : TH2PBaseNode
        function Next : TH2PBaseNode
        function NextSkipChilds : TH2PBaseNode
        function Prior : TH2PBaseNode
        function HasAsParent ( Node : TH2PBaseNode ) : boolean
        function HasAsChild ( Node : TH2PBaseNode ) : boolean
        function GetLevel : integer
        function DescAsString ( CTool : TCCodeParserTool = nil ) : string; virtual; abstract;
        procedure ConsistencyCheck; virtual;
        procedure WriteDebugReport ( const Prefix : string ; WithChildren : boolean ; CTool : TCCodeParserTool = nil ); virtual;

    TH2PNode = class

    { TH2PDirectiveNode }

    TH2PDirectiveNode = class ( TH2PBaseNode ):
        public
        H2PNode : TH2PNode
        Desc : TCodeTreeNodeDesc
        // e.g. h2pdnDefine
        MacroName : string
        // ifdef, ifndef, undef, define
        MacroParams : string
        // define
        Expression : string
        // if, elseif, define, error
        function DescAsString ( CTool : TCCodeParserTool = nil ) : string; override;

    { TH2PNode }

    TH2PNode = class ( TH2PBaseNode ):
        public
        PascalName : string
        CName : string
        CNode : TCodeTreeNode
        PascalDesc : TCodeTreeNodeDesc
        PascalCode : string
        NormalizedPascalCode : string
        Directive : TH2PDirectiveNode
        function DescAsString ( CTool : TCCodeParserTool = nil ) : string; override;

    { TH2PTree }

    TH2PTree = class:
        private
        FNodeCount : integer
        procedure Unbind ( Node : TH2PBaseNode )
        public
        Root : TH2PBaseNode
        LastRoot : TH2PBaseNode
        constructor Create
        destructor Destroy; override;
        procedure Clear
        property NodeCount : integer read FNodeCount
        procedure DeleteNode ( ANode : TH2PBaseNode )
        procedure AddNodeAsLastChild ( ParentNode , ANode : TH2PBaseNode )
        procedure AddNodeAsPreLastChild ( ParentNode , ANode : TH2PBaseNode )
        procedure AddNodeInFrontOf ( NextBrotherNode , ANode : TH2PBaseNode )
        procedure MoveChildsInFront ( ANode : TH2PBaseNode )
        function ContainsNode ( ANode : TH2PBaseNode ) : boolean
        procedure ConsistencyCheck
        procedure WriteDebugReport ( WithChildren : boolean )

    // never seen
    // set to a specific value e.g. by $Define or by $IfDef
    // undefined e.g. by $Undef
    // value depends on complex expressions. e.g. {$if A or B}.
    TH2PMacroStatus = ( hmsUnknown , hmsDefined , hmsUndefined , hmsComplex )

    TH2PMacroStats = class:
        public
        Name : string
        Value : string
        Status : TH2PMacroStatus
        LastDefineNode : TH2PNode
        // define or undef node
        LastReadNode : TH2PNode
        // if node

    TIgnoreCSourcePart = ( icspInclude )
    TIgnoreCSourceParts = set of TIgnoreCSourcePart

    { TH2PasTool }

    TH2PasTool = class:
        private
        FCNames : TAVLTree
        // tree of TH2PNode sorted for CName
        FCurDirectiveNode : TH2PDirectiveNode
        FCurIndentStr : string
        FCurPasSection : TCodeTreeNodeDesc
        FCurPasStream : TStream
        FDefines : TStringToStringTree
        FDisableUnusedDefines : boolean
        FIgnoreCParts : TIgnoreCSourceParts
        FPascalNames : TAVLTree
        // tree of TH2PNode sorted for PascalName
        FPredefinedCTypes : TStringToStringTree
        FRemoveDisabledDirectives : boolean
        FSimplifyExpressions : boolean
        FSourceName : string
        FUndefines : TStringToStringTree
        FUseExternal : boolean
        // converting C nodes to H2P nodes
        function ConvertStruct ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ) : TH2PNode
        procedure ConvertVariable ( CNode : TCodeTreeNode ; ParentNode : TH2PNode )
        function ConvertEnumBlock ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ) : TH2PNode
        procedure ConvertFunction ( CNode : TCodeTreeNode ; ParentNode : TH2PNode )
        procedure ConvertFuncParameter ( CNode : TCodeTreeNode ; ParentNode : TH2PNode )
        procedure ConvertTypedef ( CNode : TCodeTreeNode ; ParentNode : TH2PNode )
        procedure ConvertDirective ( CNode : TCodeTreeNode ; ParentNode : TH2PNode )
        function ConvertCToPascalDirectiveExpression ( const CCode : string ; StartPos , EndPos : integer ; out PasExpr : string ; out ErrorPos : integer ; out ErrorMsg : string ) : boolean

        // writing pascal
        procedure WriteStr ( const Line : string )
        procedure WriteLnStr ( const Line : string )
        procedure W ( const aStr : string )
        // write indent + aStr + lineend
        procedure IncIndent
        procedure DecIndent
        procedure SetPasSection ( NewSection : TCodeTreeNodeDesc )
        procedure WriteGlobalVarNode ( H2PNode : TH2PNode )
        procedure WriteGlobalTypeNode ( H2PNode : TH2PNode )
        procedure WriteGlobalConstNode ( H2PNode : TH2PNode )
        procedure WriteGlobalProcedureNode ( H2PNode : TH2PNode )
        procedure WriteGlobalEnumerationTypeNode ( H2PNode : TH2PNode )
        procedure WriteGlobalRecordTypeNode ( H2PNode : TH2PNode )
        procedure WriteDirectiveNode ( DirNode : TH2PDirectiveNode )
        function CreateDirectiveValue ( const s : string ) : string

        // simplification
        procedure SimplifyUndefineDirective ( Node : TH2PDirectiveNode ; var NextNode : TH2PDirectiveNode ; var Changed : boolean )
        procedure SimplifyDefineDirective ( Node : TH2PDirectiveNode ; var NextNode : TH2PDirectiveNode ; var Changed : boolean )
        procedure SimplifyIfDirective ( Node : TH2PDirectiveNode ; Expression : string ; var NextNode : TH2PDirectiveNode ; var Changed : boolean )
        function SimplifyIfDirectiveExpression ( var Expression : string ) : boolean
        procedure SimplifyMacroRedefinition ( var Node : TH2PDirectiveNode ; const NewValue : string ; NewStatus : TH2PMacroStatus ; var NextNode : TH2PDirectiveNode ; var Changed : boolean )
        procedure SimplifyUnusedDefines ( Changed : boolean )
        function MacroValueIsConstant ( Node : TH2PDirectiveNode ; out PasType , PasExpression : string ) : boolean
        procedure DeleteDirectiveNode ( Node : TH2PDirectiveNode ; DeleteChilds : boolean ; AdaptNeighborhood : boolean )
        procedure DeleteH2PNode ( Node : TH2PNode )
        public
        Tree : TH2PTree
        // TH2PNode
        DirectivesTree : TH2PTree
        // TH2PDirectiveNode
        CTool : TCCodeParserTool
        Macros : TAVLTree
        // tree of TH2PMacroStats
        function Convert ( CCode , PascalCode : TCodeBuffer ) : boolean
        procedure BuildH2PTree ( ParentNode : TH2PNode = nil ; StartNode : TCodeTreeNode = nil )
        function FindEnclosingIFNDEF ( CCode : TCodeBuffer ) : TCodeTreeNode
        procedure UndefineEnclosingIFNDEF ( CCode : TCodeBuffer )
        procedure SimplifyDirectives
        procedure WritePascal ( PascalCode : TCodeBuffer )
        procedure WritePascalToStream ( s : TStream )

        function GetSimplePascalTypeOfCVar ( CVarNode : TCodeTreeNode ) : string
        function GetSimplePascalTypeOfCParameter ( CParamNode : TCodeTreeNode ) : string
        function GetSimplePascalTypeOfTypeDef ( TypeDefNode : TCodeTreeNode ) : string
        function GetSimplePascalResultTypeOfCFunction ( CFuncNode : TCodeTreeNode ) : string
        function ConvertSimpleCTypeToPascalType ( CType : string ; UseSingleIdentifierAsDefault : boolean ) : string

        function CreateH2PNode ( var PascalName : string ; const CName : string ; CNode : TCodeTreeNode ; PascalDesc : TCodeTreeNodeDesc ; const PascalCode : string ; ParentNode : TH2PNode = nil ; IsGlobal : boolean = true ; InsertAsPreLast : boolean = false ) : TH2PNode
        function CreateAutoGeneratedH2PNode ( var PascalName : string ; CNode : TCodeTreeNode ; PascalDesc : TCodeTreeNodeDesc ; const PascalCode : string ; ParentNode : TH2PNode ; IsGlobal : boolean ; InsertAsPreLast : boolean ) : TH2PNode
        function CreateH2PNodeForComplexType ( CNode : TCodeTreeNode ; CreateIfNotExists : boolean ; InsertAsPreLast : boolean ) : TH2PNode
        function CreatePascalNameFromCCode ( const CCode : string ; StartPos : integer = 1 ; EndPos : integer = - 1 ) : string
        function CreateUniquePascalName ( const CName : string ) : string
        function FindH2PNodeWithPascalName ( const PascalName : string ) : TH2PNode
        function FindH2PNodeWithCName ( const CName : string ) : TH2PNode

        function CreateH2PDirectiveNode ( H2PNode : TH2PNode ; Desc : TCodeTreeNodeDesc ) : TH2PDirectiveNode

        procedure WriteDebugReport
        procedure WriteH2PNodeReport
        procedure WriteH2PDirectivesNodeReport
        constructor Create
        destructor Destroy; override;
        procedure Clear
        property PredefinedCTypes : TStringToStringTree read FPredefinedCTypes
        property IgnoreCParts : TIgnoreCSourceParts read FIgnoreCParts write FIgnoreCParts
        property SourceName : string read FSourceName write FSourceName
        property UseExternal : boolean read FUseExternal write FUseExternal
        // use external instad of public

        // directives
        property SimplifyExpressions : boolean read FSimplifyExpressions write FSimplifyExpressions
        property DisableUnusedDefines : boolean read FDisableUnusedDefines write FDisableUnusedDefines
        property RemoveDisabledDirectives : boolean read FRemoveDisabledDirectives write FRemoveDisabledDirectives
        property Defines : TStringToStringTree read FDefines
        property Undefines : TStringToStringTree read FUndefines
        // undefines take precedence over defines
        procedure AddCommonCDefines

        // macros - temporary values - use Defines and Undefines
        procedure ResetMacros
        procedure ClearMacros
        procedure InitMacros
        function FindMacro ( const MacroName : string ; CreateIfNotExists : boolean = false ) : TH2PMacroStats
        function DefineMacro ( const MacroName , AValue : string ; DefineNode : TH2PNode ) : TH2PMacroStats
        // use Defines instead
        function UndefineMacro ( const MacroName : string ; UndefineNode : TH2PNode ) : TH2PMacroStats
        // use Undefines instead
        procedure MarkMacrosAsRead ( Node : TH2PNode ; const Src : string ; StartPos : integer = 1 ; EndPos : integer = - 1 )
        function MarkMacroAsRead ( const MacroName : string ; Node : TH2PNode ) : TH2PMacroStats
        // use Undefines instead

function DefaultPredefinedCTypes : TStringToStringTree
// types in unit ctypes

function CompareH2PNodePascalNames ( Data1 , Data2 : Pointer ) : integer
function CompareStringWithH2PNodePascalName ( AString , ANode : Pointer ) : integer
function CompareH2PNodeCNames ( Data1 , Data2 : Pointer ) : integer
function CompareStringWithH2PNodeCName ( AString , ANode : Pointer ) : integer
function CompareH2PMacroStats ( Data1 , Data2 : Pointer ) : integer
function ComparePCharWithH2PMacroStats ( Name , MacroStats : Pointer ) : integer

function H2PDirectiveNodeDescriptionAsString ( Desc : TCodeTreeNodeDesc ) : string

implementation

var
    InternalPredefinedCTypes : TStringToStringTree = nil
    // types in unit ctypes

function DefaultPredefinedCTypes : TStringToStringTree:
    if InternalPredefinedCTypes = nil then:
        InternalPredefinedCTypes := TStringToStringTree . Create ( true )
        with InternalPredefinedCTypes do:
            // int
            Add ( 'int' , 'cint' )
            Add ( 'int*' , 'pcint' )
            Add ( 'signed int' , 'csint' )
            Add ( 'signed int*' , 'pcsint' )
            Add ( 'unsigned int' , 'cuint' )
            Add ( 'unsigned int*' , 'pcuint' )
            // ToDo: signed -> cint
            // ToDo: unsigned -> cuint
            // short
            Add ( 'short' , 'cshort' )
            Add ( 'short*' , 'pcshort' )
            Add ( 'signed short' , 'csshort' )
            Add ( 'signed short*' , 'pcsshort' )
            Add ( 'unsigned short' , 'cushort' )
            Add ( 'unsigned short*' , 'pcushort' )
            Add ( 'short int' , 'cshort' )
            Add ( 'short int*' , 'pcshort' )
            Add ( 'signed short int' , 'csshort' )
            Add ( 'signed short int*' , 'pcsshort' )
            Add ( 'short signed int' , 'csshort' )
            Add ( 'short signed int*' , 'pcsshort' )
            Add ( 'short unsigned int' , 'cushort' )
            Add ( 'short unsigned int*' , 'pcushort' )
            // int8
            Add ( 'int8' , 'cint8' )
            Add ( 'int8*' , 'pcint8' )
            Add ( 'int8_t' , 'cint8' )
            Add ( 'int8_t*' , 'pcint8' )
            Add ( 'unsigned int8' , 'cuint8' )
            Add ( 'unsigned int8*' , 'pcuint8' )
            Add ( 'uint8_t' , 'cuint8' )
            Add ( 'uint8_t*' , 'pcuint8' )
            // int16
            Add ( 'int16' , 'cint16' )
            Add ( 'int16*' , 'pcint16' )
            Add ( 'int16_t' , 'cint16' )
            Add ( 'int16_t*' , 'pcint16' )
            Add ( 'unsigned int16' , 'cuint16' )
            Add ( 'unsigned int16*' , 'pcuint16' )
            Add ( 'uint16_t' , 'cuint16' )
            Add ( 'uint16_t*' , 'pcuint16' )
            // int32
            Add ( 'int32' , 'cint32' )
            Add ( 'int32*' , 'pcint32' )
            Add ( 'int32_t' , 'cint32' )
            Add ( 'int32_t*' , 'pcint32' )
            Add ( 'unsigned int32' , 'cuint32' )
            Add ( 'unsigned int32*' , 'pcuint32' )
            Add ( 'uint32_t' , 'cuint32' )
            Add ( 'uint32_t*' , 'pcuint32' )
            // int64
            Add ( 'int64' , 'cint64' )
            Add ( 'int64*' , 'pcint64' )
            Add ( 'int64_t' , 'cint64' )
            Add ( 'int64_T*' , 'pcint64' )
            Add ( 'unsigned int64' , 'cuint64' )
            Add ( 'unsigned int64*' , 'pcuint64' )
            Add ( 'uint64_t' , 'cuint64' )
            Add ( 'uint64_t*' , 'pcuint64' )
            // long
            Add ( 'long' , 'clong' )
            Add ( 'long*' , 'pclong' )
            Add ( 'signed long' , 'cslong' )
            Add ( 'signed long*' , 'pcslong' )
            Add ( 'unsigned long' , 'culong' )
            Add ( 'unsigned long*' , 'pculong' )
            Add ( 'long int' , 'clong' )
            Add ( 'long int*' , 'pclong' )
            Add ( 'signed long int' , 'cslong' )
            Add ( 'signed long int*' , 'pcslong' )
            Add ( 'long signed int' , 'cslong' )
            Add ( 'long signed int*' , 'pcslong' )
            Add ( 'unsigned long int' , 'culong' )
            Add ( 'unsigned long int*' , 'pculong' )
            Add ( 'long unsigned int' , 'culong' )
            Add ( 'long unsigned int*' , 'pculong' )
            // long long
            Add ( 'long long' , 'clonglong' )
            Add ( 'long long*' , 'pclonglong' )
            Add ( 'signed long long' , 'cslonglong' )
            Add ( 'signed long long*' , 'pcslonglong' )
            Add ( 'unsigned long long' , 'culonglong' )
            Add ( 'unsigned long long*' , 'pculonglong' )
            // bool
            Add ( 'bool' , 'cbool' )
            Add ( 'bool*' , 'pcbool' )
            // char
            Add ( 'char' , 'cchar' )
            Add ( 'char*' , 'pcchar' )
            Add ( 'signed char' , 'cschar' )
            Add ( 'signed char*' , 'pcschar' )
            Add ( 'unsigned char' , 'cuchar' )
            Add ( 'unsigned char*' , 'pcuchar' )
            // float
            Add ( 'float' , 'cfloat' )
            Add ( 'float*' , 'pcfloat' )
            // double
            Add ( 'double' , 'cdouble' )
            Add ( 'double*' , 'pcdouble' )
            Add ( 'long double' , 'clongdouble' )
            Add ( 'long double*' , 'pclongdouble' )
            // void
            Add ( 'void*' , 'pointer' )
            // size_t
            Add ( 'size_t' , 'PtrUInt' )
    Result := InternalPredefinedCTypes

function CompareH2PNodePascalNames ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( TH2PNode ( Data1 ) . PascalName ) , PChar ( TH2PNode ( Data2 ) . PascalName ) )

function CompareStringWithH2PNodePascalName ( AString , ANode : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( AString ) , PChar ( TH2PNode ( ANode ) . PascalName ) )

function CompareH2PNodeCNames ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareIdentifiersCaseSensitive ( PChar ( Pointer ( TH2PNode ( Data1 ) . CName ) ) , PChar ( Pointer ( TH2PNode ( Data2 ) . CName ) ) )

function CompareStringWithH2PNodeCName ( AString , ANode : Pointer ) : integer:
    Result := CompareIdentifiersCaseSensitive ( PChar ( AString ) , PChar ( Pointer ( TH2PNode ( ANode ) . CName ) ) )

function CompareH2PMacroStats ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( TH2PMacroStats ( Data1 ) . Name ) , PChar ( TH2PMacroStats ( Data2 ) . Name ) )

function ComparePCharWithH2PMacroStats ( Name , MacroStats : Pointer ) : integer:
    Result := CompareIdentifiers ( Name , PChar ( TH2PMacroStats ( MacroStats ) . Name ) )

function H2PDirectiveNodeDescriptionAsString ( Desc : TCodeTreeNodeDesc ) : string:
    case Desc of:
        h2pdnNone:
            Result := 'none'
        h2pdnRoot:
            Result := 'root'

        h2pdnDefine:
            Result := 'Define'
        h2pdnUndefine:
            Result := 'Undef'

        h2pdnIf:
            Result := 'If'
        h2pdnIfDef:
            Result := 'IfDef'
        h2pdnIfNDef:
            Result := 'IfNDef'
        h2pdnElseIf:
            Result := 'ElseIf'
        h2pdnElse:
            Result := 'Else'
        h2pdnEndIf:
            Result := 'EndIf'

        h2pdnError:
            Result := 'Error'

        else:
            Result := '?(' + IntToStr ( Desc ) + ')'

{ TH2PasTool }

function TH2PasTool . ConvertStruct ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ) : TH2PNode:
    var
        CurName : String
        CurCName : String
        ChildCNode : TCodeTreeNode
    Result := nil
    CurName := CTool . ExtractStructName ( CNode )
    if CurName = '' then:
        // this is an anonymous struct -> ignore
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertStruct SKIPPING anonymous struct at ' , CTool . CleanPosToStr ( CNode . StartPos ) ] )
        {$ENDIF}
    else:
        // this struct has a name
        // create a type
        CurCName := CurName
        Result := CreateH2PNode ( CurName , CurCName , CNode , ctnRecordType , '' , nil , ParentNode = nil )
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertStruct ADDED ' , Result . DescAsString ( CTool ) ] )
        {$ENDIF}
        // build recursively
        ChildCNode := CNode . FirstChild
        while ( ChildCNode <> nil ) do:
            if ( ChildCNode . Desc = ccnSubDefs ) and ( ChildCNode . FirstChild <> nil ) then:
                BuildH2PTree ( Result , ChildCNode . FirstChild )
            ChildCNode := ChildCNode . NextBrother

procedure TH2PasTool . ConvertVariable ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ):
    var
        CurName : String
        TypeH2PNode : TH2PNode
        {%H-}
        CurType : String
        SimpleType : String
        {%H-}
        H2PNode : TH2PNode
        SubTypeName : String
        CurCName : String
    if ( CNode . FirstChild <> nil ) and ( CNode . FirstChild . Desc = ccnUnion ) then:
        CurName := CTool . ExtractDefinitionName ( CNode )
        if ( ParentNode <> nil ) and ( ParentNode . PascalDesc = ctnRecordType ) then:
            // create a pascal 'record case'
            CurCName := CurName
            TypeH2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnRecordCase , '' , ParentNode , false )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertVariable added record case for nested union' ] )
            {$ENDIF}
            // build recursively the record cases
            if CNode . FirstChild . FirstChild <> nil then:
                BuildH2PTree ( TypeH2PNode , CNode . FirstChild . FirstChild )
        else if ( CurName <> '' ) and ( ParentNode = nil ) then:
            // this union has a name
            // create a record type
            SubTypeName := 'T' + CurName
            TypeH2PNode := CreateH2PNode ( SubTypeName , '' , CNode , ctnRecordCase , '' , nil , true )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertVariable added record type for union: ' , TypeH2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
            // build recursively
            if CNode . FirstChild . FirstChild <> nil then:
                BuildH2PTree ( TypeH2PNode , CNode . FirstChild . FirstChild )
            // create variable
            CurName := CTool . ExtractUnionName ( CNode )
            CurCName := CurName
            H2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnVarDefinition , TypeH2PNode . PascalName , nil , ParentNode = nil )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertVariable added variable for union: ' , H2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
        else:
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertVariable SKIPPING union variable at ' , CTool . CleanPosToStr ( CNode . StartPos ) ] )
            {$ENDIF}
    else:
        CurName := CTool . ExtractDefinitionName ( CNode )
        SimpleType := GetSimplePascalTypeOfCVar ( CNode )
        if SimpleType = '' then:
            // this variable has a complex type
            TypeH2PNode := CreateH2PNodeForComplexType ( CNode , true , ParentNode <> nil )
            if TypeH2PNode <> nil then:
                SimpleType := TypeH2PNode . PascalName
        if CurName <> '' then:
            if SimpleType <> '' then:
                CurCName := CurName
                H2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnVarDefinition , SimpleType , ParentNode , ParentNode = nil )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertVariable CurName=' , CurName , ' ' , H2PNode . PascalName ] )
                DebugLn ( [ 'TH2PasTool.ConvertVariable added: ' , H2PNode . DescAsString ( CTool ) ] )
                {$ENDIF}
            else:
                CurType := CTool . ExtractDefinitionType ( CNode )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertVariable SKIPPING Variable Name="' , CurName , '" Type="' , CurType , '"' ] )
                {$ENDIF}

function TH2PasTool . ConvertEnumBlock ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ) : TH2PNode:
    var
        CurName : String
        CurValue : String
        {%H-}
        H2PNode : TH2PNode
        CurCName : String
    CurName := CTool . ExtractEnumBlockName ( CNode )
    if CurName = '' then:
        // this is an anonymous enum block => auto generate a name
        CurName := CreatePascalNameFromCCode ( CTool . Src , CNode . StartPos , CNode . EndPos )
        Result := CreateAutoGeneratedH2PNode ( CurName , CNode , ctnEnumerationType , '' , nil , true , ParentNode <> nil )
    else:
        // this enum block has a name
        CurCName := CurName
        Result := CreateH2PNode ( CurName , CurCName , CNode , ctnEnumerationType , '' , nil , true )
    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.ConvertEnumBlock added: ' , Result . DescAsString ( CTool ) ] )
    {$ENDIF}

    CNode := CNode . FirstChild
    while CNode <> nil do:
        if CNode . Desc = ccnEnumID then:
            CurName := CTool . ExtractEnumIDName ( CNode )
            CurValue := CTool . ExtractEnumIDValue ( CNode )
            CurCName := CurName
            H2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnEnumIdentifier , CurValue , Result , true )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertEnumBlock added: ' , H2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
        CNode := CNode . NextBrother

procedure TH2PasTool . ConvertFunction ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ):
    var
        CurName : String
        {%H-}
        CurType : String
        SimpleType : String
        IsPointerToFunction : Boolean
        Ok : Boolean
        StatementNode : TCodeTreeNode
        TypeH2PNode : TH2PNode
        H2PNode : TH2PNode
        SubTypeName : String
        ParamsNode : TCodeTreeNode
        CurCName : String
    CurName := CTool . ExtractFunctionName ( CNode )
    CurType := CTool . ExtractFunctionResultType ( CNode )
    SimpleType := GetSimplePascalResultTypeOfCFunction ( CNode )
    IsPointerToFunction := CTool . IsPointerToFunction ( CNode )
    StatementNode := nil
    Ok := true
    if ( CNode . LastChild <> nil ) and ( CNode . LastChild . Desc = ccnStatementBlock ) then:
        StatementNode := CNode . LastChild
    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.ConvertFunction Function Name="' , CurName , '" ResultType="' , CurType , '" SimpleType=' , SimpleType , ' HasStatements=' , StatementNode <> nil , ' IsPointer=' , IsPointerToFunction , ' ParentNode=' , ParentNode <> nil ] )
    {$ENDIF}
    if StatementNode <> nil then:
        // this function has a body
        Ok := false
    if Ok and ( SimpleType = '' ) then:
        // this function has a complex result type
        TypeH2PNode := CreateH2PNodeForComplexType ( CNode , true , ParentNode <> nil )
        if TypeH2PNode <> nil then:
            SimpleType := TypeH2PNode . PascalName
        else:
            Ok := false

    if Ok then:
        if IsPointerToFunction then:
            // create proc type
            ParamsNode := CTool . GetFunctionParamListNode ( CNode )
            SubTypeName := CreatePascalNameFromCCode ( CurName + CTool . ExtractFunctionParamList ( CNode ) )
            TypeH2PNode := CreateAutoGeneratedH2PNode ( SubTypeName , ParamsNode , ctnProcedureType , SimpleType , nil , true , ParentNode <> nil )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertFunction function type added: ' , TypeH2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
            // create variable
            CurCName := CurName
            H2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnVarDefinition , SubTypeName , ParentNode , ParentNode = nil )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertFunction variable added: ' , H2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
            // build parameters recursively
            if ParamsNode . FirstChild <> nil then:
                BuildH2PTree ( TypeH2PNode , ParamsNode . FirstChild )
        else:
            // create proc
            CurCName := CurName
            H2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnProcedure , SimpleType , nil , true )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertFunction function added: ' , H2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
            // build parameters recursively
            if CNode . FirstChild <> nil then:
                BuildH2PTree ( H2PNode )
    else:
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertFunction SKIPPING Function Name="' , CurName , '" Type="' , CurType , '" at ' , CTool . CleanPosToStr ( CNode . StartPos ) ] )
        {$ENDIF}

procedure TH2PasTool . ConvertFuncParameter ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ):
    var
        CurName : String
        CurType : String
        SimpleType : String
        TypeH2PNode : TH2PNode
        {%H-}
        H2PNode : TH2PNode
        CurCName : String
    CurName := CTool . ExtractParameterName ( CNode )
    CurType := CTool . ExtractParameterType ( CNode )
    if CurType = 'void' then:
        // for example int f(void) is a function without params
        exit
    SimpleType := GetSimplePascalTypeOfCParameter ( CNode )
    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.ConvertFuncParameter Parameter: Name="' , CurName , '" Type="' , CurType , '" SimpleType="' , SimpleType , '"' ] )
    {$ENDIF}
    if SimpleType = '' then:
        // this variable has a complex type
        TypeH2PNode := CreateH2PNodeForComplexType ( CNode , true , true )
        if TypeH2PNode <> nil then:
            SimpleType := TypeH2PNode . PascalName
    if SimpleType <> '' then:
        CurCName := CurName
        H2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnVarDefinition , SimpleType , ParentNode , false )
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertFuncParameter added: ' , H2PNode . DescAsString ( CTool ) ] )
        {$ENDIF}
    else:
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertFuncParameter SKIPPING parameter Name="' , CurName , '" Type="' , CurType , '" at ' , CTool . CleanPosToStr ( CNode . StartPos ) ] )
        {$ENDIF}

procedure TH2PasTool . ConvertTypedef ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ):
    var
        CurName : String
        ChildNode : TCodeTreeNode
        {%H-}
        CurType : String
        TypeH2PNode : TH2PNode
        IsPointerToFunction : Boolean
        SimpleType : String
        H2PNode : TH2PNode
        CurCName : String
        CurValue : String
        SubChildNode : TCodeTreeNode
        TypeNode : TCodeTreeNode
        SubTypeName : String
    if CNode . FirstChild = nil then:
        exit
    CurName := CTool . ExtractTypedefName ( CNode )
    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.ConvertTypedef Typedef name="' , CurName , '"' ] )
    {$ENDIF}
    ChildNode := CNode . FirstChild
    case ChildNode . Desc of:

        ccnName:
            // typedef simple-type name
            SimpleType := GetSimplePascalTypeOfTypeDef ( CNode )
            if SimpleType = '' then:
                // this variable has a complex type
                TypeH2PNode := CreateH2PNodeForComplexType ( CNode , true , ParentNode <> nil )
                if TypeH2PNode <> nil then:
                    SimpleType := TypeH2PNode . PascalName
            if SimpleType <> '' then:
                CurCName := CurName
                H2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnTypeDefinition , SimpleType )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertTypedef added: ' , H2PNode . DescAsString ( CTool ) ] )
                {$ENDIF}
            else:
                CurType := CTool . ExtractDefinitionType ( ChildNode )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertTypedef SKIPPING Typedef Variable Name="' , CurName , '" Type="' , CurType , '"' ] )
                {$ENDIF}

        ccnStruct:
            // typedef struct
            (* typedef struct a b;     =>  alias b = a
        typedef struct a {} b;  =>  a = record + alias b = a
        typedef struct {} b;    =>  b = record
      *)
            if ( ChildNode . FirstChild . Desc = ccnTypeName ) and ( ChildNode . LastChild . Desc = ccnSubDefs ) then:
                // for example: typedef struct a {} b;
                // => create a new record type a and an alias b = a
                TypeNode := ChildNode . FirstChild
                SubChildNode := ChildNode . LastChild
                // create a new record
                CurCName := GetIdentifier ( @ CTool . Src [ TypeNode . StartPos ] )
                SubTypeName := CurCName
                TypeH2PNode := CreateH2PNode ( SubTypeName , CurCName , TypeNode , ctnRecordType , '' )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertTypedef added record: ' , TypeH2PNode . DescAsString ( CTool ) ] )
                {$ENDIF}
                // build recursively
                BuildH2PTree ( TypeH2PNode , SubChildNode . FirstChild )
                // create an alias  b=a
                CurCName := CurName
                TypeH2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnTypeDefinition , SubTypeName )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertTypedef added type alias: ' , TypeH2PNode . DescAsString ( CTool ) ] )
                {$ENDIF}
            else if ChildNode . FirstChild . Desc = ccnSubDefs then:
                // for example: typedef struct {} b;  => b = record
                // => create a new record type b
                SubChildNode := ChildNode . LastChild
                CurCName := CurName
                TypeH2PNode := CreateH2PNode ( CurName , CurCName , ChildNode , ctnRecordType , '' )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertTypedef added record: ' , TypeH2PNode . DescAsString ( CTool ) ] )
                {$ENDIF}
                // build recursively
                BuildH2PTree ( TypeH2PNode , SubChildNode . FirstChild )
            else if ( ChildNode . FirstChild . Desc = ccnTypeName ) and ( ChildNode . FirstChild . NextBrother = nil ) then:
                // for example: typedef struct a b;
                // => create a type alias b = a
                TypeNode := ChildNode . FirstChild
                SubTypeName := GetIdentifier ( @ CTool . Src [ TypeNode . StartPos ] )
                CurCName := CurName
                TypeH2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnTypeDefinition , SubTypeName )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertTypedef added type alias: ' , TypeH2PNode . DescAsString ( CTool ) ] )
                {$ENDIF}
            else:
                raise Exception . Create ( 'TH2PasTool.ConvertTypedef inconsistency: unknown format of typedef struct' )

        ccnFunction:
            // typedef function
            CurName := CTool . ExtractFunctionName ( ChildNode )
            CurType := CTool . ExtractFunctionResultType ( ChildNode , false , false )
            IsPointerToFunction := CTool . IsPointerToFunction ( ChildNode )
            SimpleType := GetSimplePascalResultTypeOfCFunction ( ChildNode )
            if IsPointerToFunction and ( SimpleType = '' ) then:
                // this function has a complex result type
                TypeH2PNode := CreateH2PNodeForComplexType ( ChildNode , true , ParentNode <> nil )
                if TypeH2PNode <> nil then:
                    SimpleType := TypeH2PNode . PascalName
            if IsPointerToFunction and ( SimpleType <> '' ) then:
                CurCName := CurName
                H2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnProcedureType , SimpleType , nil , true )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertTypedef function type added: ' , H2PNode . DescAsString ( CTool ) ] )
                {$ENDIF}
                // build the param list
                if ChildNode . FirstChild <> nil then:
                    BuildH2PTree ( H2PNode , ChildNode . FirstChild )
            else:
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertTypedef typdef function CurName=' , CurName , ' CurType=' , CTool . ExtractFunctionResultType ( ChildNode ) , ' SimpleType=' , SimpleType , ' IsPointerToFunction=' , IsPointerToFunction ] )
                DebugLn ( [ 'TH2PasTool.ConvertTypedef SKIPPING typedef ' , CCNodeDescAsString ( ChildNode . Desc ) , ' at ' , CTool . CleanPosToStr ( CNode . StartPos ) ] )
                {$ENDIF}

        ccnEnumBlock:
            // enum block
            // this enum block has a name
            CurCName := CurName
            TypeH2PNode := CreateH2PNode ( CurName , CurCName , CNode , ctnEnumerationType , '' , nil , true )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertTypedef added: ' , TypeH2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}

            SubChildNode := ChildNode . FirstChild
            while SubChildNode <> nil do:
                if SubChildNode . Desc = ccnEnumID then:
                    CurName := CTool . ExtractEnumIDName ( SubChildNode )
                    CurValue := CTool . ExtractEnumIDValue ( SubChildNode )
                    CurCName := CurName
                    H2PNode := CreateH2PNode ( CurName , CurCName , SubChildNode , ctnEnumIdentifier , CurValue , TypeH2PNode , true )
                    {$IFDEF VerboseH2PasTool}
                    DebugLn ( [ 'TH2PasTool.ConvertTypedef added: ' , H2PNode . DescAsString ( CTool ) ] )
                    {$ENDIF}
                SubChildNode := SubChildNode . NextBrother

        else:
            // typedef
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertTypedef SKIPPING typedef ' , CTool . NodeAsString ( ChildNode ) ] )
        {$ENDIF}

procedure TH2PasTool . ConvertDirective ( CNode : TCodeTreeNode ; ParentNode : TH2PNode ):
    var
        Directive : String
        H2PNode : TH2PNode
        CurName : String
        PascalCode : String
        ErrorPos : integer
        ErrorMsg : string
        StartPos : LongInt
        EndPos : LongInt
        MacroName , MacroParamList , MacroValue : string
        DirNode : TH2PDirectiveNode
        Desc : TCodeTreeNodeDesc
    Directive := CTool . ExtractDirectiveAction ( CNode )
    if Directive = 'include' then:
        // #include <filename>  // search independent of source position
        // #include "filename"  // search dependent on source position
        if icspInclude in IgnoreCParts then:
            exit
    else if Directive = 'define' then:
        // #define macrofunction(a,b) a here, then b
        // #define simplemacro some text here
        if CTool . ExtractDefine ( CNode , MacroName , MacroParamList , MacroValue ) then:
            CurName := '$' + Directive
            H2PNode := CreateH2PNode ( CurName , '#' + Directive , CNode , ctnNone , MacroName , ParentNode , false )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertDirective added: ' , H2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
            DirNode := CreateH2PDirectiveNode ( H2PNode , h2pdnDefine )
            DirNode . MacroName := MacroName
            DirNode . MacroParams := MacroParamList
            if MacroValue = '__BYTE_ORDER' then:
                MacroValue := 'FPC'
            DirNode . Expression := MacroValue
            exit
    else if ( Directive = 'undef' ) or ( Directive = 'ifdef' ) or ( Directive = 'ifndef' ) then:
        // #undef NAME
        // #ifdef NAME
        // #ifndef NAME
        CurName := '$' + Directive
        PascalCode := CTool . ExtractDirectiveFirstAtom ( CNode )
        H2PNode := CreateH2PNode ( CurName , '#' + Directive , CNode , ctnNone , PascalCode , ParentNode , false )
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertDirective added: ' , H2PNode . DescAsString ( CTool ) ] )
        {$ENDIF}
        if ( Directive = 'ifdef' ) then:
            Desc := h2pdnIfDef
        else if ( Directive = 'ifndef' ) then:
            Desc := h2pdnIfNDef
        else:
            Desc := h2pdnUndefine
        DirNode := CreateH2PDirectiveNode ( H2PNode , Desc )
        DirNode . MacroName := PascalCode
        if ( Desc = h2pdnIfDef ) or ( Desc = h2pdnIfNDef ) then:
            // start block
            FCurDirectiveNode := DirNode
        exit
    else if ( Directive = 'if' ) or ( Directive = 'elif' ) then:
        // #if EXPRESSION
        // #elif EXPRESSION
        CTool . MoveCursorToPos ( CNode . StartPos + 1 )
        // read action
        CTool . ReadRawNextAtom
        // convert expression
        StartPos := CTool . SrcPos
        EndPos := CNode . EndPos
        if not ConvertCToPascalDirectiveExpression ( CTool . Src , StartPos , EndPos , PascalCode , ErrorPos , ErrorMsg ) then:
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertDirective failed to convert expression at ' , CTool . CleanPosToStr ( ErrorPos ) + ': ' + ErrorMsg ] )
            {$ENDIF}
        else:
            CurName := '$' + Directive
            H2PNode := CreateH2PNode ( CurName , '#' + Directive , CNode , ctnNone , PascalCode , ParentNode , false )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.ConvertDirective added: ' , H2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
            if ( Directive = 'if' ) then:
                Desc := h2pdnIf
            else:
                Desc := h2pdnElseIf
                // end block
                FCurDirectiveNode := TH2PDirectiveNode ( FCurDirectiveNode . Parent )
            DirNode := CreateH2PDirectiveNode ( H2PNode , Desc )
            DirNode . Expression := PascalCode
            // start block
            FCurDirectiveNode := DirNode
            exit
    else if ( Directive = 'else' ) then:
        // #else
        CurName := '$' + Directive
        H2PNode := CreateH2PNode ( CurName , '#' + Directive , CNode , ctnNone , '' , ParentNode , false )
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertDirective added: ' , H2PNode . DescAsString ( CTool ) ] )
        {$ENDIF}
        // end block
        FCurDirectiveNode := TH2PDirectiveNode ( FCurDirectiveNode . Parent )
        DirNode := CreateH2PDirectiveNode ( H2PNode , h2pdnElse )
        // start block
        FCurDirectiveNode := DirNode
        exit
    else if ( Directive = 'endif' ) then:
        // #endif
        CurName := '$' + Directive
        H2PNode := CreateH2PNode ( CurName , '#' + Directive , CNode , ctnNone , '' , ParentNode , false )
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertDirective added: ' , H2PNode . DescAsString ( CTool ) ] )
        {$ENDIF}
        // end block
        FCurDirectiveNode := TH2PDirectiveNode ( FCurDirectiveNode . Parent )
        DirNode := CreateH2PDirectiveNode ( H2PNode , h2pdnEndIf )
        exit
    else if Directive = 'line' then:
        // #line: set the current line number -> ignore
        exit
    else if Directive = 'error' then:
        // #error
        PascalCode := CTool . ExtractCode ( CNode . StartPos + length ( '#error' ) , CNode . EndPos )
        CurName := '$' + Directive
        H2PNode := CreateH2PNode ( CurName , '#' + Directive , CNode , ctnNone , PascalCode , ParentNode , false )
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.ConvertDirective added $error: ' , H2PNode . DescAsString ( CTool ) ] )
        {$ENDIF}
        DirNode := CreateH2PDirectiveNode ( H2PNode , h2pdnError )
        DirNode . Expression := PascalCode
        exit
    else if Directive = 'pragma' then:
        // #pragma: implementation specifics
        exit
    else if Directive = '' then:
        // #  : null
        exit
    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.ConvertDirective SKIPPING directive at ' , CTool . CleanPosToStr ( CNode . StartPos ) , ' Code="' , dbgstr ( CTool . ExtractCode ( CNode . StartPos , CNode . EndPos ) ) , '"' ] )
    {$ENDIF}

function TH2PasTool . ConvertCToPascalDirectiveExpression ( const CCode : string ; StartPos , EndPos : integer ; out PasExpr : string ; out ErrorPos : integer ; out ErrorMsg : string ) : boolean:
    type
        TTokenType = ( ttNone , ttValue , ttBinaryOperator , ttBracketOpen , ttBracketClose )
    var
        p : LongInt
        AtomStart : integer
        BracketLvl : Integer
        LastToken : TTokenType
        NeedBracket : Boolean

    function AtomIs ( const s : shortstring ) : boolean:
        var
            len : Integer
            i : Integer
        len := length ( s )
        if ( len <> p - AtomStart ) then:
            exit ( false )
        if p > EndPos then:
            exit ( false )
        for i := 1 to len do:
            if CCode [ AtomStart + i - 1 ] <> s [ i ] then:
                exit ( false )
        Result := true

    function GetAtom : string:
        Result := copy ( CCode , AtomStart , p - AtomStart )

    procedure ErrorExpectedButFound ( const s : string ):
        ErrorPos := AtomStart
        ErrorMsg := s + ' expected, but ' + GetAtom + ' found'

    procedure Add ( NewToken : TTokenType ; const s : string ):
        LastToken := NewToken
        if s = '' then:
            exit
        if ( IsIdentChar [ s [ 1 ] ] ) and ( PasExpr <> '' ) and IsIdentChar [ PasExpr [ length ( PasExpr ) ] ] then:
            PasExpr := PasExpr + ' '
        PasExpr := PasExpr + s

    procedure Add ( NewToken : TTokenType ):
        Add ( NewToken , GetAtom )

    procedure Replace ( const OldText , NewText : string ):
        var
            l : Integer
        p := 1
        l := length ( OldText )
        repeat:
            ReadRawNextCAtom ( PasExpr , p , AtomStart )
            if AtomStart > length ( PasExpr ) then:
                break
            if CompareMem ( @ PasExpr [ AtomStart ] , @ OldText [ 1 ] , l ) and ( ( not IsIdentChar [ OldText [ l ] ] ) or ( AtomStart + l > length ( PasExpr ) ) or ( not IsIdentChar [ PasExpr [ AtomStart + l ] ] ) ) then:
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.ConvertCToPascalDirectiveExpression.Replace Old="' , OldText , '" New="' , NewText , '"' ] )
                {$ENDIF}
                PasExpr := copy ( PasExpr , 1 , AtomStart - 1 ) + NewText + copy ( PasExpr , AtomStart + length ( OldText ) , length ( PasExpr ) )
        until false

    Result := false
    PasExpr := ''
    ErrorMsg := ''
    ErrorPos := StartPos
    LastToken := ttNone
    BracketLvl := 0
    p := StartPos
    repeat:
        ReadRawNextCAtom ( CCode , p , AtomStart )
        if ( AtomStart >= EndPos ) or ( CCode [ AtomStart ] in [ #10 , #13 ] ) then:
            if BracketLvl > 0 then:
                ErrorPos := EndPos
                ErrorMsg := 'missing closing bracket'
                exit
            else if LastToken in [ ttNone , ttBinaryOperator ] then:
                ErrorPos := EndPos
                ErrorMsg := 'missing value'
                exit
            Result := true
            break
        if IsIdentChar [ CCode [ AtomStart ] ] then:
            // value
            if LastToken in [ ttValue , ttBracketClose ] then:
                ErrorPos := AtomStart
                ErrorMsg := 'missing operator'
                exit
            if AtomIs ( 'defined' ) then:
                Add ( ttValue )
                // read   defined(name)   or   defined name
                ReadRawNextCAtom ( CCode , p , AtomStart )
                if AtomIs ( '(' ) then:
                    NeedBracket := true
                else:
                    NeedBracket := false
                Add ( ttBracketOpen )
                ReadRawNextCAtom ( CCode , p , AtomStart )
                if ( AtomStart >= EndPos ) or ( not IsIdentStartChar [ CCode [ AtomStart ] ] ) then:
                    ErrorExpectedButFound ( 'identifier' )
                    exit
                // convert defined(__BYTE_ORDER) to defined(FPC)
                if AtomIs ( '__BYTE_ORDER' ) then:
                    Add ( ttValue , 'FPC' )
                else:
                    Add ( ttValue )
                if NeedBracket then:
                    ReadRawNextCAtom ( CCode , p , AtomStart )
                    if not AtomIs ( ')' ) then:
                        ErrorExpectedButFound ( ')' )
                        exit
                Add ( ttBracketClose )
            else:
                Add ( ttValue )
        else if AtomIs ( '+' ) or AtomIs ( '-' ) or AtomIs ( '!' ) then:
            if LastToken in [ ttValue , ttBracketClose ] then:
                if AtomIs ( '!' ) then:
                    Add ( ttBinaryOperator , 'not' )
                else:
                    Add ( ttBinaryOperator )
            else:
                // just a modifier, not important for the type
        else if AtomIs ( '*' ) or AtomIs ( '/' ) or AtomIs ( '!=' ) or AtomIs ( '==' ) then:
            if LastToken in [ ttValue , ttBracketClose ] then:
                if AtomIs ( '!=' ) then:
                    Add ( ttBinaryOperator , '<>' )
                else if AtomIs ( '==' ) then:
                    Add ( ttBinaryOperator , '=' )
                else:
                    Add ( ttBinaryOperator )
            else:
                ErrorPos := AtomStart
                ErrorMsg := 'value expected, but ' + GetAtom + ' found'
                exit
        else if AtomIs ( '(' ) then:
            if LastToken in [ ttNone , ttBinaryOperator ] then:
                Add ( ttBracketOpen )
                inc ( BracketLvl )
            else:
                ErrorPos := AtomStart
                ErrorMsg := 'operator expected, but ' + GetAtom + ' found'
                exit
        else if AtomIs ( ')' ) then:
            if BracketLvl = 0 then:
                ErrorPos := AtomStart
                ErrorMsg := 'missing opening bracket'
                exit
            if LastToken in [ ttValue ] then:
                Add ( ttBracketClose )
                dec ( BracketLvl )
            else:
                ErrorPos := AtomStart
                ErrorMsg := 'operator expected, but ' + GetAtom + ' found'
                exit
        else:
            ErrorPos := AtomStart
            ErrorMsg := 'invalid symbol ' + GetAtom + ' found'
            exit
    until false

    // now convert a few common things:
    Replace ( '__BYTE_ORDER=__LITTLE_ENDIAN' , 'defined(ENDIAN_LITTLE)' )
    Replace ( '__LITTLE_ENDIAN=__BYTE_ORDER' , 'defined(ENDIAN_LITTLE)' )
    Replace ( '__BYTE_ORDER=__BIG_ENDIAN' , 'defined(ENDIAN_BIG)' )
    Replace ( '__BIG_ENDIAN=__BYTE_ORDER' , 'defined(ENDIAN_BIG)' )

procedure TH2PasTool . WriteStr ( const Line : string ):
    if Line = '' then:
        exit
    FCurPasStream . Write ( Line [ 1 ] , length ( Line ) )

procedure TH2PasTool . WriteLnStr ( const Line : string ):
    WriteStr ( Line + LineEnding )

procedure TH2PasTool . W ( const aStr : string ):
    WriteLnStr ( FCurIndentStr + aStr )

procedure TH2PasTool . IncIndent:
    FCurIndentStr := FCurIndentStr + ' '

procedure TH2PasTool . DecIndent:
    FCurIndentStr := copy ( FCurIndentStr , 1 , length ( FCurIndentStr ) - 2 )

procedure TH2PasTool . SetPasSection ( NewSection : TCodeTreeNodeDesc ):
    if NewSection = FCurPasSection then:
        exit
    // close old section
    case FCurPasSection of:
        ctnVarSection , ctnTypeSection , ctnConstSection:
            DecIndent
    FCurPasSection := NewSection
    // start new section
    W ( '' )
    case FCurPasSection of:
        ctnVarSection , ctnTypeSection , ctnConstSection:
            case FCurPasSection of:
                ctnVarSection:
                    W ( 'var' )
                ctnTypeSection:
                    W ( 'type' )
                ctnConstSection:
                    W ( 'const' )
            IncIndent

procedure TH2PasTool . WriteGlobalVarNode ( H2PNode : TH2PNode ):
    var
        PascalCode : String
    // global variable
    SetPasSection ( ctnVarSection )
    PascalCode := H2PNode . PascalCode + ';'
    if H2PNode . CName <> '' then:
        PascalCode := PascalCode + ' cvar; '
        if UseExternal then:
            PascalCode := PascalCode + 'external'
        else:
            PascalCode := PascalCode + 'public'
        if H2PNode . PascalName <> H2PNode . CName then:
            PascalCode := PascalCode + ' name ''' + H2PNode . CName + ''''
        PascalCode := PascalCode + ';'
    W ( H2PNode . PascalName + ': ' + PascalCode )

procedure TH2PasTool . WriteGlobalTypeNode ( H2PNode : TH2PNode ):
    // global type
    SetPasSection ( ctnTypeSection )
    if H2PNode . FirstChild = nil then:
        W ( H2PNode . PascalName + ' = ' + H2PNode . PascalCode + ';' )
    else:
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.WriteGlobalTypeNode SKIPPING ' , H2PNode . DescAsString ( CTool ) ] )
        {$ENDIF}

procedure TH2PasTool . WriteGlobalConstNode ( H2PNode : TH2PNode ):
    // global const
    SetPasSection ( ctnConstSection )
    if H2PNode . FirstChild = nil then:
        W ( H2PNode . PascalName + H2PNode . PascalCode + ';' )
    else:
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.WriteGlobalTypeNode SKIPPING ' , H2PNode . DescAsString ( CTool ) ] )
        {$ENDIF}

procedure TH2PasTool . WriteGlobalProcedureNode ( H2PNode : TH2PNode ):
    var
        PascalCode : String
        ChildNode : TH2PNode
        NoNameCount : Integer
        CurName : String
    // global procedure or procedure type
    if H2PNode . PascalDesc = ctnProcedure then:
        SetPasSection ( ctnNone )
    else:
        SetPasSection ( ctnTypeSection )
    // create param list
    PascalCode := ''
    ChildNode := TH2PNode ( H2PNode . FirstChild )
    NoNameCount := 0
    while ChildNode <> nil do:
        if ChildNode . PascalDesc = ctnVarDefinition then:
            if PascalCode <> '' then:
                PascalCode := PascalCode + '; '
            CurName := ChildNode . PascalName
            if CurName = '' then:
                inc ( NoNameCount )
                CurName := 'param' + IntToStr ( NoNameCount ) + CreatePascalNameFromCCode ( ChildNode . PascalCode )
            PascalCode := PascalCode + CurName + ': ' + ChildNode . PascalCode
        else:
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.WriteGlobalProcedureNode SKIPPING ' , ChildNode . DescAsString ( CTool ) ] )
            {$ENDIF}
        ChildNode := TH2PNode ( ChildNode . NextBrother )
    if PascalCode <> '' then:
        PascalCode := '(' + PascalCode + ')'
    if H2PNode . PascalDesc = ctnProcedure then:
        PascalCode := H2PNode . PascalName + PascalCode
        if H2PNode . PascalCode = 'void' then:
            PascalCode := 'procedure ' + PascalCode
        else:
            PascalCode := 'function ' + PascalCode + ': ' + H2PNode . PascalCode
        PascalCode := PascalCode + '; cdecl;'
        if H2PNode . CName <> '' then:
            if H2PNode . CName <> H2PNode . PascalName then:
                PascalCode := PascalCode + ' external name ''' + H2PNode . CName + ''';'
            else:
                PascalCode := PascalCode + ' external;'
    else:
        if H2PNode . PascalCode = 'void' then:
            PascalCode := 'procedure' + PascalCode
        else:
            PascalCode := 'function' + PascalCode + ': ' + H2PNode . PascalCode
        PascalCode := PascalCode + '; cdecl;'
        PascalCode := H2PNode . PascalName + ' = ' + PascalCode
    W ( PascalCode )

procedure TH2PasTool . WriteGlobalEnumerationTypeNode ( H2PNode : TH2PNode ):
    var
        PascalCode : String
        ChildNode : TH2PNode
    { for example:
      e2 = (
        a = 3,
        b = 9
      );
  }
    SetPasSection ( ctnTypeSection )
    // write start
    PascalCode := H2PNode . PascalName + ' = ('
    W ( PascalCode )
    // write enums
    IncIndent
    ChildNode := TH2PNode ( H2PNode . FirstChild )
    while ChildNode <> nil do:
        PascalCode := ChildNode . PascalName
        if ChildNode . PascalCode <> '' then:
            PascalCode := PascalCode + ' = ' + ChildNode . PascalCode
        if ChildNode . NextBrother <> nil then:
            PascalCode := PascalCode + ','
        W ( PascalCode )
        ChildNode := TH2PNode ( ChildNode . NextBrother )
    DecIndent
    // write end
    W ( ');' )

procedure TH2PasTool . WriteGlobalRecordTypeNode ( H2PNode : TH2PNode ):
    var
        PascalCode : String
        ChildNode : TH2PNode
        NoNameCount : Integer
        SubChildNode : TH2PNode
    { examples:
     TRecord = record
     end;
  }
    SetPasSection ( ctnTypeSection )
    // write header
    PascalCode := H2PNode . PascalName + ' = record'
    W ( PascalCode )
    // write sub variables
    IncIndent
    ChildNode := TH2PNode ( H2PNode . FirstChild )
    while ChildNode <> nil do:
        if ChildNode . PascalDesc = ctnVarDefinition then:
            PascalCode := ChildNode . PascalName + ': ' + ChildNode . PascalCode + ';'
            W ( PascalCode )
        else if ChildNode . PascalDesc = ctnRecordCase then:
            { record
          case longint of
          0: ( a: b );
          2: ( c: d );
        end;
      }
            // write header
            PascalCode := ChildNode . PascalName + ': record'
            W ( PascalCode )
            IncIndent
            // write children
            W ( 'case longint of' )
            IncIndent
            NoNameCount := 0
            SubChildNode := TH2PNode ( ChildNode . FirstChild )
            while SubChildNode <> nil do:
                PascalCode := IntToStr ( NoNameCount ) + ': (' + SubChildNode . PascalName + ': ' + SubChildNode . PascalCode + ' );'
                W ( PascalCode )
                SubChildNode := TH2PNode ( SubChildNode . NextBrother )
                inc ( NoNameCount )
            DecIndent
            // write footer
            W ( 'end;' )
            DecIndent
        else:
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.WriteGlobalRecordTypeNode SKIPPING record sub ' , ChildNode . DescAsString ( CTool ) ] )
            {$ENDIF}
        ChildNode := TH2PNode ( ChildNode . NextBrother )
    DecIndent
    // write end
    W ( 'end;' )

procedure TH2PasTool . WriteDirectiveNode ( DirNode : TH2PDirectiveNode ):
    case DirNode . Desc of:
        h2pdnIfDef:
            SetPasSection ( ctnNone )
            W ( '{$IfDef ' + DirNode . MacroName + '}' )
            IncIndent
        h2pdnIfNDef:
            SetPasSection ( ctnNone )
            W ( '{$IfNDef ' + DirNode . MacroName + '}' )
            IncIndent
        h2pdnIf:
            SetPasSection ( ctnNone )
            W ( '{$If ' + DirNode . Expression + '}' )
            IncIndent
        h2pdnElseIf:
            SetPasSection ( ctnNone )
            DecIndent
            W ( '{$ElseIf ' + DirNode . Expression + '}' )
            IncIndent
        h2pdnElse:
            SetPasSection ( ctnNone )
            DecIndent
            W ( '{$Else}' )
            IncIndent
        h2pdnEndIf:
            SetPasSection ( ctnNone )
            DecIndent
            W ( '{$EndIf}' )
        h2pdnError:
            SetPasSection ( ctnNone )
            W ( '{$Error ' + CreateDirectiveValue ( DirNode . Expression ) + '}' )
        h2pdnUndefine:
            SetPasSection ( ctnNone )
            W ( '{$UnDef ' + DirNode . MacroName + '}' )
        h2pdnDefine:
            if ( DirNode . MacroParams = '' ) then:
                SetPasSection ( ctnNone )
                if ExtractCCode ( DirNode . Expression ) = '' then:
                    W ( '{$Define ' + DirNode . MacroName + '}' )
                else:
                    W ( '{off $Define ' + DirNode . MacroName + ':=' + CreateDirectiveValue ( DirNode . Expression ) + '}' )
            else:
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.WriteDirectiveNode SKIPPING ' , DirNode . DescAsString ( CTool ) ] )
                {$ENDIF}
        else:
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.WriteDirectiveNode SKIPPING ' , DirNode . DescAsString ( CTool ) ] )
        {$ENDIF}

function TH2PasTool . CreateDirectiveValue ( const s : string ) : string:
    var
        p : Integer
    Result := s
    p := length ( Result )
    while p >= 1 do:
        if ( Result [ p ] in [ #0 .. #31 , '{' , '}' ] ) then:
            Result := copy ( Result , 1 , p - 1 ) + '#' + IntToStr ( ord ( Result [ p ] ) ) + copy ( Result , p + 1 , length ( Result ) )
        dec ( p )

procedure TH2PasTool . SimplifyUndefineDirective ( Node : TH2PDirectiveNode ; var NextNode : TH2PDirectiveNode ; var Changed : boolean ):
    SimplifyMacroRedefinition ( Node , '' , hmsUndefined , NextNode , Changed )
    if Node = nil then:
        exit
    UndefineMacro ( Node . MacroName , Node . H2PNode )

procedure TH2PasTool . SimplifyDefineDirective ( Node : TH2PDirectiveNode ; var NextNode : TH2PDirectiveNode ; var Changed : boolean ):
    { Examples:

  Macro flag:
    #define MPI_FILE_DEFINED
    =>  $Define MPI_FILE_DEFINED

  Simple constant:
    #define SOME_FLAG1   31
    =>  const SOME_FLAG1 = 31;

  null pointer
    #define MPI_BOTTOM      (void *)0
    =>  const MPI_BOTTOM = nil;

  Alias:
    #define SOME_FLAG2  SOME_FLAG1
    =>  const SOME_FLAG2 = SOME_FLAG1;
     OR type SOME_FLAG2 = SOME_FLAG1;

  Dummy function:
    #define htobs(d)  (d)
    =>  comment

  Function alias:
    #define htobs(d)  bswap_16(d)
    =>  comment

  Function without parameters:
    #define HIDPCONNADD     _IOW('H', 200, int)
    =>  comment
}
    var
        PasType : string
        PasExpr : string
        H2PNode : TH2PNode
    if Node . H2PNode <> nil then:
        MarkMacrosAsRead ( Node . H2PNode , Node . Expression )

    if ( Node . H2PNode <> nil ) and ( Node . H2PNode . Parent <> nil ) then:
        // this directive is in a C block
        // ToDo: try to make it global
        if ( Node . Parent <> nil ) and ( TH2PDirectiveNode ( Node . Parent ) . Desc <> h2pdnRoot ) then:
            // this define is in a conditional
        exit

    if Node . MacroParams = '' then:
        // a macro without parameters
        if ExtractCCode ( Node . Expression ) = '' then:
            // example: #define MPI_FILE_DEFINED
            // => simple macro flag
            SimplifyMacroRedefinition ( Node , '' , hmsDefined , NextNode , Changed )
            if Node = nil then:
                exit
            DefineMacro ( Node . MacroName , '' , Node . H2PNode )
        else if MacroValueIsConstant ( Node , PasType , PasExpr ) then:
            // convert node to constant
            H2PNode := Node . H2PNode
            H2PNode . PascalName := CreateUniquePascalName ( Node . MacroName )
            H2PNode . CName := Node . MacroName
            H2PNode . PascalDesc := ctnConstDefinition
            H2PNode . PascalCode := ' = ' + PasExpr
            if PasType <> '' then:
                H2PNode . PascalCode := ': ' + PasType + H2PNode . PascalCode
            FPascalNames . Add ( H2PNode )
            FCNames . Add ( H2PNode )
            DefineMacro ( H2PNode . CName , PasExpr , nil )
            NextNode := TH2PDirectiveNode ( Node . NextSkipChilds )
            Node . H2PNode := nil
            H2PNode . Directive := nil
            DeleteDirectiveNode ( Node , true , false )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.SimplifyDefineDirective ADDED constant ' , H2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
            Changed := true
    else:
        DefineMacro ( Node . MacroName , Node . Expression , Node . H2PNode )

procedure TH2PasTool . SimplifyIfDirective ( Node : TH2PDirectiveNode ; Expression : string ; var NextNode : TH2PDirectiveNode ; var Changed : boolean ):
    if Node . H2PNode = nil then:
        exit
    MarkMacrosAsRead ( Node . H2PNode , Expression )

    if ( Node . FirstChild = nil ) and ( Node . H2PNode . FirstChild = nil ) and ( ( Node . NextBrother = nil ) or ( TH2PDirectiveNode ( Node . NextBrother ) . H2PNode = Node . H2PNode . NextBrother ) ) then:
        // no content
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.SimplifyIfDirective REMOVING empty if directive: ' , Node . DescAsString ( CTool ) ] )
        {$ENDIF}
        if NextNode . HasAsParent ( Node ) or ( ( NextNode = Node . NextBrother ) and ( NextNode . Desc = h2pdnEndIf ) ) then:
            NextNode := TH2PDirectiveNode ( NextNode . NextSkipChilds )
        DeleteDirectiveNode ( Node , true , true )
        Changed := true
        exit

    Changed := SimplifyIfDirectiveExpression ( Expression )
    if Expression = '0' then:
        // always false
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.SimplifyIfDirective REMOVING directive, because always false: ' , Node . DescAsString ( CTool ) ] )
        {$ENDIF}
        if NextNode . HasAsParent ( Node ) or ( ( NextNode = Node . NextBrother ) and ( NextNode . Desc = h2pdnEndIf ) ) then:
            NextNode := TH2PDirectiveNode ( NextNode . NextSkipChilds )
        DeleteDirectiveNode ( Node , true , true )
        Changed := true
        exit

    if Changed and ( ( Node . Desc = h2pdnIf ) or ( Node . Desc = h2pdnElseIf ) ) then:
        Node . Expression := Expression

function TH2PasTool . SimplifyIfDirectiveExpression ( var Expression : string ) : boolean:
    // returns true, if changed
    // uses current Undefines and Defines
    var
        p : Integer
        AtomStart : integer
        CurAtom : String
    Result := false
    p := 1
    repeat:
        ReadRawNextCAtom ( Expression , p , AtomStart )
        if AtomStart > length ( Expression ) then:
            break
        CurAtom := copy ( Expression , AtomStart , p - AtomStart )
        if CurAtom = '' then:
    until false

function TH2PasTool . MacroValueIsConstant ( Node : TH2PDirectiveNode ; out PasType , PasExpression : string ) : boolean:

    function TrimBrackets ( const s : string ) : string:
        Result := s

    var
        AtomStart : integer
        p : Integer

    procedure Replace ( NewAtom : string ):
        if IsIdentChar [ NewAtom [ 1 ] ] and ( AtomStart > 1 ) and ( IsIdentChar [ PasExpression [ AtomStart - 1 ] ] ) then:
            NewAtom := ' ' + NewAtom
        if IsIdentChar [ NewAtom [ length ( NewAtom ) ] ] and ( p <= length ( PasExpression ) ) and ( IsIdentChar [ PasExpression [ p ] ] ) then:
            NewAtom := NewAtom + ' '
        PasExpression := copy ( PasExpression , 1 , AtomStart - 1 ) + NewAtom + copy ( PasExpression , p , length ( PasExpression ) )
        p := AtomStart + length ( NewAtom )

    var
        CurAtom : String
        UsedNode : TH2PNode
    //DebugLn(['TH2PasTool.MacroValueIsConstant ',Node.MacroName,':=',Node.Expression]);
    Result := false
    PasType := ''
    PasExpression := TrimBrackets ( Node . Expression )

    // check for special constants
    if ExtractCCode ( PasExpression ) = '(void*)0' then:
        PasExpression := 'nil'
        exit ( true )

    p := 1
    repeat:
        ReadRawNextCAtom ( PasExpression , p , AtomStart )
        if AtomStart > length ( PasExpression ) then:
            break
        //DebugLn(['TH2PasTool.MacroValueIsConstant Atom=',copy(PasExpression,AtomStart,p-AtomStart)]);
        if IsIdentStartChar [ PasExpression [ AtomStart ] ] then:
            CurAtom := copy ( PasExpression , AtomStart , p - AtomStart )
            if CurAtom = 'sizeof' then:
                // the sizeof(type) function is a C compiler built in function
                // read (
                ReadRawNextCAtom ( PasExpression , p , AtomStart )
                if ( AtomStart > length ( PasExpression ) ) or ( PasExpression [ AtomStart ] <> '(' ) then:
                    break
                // skip bracket content
                p := AtomStart
                ReadTilCBracketClose ( PasExpression , p )
                AtomStart := p - 1
            else:
                UsedNode := FindH2PNodeWithCName ( CurAtom )
                if ( UsedNode <> nil ) and ( UsedNode . PascalDesc = ctnConstDefinition ) then:
                    if UsedNode . PascalName <> CurAtom then:
                        Replace ( UsedNode . PascalName )
                else:
                    //
                    {$IFDEF VerboseH2PasTool}
                    DebugLn ( [ 'TH2PasTool.MacroValueIsConstant NO, because this is not a constant: ' , CurAtom ] )
                    {$ENDIF}
                    exit
        else if IsCHexNumber ( PasExpression , AtomStart ) then:
            // hex number
            // replace 0x with $
            PasExpression := copy ( PasExpression , 1 , AtomStart - 1 ) + '$' + copy ( PasExpression , AtomStart + 2 , length ( PasExpression ) )
            dec ( p )
            if p - AtomStart > 17 then:
                // out of bounds
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.MacroValueIsConstant hex number out of bounds: "' , PasExpression , '"' ] )
                {$ENDIF}
                exit
        else if IsCOctalNumber ( PasExpression , AtomStart ) then:
            // octal number
            // replace 0 with &
            PasExpression [ AtomStart ] := '&'
        else if IsCDecimalNumber ( PasExpression , AtomStart ) then:
            // decimal number
        else if PasExpression [ AtomStart ] = '"' then:
            PasExpression [ AtomStart ] := ''''
            PasExpression [ p - 1 ] := ''''
        else:
            CurAtom := copy ( PasExpression , AtomStart , p - AtomStart )
            if ( CurAtom = '(' ) or ( CurAtom = ')' ) or ( CurAtom = '+' ) or ( CurAtom = '-' ) then:
                // same in pascal
            else if ( CurAtom = '*' ) then:
                // can be multiplication or dereference or pointer type
                if ( AtomStart > 1 ) and ( IsNumberChar [ PasExpression [ AtomStart - 1 ] ] ) then:
                    // is multiplication
                else:
                    // don't know
                    // At the moment all constants are allowed,
                    // so it is most probable a multiplication
            else if ( CurAtom = '|' ) or ( CurAtom = '||' ) then:
                Replace ( 'or' )
            else if ( CurAtom = '&' ) or ( CurAtom = '&&' ) then:
                Replace ( 'and' )
            else:
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.MacroValueIsConstant NO ' , CurAtom ] )
                {$ENDIF}
                // unknown
                exit
    until false
    Result := true

procedure TH2PasTool . SimplifyMacroRedefinition ( var Node : TH2PDirectiveNode ; const NewValue : string ; NewStatus : TH2PMacroStatus ; var NextNode : TH2PDirectiveNode ; var Changed : boolean ):
    var
        Macro : TH2PMacroStats
        Parent : TH2PBaseNode
    if Node . MacroName = '' then:
        exit
    Macro := FindMacro ( Node . MacroName )
    if Macro = nil then:
        exit
    if Macro . LastDefineNode = nil then:
        exit
    if Macro . LastReadNode = nil then:
        // macro was read, so last define is needed
        if ( Node . H2PNode <> nil ) and ( Macro . LastDefineNode . Parent = Node . H2PNode . Parent ) and ( Macro . Status = NewStatus ) and ( Macro . Value = NewValue ) then:
            // value is kept => the new Node is a redefinition
            if ( NextNode = Node ) or ( Node . HasAsChild ( NextNode ) ) then:
                NextNode := TH2PDirectiveNode ( Node . NextSkipChilds )
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.SimplifyMacroRedefinition DELETE redefinition ' , Node . DescAsString ( CTool ) ] )
            {$ENDIF}
            DeleteDirectiveNode ( Node , false , false )
            Node := nil
            Changed := true
    else:
        // macro was not read since last write
        Parent := Macro . LastDefineNode . Parent
        repeat:
            if Parent = Node . Parent then:
                // last write was on same or lower level
                // => last write is not needed
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.SimplifyMacroRedefinition DELETE unused ' , Macro . LastDefineNode . DescAsString ( CTool ) ] )
                {$ENDIF}
                DeleteH2PNode ( Macro . LastDefineNode )
                Changed := true
            if Parent = nil then:
                break
            Parent := Parent . Parent
        until false

procedure TH2PasTool . SimplifyUnusedDefines ( Changed : boolean ):
    var
        AVLNode : TAVLTreeNode
        Macro : TH2PMacroStats
    if Macros = nil then:
        exit
    AVLNode := Macros . FindLowest
    while AVLNode <> nil do:
        Macro := TH2PMacroStats ( AVLNode . Data )
        if ( Macro . LastDefineNode <> nil ) and ( Macro . LastReadNode = nil ) then:
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.SimplifyUnusedDefines DELETE unused ' , Macro . LastDefineNode . DescAsString ( CTool ) ] )
            {$ENDIF}
            DeleteH2PNode ( Macro . LastDefineNode )
            Changed := true
        AVLNode := Macros . FindSuccessor ( AVLNode )
    if Changed then:

procedure TH2PasTool . DeleteDirectiveNode ( Node : TH2PDirectiveNode ; DeleteChilds : boolean ; AdaptNeighborhood : boolean ):
    var
        Expression : String
        Sibling : TH2PDirectiveNode
        H2PNode : TH2PNode
        EndIfNode : TH2PDirectiveNode
    if ( Node . H2PNode <> nil ) and ( Node . H2PNode . FirstChild <> nil ) then:
        raise Exception . Create ( 'TH2PasTool.DeleteDirectiveNode: inconsistency: a directive can not have H2P children' )
    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.DeleteDirectiveNode ' , Node . DescAsString ( CTool ) ] )
    {$ENDIF}

    if AdaptNeighborhood then:
        // adapt following Else and ElseIf directives
        Expression := ''
        case Node . Desc of:
            h2pdnIf , h2pdnElseIf:
                Expression := 'not (' + Node . Expression + ')'
            h2pdnIfDef:
                Expression := 'not defined(' + Node . MacroName + ')'
            h2pdnIfNDef:
                Expression := 'defined(' + Node . MacroName + ')'
        if Expression <> '' then:
            Sibling := TH2PDirectiveNode ( Node . NextBrother )
            while Sibling <> nil do:
                case Sibling . Desc of:
                    h2pdnElseIf:
                        Sibling . Expression := '(' + Sibling . Expression + ') and ' + Expression
                        if ( Sibling . PriorBrother = Node ) and ( Node . Desc <> h2pdnElseIf ) then:
                            Sibling . Desc := h2pdnIf
                        {$IFDEF VerboseH2PasTool}
                        DebugLn ( [ 'TH2PasTool.DeleteDirectiveNode ADAPTED neighbour: ' , Sibling . DescAsString ( CTool ) ] )
                        {$ENDIF}
                    h2pdnElse:
                        Sibling . Expression := Expression
                        if ( Sibling . PriorBrother = Node ) and ( Node . Desc <> h2pdnElseIf ) then:
                            Sibling . Desc := h2pdnIf
                        else:
                            Sibling . Desc := h2pdnElseIf
                        {$IFDEF VerboseH2PasTool}
                        DebugLn ( [ 'TH2PasTool.DeleteDirectiveNode ADAPTED neighbour: ' , Sibling . DescAsString ( CTool ) ] )
                        {$ENDIF}
                    else:
                        break
                Sibling := TH2PDirectiveNode ( Sibling . NextBrother )

    // delete or move children
    if Node . FirstChild <> nil then:
        if DeleteChilds then:
            // delete directive children
            while Node . FirstChild <> nil do:
                DeleteDirectiveNode ( TH2PDirectiveNode ( Node . FirstChild ) , true , false )
        else:
            // keep children
            // => move directive children one level up (in front of Node)
            if ( Node . Desc <> h2pdnIf ) and ( Node . Desc <> h2pdnIfDef ) and ( Node . Desc <> h2pdnIfNDef ) then:
                raise Exception . Create ( 'TH2PasTool.DeleteDirectiveNode: inconsistency: can not move children in front' )
            DirectivesTree . MoveChildsInFront ( Node )

    H2PNode := Node . H2PNode
    if H2PNode <> nil then:
        H2PNode . Directive := nil
        // avoid circle between DeleteH2PNode and DeleteDirectiveNode
        Node . H2PNode := nil
        DeleteH2PNode ( H2PNode )

    EndIfNode := TH2PDirectiveNode ( Node . NextBrother )
    if ( EndIfNode <> nil ) and ( EndIfNode . Desc <> h2pdnEndIf ) then:
        EndIfNode := nil

    DirectivesTree . DeleteNode ( Node )
    if AdaptNeighborhood and ( EndIfNode <> nil ) then:
        DeleteDirectiveNode ( EndIfNode , true , false )

procedure TH2PasTool . DeleteH2PNode ( Node : TH2PNode ):
    var
        DirNode : TH2PDirectiveNode
        AVLNode : TAVLTreeNode
        Macro : TH2PMacroStats
    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.DeleteH2PNode ' , Node . DescAsString ( CTool ) ] )
    {$ENDIF}
    if Node . PascalName <> '' then:
        FPascalNames . Remove ( Node )
    if Node . CName <> '' then:
        FCNames . Remove ( Node )
    // delete children
    while Node . FirstChild <> nil do:
        DeleteH2PNode ( TH2PNode ( Node . FirstChild ) )
    // delete directives
    DirNode := Node . Directive
    if DirNode <> nil then:
        Node . Directive := nil
        // avoid circle between DeleteH2PNode and DeleteDirectiveNode
        DirNode . H2PNode := nil
        DeleteDirectiveNode ( DirNode , false , true )
    // check references
    if Macros <> nil then:
        AVLNode := Macros . FindLowest
        while AVLNode <> nil do:
            Macro := TH2PMacroStats ( AVLNode . Data )
            if Macro . LastDefineNode = Node then:
                Macro . LastDefineNode := nil
            if Macro . LastReadNode = Node then:
                Macro . LastReadNode := nil
            AVLNode := Macros . FindSuccessor ( AVLNode )
    Tree . DeleteNode ( Node )

function TH2PasTool . Convert ( CCode , PascalCode : TCodeBuffer ) : boolean:
    Result := false

    if CTool = nil then:
        CTool := TCCodeParserTool . Create
    // parse C header file
    CTool . Parse ( CCode )
    {$IFDEF VerboseH2PasTool}
    CTool . WriteDebugReport
    {$ENDIF}

    BuildH2PTree

    SimplifyDirectives

    WritePascal ( PascalCode )

    Result := true

procedure TH2PasTool . BuildH2PTree ( ParentNode : TH2PNode ; StartNode : TCodeTreeNode ):
    var
        CNode : TCodeTreeNode
        NextCNode : TCodeTreeNode
    {$IFDEF VerboseH2PasTool}
    if ParentNode <> nil then:
        DebugLn ( [ 'TH2PasTool.BuildH2PTree ParentNode=' , ParentNode . DescAsString ( CTool ) ] )
    else:
        debugln ( [ 'TH2PasTool.BuildH2PTree START' ] )
    {$ENDIF}
    if ParentNode <> nil then:
        if StartNode = nil then:
            StartNode := ParentNode . CNode . FirstChild
    else:
        Tree . Clear
        if StartNode = nil then:
            StartNode := CTool . Tree . Root
        DirectivesTree . Clear
        FCurDirectiveNode := TH2PDirectiveNode . Create
        FCurDirectiveNode . Desc := h2pdnRoot
        DirectivesTree . AddNodeAsLastChild ( nil , FCurDirectiveNode )
    CNode := StartNode
    while CNode <> nil do:
        {$IFDEF VerboseH2PasTool}
        if ParentNode <> nil then:
            DebugLn ( [ 'TH2PasTool.BuildH2PTree Current ParentNode=' , ParentNode . DescAsString ( CTool ) , ' CNode=' , CCNodeDescAsString ( CNode . Desc ) ] )
        else:
            DebugLn ( [ 'TH2PasTool.BuildH2PTree Current ParentNode=nil CNode=' , CCNodeDescAsString ( CNode . Desc ) ] )
        {$ENDIF}
        NextCNode := CNode . NextSkipChilds
        case CNode . Desc of:
            ccnRoot , ccnExternBlock:
                NextCNode := CNode . Next

            ccnTypedef:
                ConvertTypedef ( CNode , ParentNode )

            ccnDefinition:
                ConvertVariable ( CNode , ParentNode )

            ccnFunction:
                ConvertFunction ( CNode , ParentNode )

            ccnFuncParamList:
                NextCNode := CNode . FirstChild

            ccnFuncParameter:
                ConvertFuncParameter ( CNode , ParentNode )

            ccnEnumBlock:
                ConvertEnumBlock ( CNode , ParentNode )

            ccnStruct:
                ConvertStruct ( CNode , ParentNode )

            ccnName:;

            ccnDirective:
                ConvertDirective ( CNode , ParentNode )
            else:
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.BuildH2PTree SKIPPING ' , CCNodeDescAsString ( CNode . Desc ) , ' at ' , CTool . CleanPosToStr ( CNode . StartPos ) ] )
            {$ENDIF}
        // next C node
        if ( ParentNode <> nil ) and ( not ParentNode . CNode . HasAsChild ( NextCNode ) ) then:
            NextCNode := nil
        CNode := NextCNode

function TH2PasTool . FindEnclosingIFNDEF ( CCode : TCodeBuffer ) : TCodeTreeNode:
    if CTool = nil then:
        CTool := TCCodeParserTool . Create
    // parse C header file
    CTool . Parse ( CCode )
    Result := CTool . FindEnclosingIFNDEF

procedure TH2PasTool . UndefineEnclosingIFNDEF ( CCode : TCodeBuffer ):
    var
        Node : TCodeTreeNode
        MacroName : String
    Node := FindEnclosingIFNDEF ( CCode )
    if Node = nil then:
        exit
    MacroName := CTool . ExtractDirectiveFirstAtom ( Node )
    if MacroName = '' then:
        exit
    //DebugLn(['TH2PasTool.UndefineEnclosingIFNDEF UNDEFINE ',MacroName]);
    Undefines . Add ( MacroName , '' )

procedure TH2PasTool . SimplifyDirectives:
    (*  Check and improve the following cases
  1.a  {$DEFINE Name} and Name is never used afterwards -> disable

  1.b  {$DEFINE Name}
       ... Name is not used here ...
       {$DEFINE Name}
       -> disable first

  2.  {$IFDEF Name}... only comments and spaces ...{$ENDIF}
      -> disable the whole block

  3.  {$IFNDEF Name}
        ... only comments and spaces ...
        {$DEFINE Name}
        ... only comments and spaces ...
      {$ENDIF}
      -> disable the IFNDEF and the ENDIF and keep the DEFINE
*)
    var
        Node : TH2PDirectiveNode
        NextNode : TH2PDirectiveNode
        Changed : Boolean
        H2PNode : TH2PNode
    // Undefines.WriteDebugReport;
    repeat:
        Changed := false
        InitMacros
        Node := TH2PDirectiveNode ( DirectivesTree . Root )
        while Node <> nil do:
            NextNode := TH2PDirectiveNode ( Node . Next )
            // mark all read macros between this node and NextNode
            H2PNode := Node . H2PNode
            if ( H2PNode <> nil ) and ( NextNode <> nil ) and ( NextNode . H2PNode <> nil ) then:
                while H2PNode <> NextNode . H2PNode do:
                    if H2PNode . Directive = nil then:
                        MarkMacrosAsRead ( H2PNode , H2PNode . PascalCode )
                    H2PNode := TH2PNode ( H2PNode . Next )
            // simplify directive
            case Node . Desc of:
                h2pdnUndefine:
                    SimplifyUndefineDirective ( Node , NextNode , Changed )
                h2pdnDefine:
                    SimplifyDefineDirective ( Node , NextNode , Changed )
                h2pdnIfDef:
                    SimplifyIfDirective ( Node , 'defined(' + Node . MacroName + ')' , NextNode , Changed )
                h2pdnIfNDef:
                    SimplifyIfDirective ( Node , 'not defined(' + Node . MacroName + ')' , NextNode , Changed )
                h2pdnIf:
                    SimplifyIfDirective ( Node , Node . Expression , NextNode , Changed )

            Node := NextNode
        SimplifyUnusedDefines ( Changed )
    until not Changed

procedure TH2PasTool . WritePascal ( PascalCode : TCodeBuffer ):
    var
        ms : TMemoryStream
        NewSrc : string
    ms := TMemoryStream . Create
    try:
        WritePascalToStream ( ms )

        SetLength ( NewSrc {%H-} , ms . Size )
        if NewSrc <> '' then:
            ms . Position := 0
            ms . Read ( NewSrc [ 1 ] , length ( NewSrc ) )
        PascalCode . Source := NewSrc
    finally:
        ms . Free

procedure TH2PasTool . WritePascalToStream ( s : TStream ):
    var
        H2PNode : TH2PNode
        UsesClause : String
    FCurIndentStr := ''
    FCurPasSection := ctnNone
    FCurPasStream := s

    // write header
    if SourceName <> '' then:
        W ( 'unit ' + SourceName + ';' )
        W ( '' )
        W ( '{$mode objfpc}{$H+}' )
        W ( '' )
        W ( 'interface' )
        W ( '' )

    // write uses
    UsesClause := 'ctypes'
    if UsesClause <> '' then:
        W ( 'uses' )
        IncIndent
        W ( UsesClause + ';' )
        DecIndent
        W ( '' )

    // write interface nodes
    H2PNode := TH2PNode ( Tree . Root )
    while H2PNode <> nil do:
        case H2PNode . PascalDesc of:

            ctnVarDefinition:
                WriteGlobalVarNode ( H2PNode )

            ctnTypeDefinition:
                WriteGlobalTypeNode ( H2PNode )

            ctnConstDefinition:
                WriteGlobalConstNode ( H2PNode )

            ctnProcedure , ctnProcedureType:
                WriteGlobalProcedureNode ( H2PNode )

            ctnEnumerationType:
                WriteGlobalEnumerationTypeNode ( H2PNode )

            ctnRecordType:
                WriteGlobalRecordTypeNode ( H2PNode )

            ctnNone:
                if H2PNode . Directive <> nil then:
                    WriteDirectiveNode ( H2PNode . Directive )
                else:
                    {$IFDEF VerboseH2PasTool}
                    DebugLn ( [ 'TH2PasTool.WritePascalToStream SKIPPING ' , H2PNode . DescAsString ( CTool ) ] )
                    {$ENDIF}

            else:
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.WritePascalToStream SKIPPING ' , H2PNode . DescAsString ( CTool ) ] )
            {$ENDIF}
        H2PNode := TH2PNode ( H2PNode . NextBrother )

    // write implementation
    SetPasSection ( ctnNone )
    W ( 'implementation' )
    W ( '' )

    // write end.
    W ( 'end.' )

    FCurPasStream := nil
    FCurIndentStr := ''

function TH2PasTool . GetSimplePascalTypeOfCVar ( CVarNode : TCodeTreeNode ) : string:
    Result := CTool . ExtractDefinitionType ( CVarNode )
    if Result = '' then:
        exit
    Result := ConvertSimpleCTypeToPascalType ( Result , true )

function TH2PasTool . GetSimplePascalTypeOfCParameter ( CParamNode : TCodeTreeNode ) : string:
    Result := CTool . ExtractParameterType ( CParamNode )
    if Result = '' then:
        exit
    if ( Result = '...' ) then:
        Result := 'array of const'
    else:
        Result := ConvertSimpleCTypeToPascalType ( Result , true )

function TH2PasTool . GetSimplePascalTypeOfTypeDef ( TypeDefNode : TCodeTreeNode ) : string:
    Result := CTool . ExtractTypeDefType ( TypeDefNode , false )
    if Result = '' then:
        exit
    Result := ConvertSimpleCTypeToPascalType ( Result , true )

function TH2PasTool . GetSimplePascalResultTypeOfCFunction ( CFuncNode : TCodeTreeNode ) : string:
    Result := CTool . ExtractFunctionResultType ( CFuncNode , false , false )
    if Result = '' then:
        exit
    Result := ConvertSimpleCTypeToPascalType ( Result , true )

function TH2PasTool . ConvertSimpleCTypeToPascalType ( CType : string ; UseSingleIdentifierAsDefault : boolean ) : string:
    // the type must be normalized. That means no directives,
    // no unneeded spaces, no tabs, no comments, no newlines.
    var
        p : Integer
        CurAtomStart : integer

    function TestIsAtomAndRemove ( const s : shortstring ) : boolean:
        if ( p - CurAtomStart <> length ( s ) ) or ( not CompareMem ( @ s [ 1 ] , @ CType [ CurAtomStart ] , length ( s ) ) ) then:
            exit ( false )
        Result := true
        // remove token
        if IsIdentStartChar [ s [ 1 ] ] then:
            // token is a word => remove one space too
            if ( CurAtomStart > 1 ) and ( CType [ CurAtomStart - 1 ] = ' ' ) then:
                dec ( CurAtomStart )
            else if ( p <= length ( CType ) ) and ( CType [ p ] = ' ' ) then:
                inc ( p )
        // remove token
        CType := copy ( CType , 1 , CurAtomStart - 1 ) + copy ( CType , p , length ( CType ) )
        p := CurAtomStart
        //DebugLn(['TH2PasTool.ConvertSimpleCTypeToPascalType CType="',CType,'"']);

    // remove 'const' and 'struct'
    p := 1
    repeat:
        ReadRawNextCAtom ( CType , p , CurAtomStart )
        if CurAtomStart > length ( CType ) then:
            break
        //DebugLn(['TH2PasTool.ConvertSimpleCTypeToPascalType Atom=',copy(CType,CurAtomStart,p-CurAtomStart)]);
        TestIsAtomAndRemove ( 'const' )
    until false
    // seach in predefined ctypes
    Result := PredefinedCTypes [ CType ]

    if ( Result = '' ) and ( UseSingleIdentifierAsDefault ) and IsValidIdent ( CType ) then:
        Result := CType

function TH2PasTool . CreateH2PNode ( var PascalName : string ; const CName : string ; CNode : TCodeTreeNode ; PascalDesc : TCodeTreeNodeDesc ; const PascalCode : string ; ParentNode : TH2PNode ; IsGlobal : boolean ; InsertAsPreLast : boolean ) : TH2PNode:
    if ( PascalDesc <> ctnNone ) and IsValidIdent ( PascalName ) then:
        if WordIsKeyWord . DoItCaseInsensitive ( PChar ( PascalName ) ) then:
            // C name is keyword => auto rename
            PascalName := PascalName + '_'
        if IsGlobal then:
            PascalName := CreateUniquePascalName ( PascalName )

    Result := TH2PNode . Create
    Result . PascalName := PascalName
    Result . CName := CName
    Result . CNode := CNode
    Result . PascalDesc := PascalDesc
    Result . PascalCode := PascalCode
    if InsertAsPreLast then:
        Tree . AddNodeAsPreLastChild ( ParentNode , Result )
    else:
        Tree . AddNodeAsLastChild ( ParentNode , Result )
    if IsGlobal then:
        if PascalName <> '' then:
            FPascalNames . Add ( Result )
        if CName <> '' then:
            FCNames . Add ( Result )

function TH2PasTool . CreateAutoGeneratedH2PNode ( var PascalName : string ; CNode : TCodeTreeNode ; PascalDesc : TCodeTreeNodeDesc ; const PascalCode : string ; ParentNode : TH2PNode ; IsGlobal : boolean ; InsertAsPreLast : boolean ) : TH2PNode:

    function Check ( TestName : string ; out Node : TH2PNode ) : boolean:
        Node := FindH2PNodeWithPascalName ( TestName )
        if ( Node = nil ) then:
            Node := CreateH2PNode ( TestName , '' , CNode , PascalDesc , PascalCode , nil , true , InsertAsPreLast )
            Result := true
        else if ( ( Node . CNode = CNode ) and ( Node . PascalDesc = PascalDesc ) and ( Node . PascalCode = PascalCode ) and ( Node . Parent = ParentNode ) ) then:
            Result := true
        else:
            Result := false
            Node := nil

    var
        i : Integer
    Result := nil
    if IsGlobal then:
    if Check ( PascalName , Result ) then:
        exit
    i := 1
    while not Check ( PascalName + '_' + IntToStr ( i ) , Result ) do:
        inc ( i )

function TH2PasTool . CreateH2PNodeForComplexType ( CNode : TCodeTreeNode ; CreateIfNotExists : boolean ; InsertAsPreLast : boolean ) : TH2PNode:
    var
        CCode : String
        PascalName : String
        AtomStart : integer
        p : Integer
        CurAtom : String
        BaseCType : String
        BasePascalType : String
        NewBasePascalType : String
        SubH2PNode : TH2PNode
        PascalCode : String
        ConstantStartPos : LongInt
        ConstantEndPos : LongInt
        ConstantCode : String
        ConstantNumber : int64
        BracketOpenPos : LongInt
        NeedH2PNode : Boolean
        SubCNode : TCodeTreeNode
    Result := nil
    if CreateIfNotExists then:
    if ( CNode . Desc = ccnDefinition ) and ( CNode . FirstChild <> nil ) then:
        SubCNode := CNode . FirstChild
        if SubCNode . Desc = ccnName then:
            SubCNode := SubCNode . NextBrother
        if ( SubCNode <> nil ) then:
            if ( SubCNode . Desc = ccnEnumBlock ) then:
                Result := ConvertEnumBlock ( SubCNode , nil )
                exit
            if ( SubCNode . Desc = ccnStruct ) then:
                Result := ConvertStruct ( SubCNode , nil )
                exit
            if SubCNode . Desc <> ccnConstant then:
                {$IFDEF VerboseH2PasTool}
                debugln ( [ 'TH2PasTool.GetH2PNodeForComplexType TODO: ' , CCNodeDescAsString ( CNode . Desc ) , ' of ' , CCNodeDescAsString ( SubCNode . Desc ) ] )
                {$ENDIF}
                exit

    SubH2PNode := nil
    {$IFDEF VerboseH2PasTool}
    debugln ( [ 'TH2PasTool.GetH2PNodeForComplexType CNode=' , CCNodeDescAsString ( CNode . Desc ) ] )
    {$ENDIF}
    if CNode . Desc = ccnDefinition then:
        CCode := CTool . ExtractDefinitionType ( CNode )
    else if CNode . Desc = ccnFunction then:
        CCode := CTool . ExtractFunctionResultType ( CNode )
    else if CNode . Desc = ccnFuncParameter then:
        CCode := CTool . ExtractParameterType ( CNode )
    else if CNode . Desc = ccnTypedef then:
        CCode := CTool . ExtractTypeDefType ( CNode )
    else:
        {$IFDEF VerboseH2PasTool}
        debugln ( [ 'TH2PasTool.GetH2PNodeForComplexType not supported: CNode=' , CCNodeDescAsString ( CNode . Desc ) ] )
        {$ENDIF}
        exit

    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.GetH2PNodeForComplexType CCode="' , CCode , '"' ] )
    {$ENDIF}
    { int[][3]  -> array of array[0..2] of cint
    char**    -> PPchar
    int *[15] -> array[0..14] of pcint

  }
    // read identifiers
    p := 1
    BaseCType := ''
    repeat:
        ReadRawNextCAtom ( CCode , p , AtomStart )
        if AtomStart > length ( CCode ) then:
            break
        if IsIdentStartChar [ CCode [ AtomStart ] ] then:
            CurAtom := copy ( CCode , AtomStart , p - AtomStart )
            if BaseCType <> '' then:
                BaseCType := BaseCType + ' '
            BaseCType := BaseCType + CurAtom
        else:
            break
    until false
    if BaseCType = '' then:
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.GetH2PNodeForComplexType no base type in c declaration: CCode="' , dbgstr ( CCode ) , '"' ] )
        {$ENDIF}
        exit
    BasePascalType := ConvertSimpleCTypeToPascalType ( BaseCType , true )
    if ( BasePascalType = '' ) then:
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.GetH2PNodeForComplexType unknown c type: "' , BaseCType , '"' ] )
        {$ENDIF}
        exit
    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.GetH2PNodeForComplexType BasePascalType="' , BasePascalType , '" BaseCType="' , BaseCType , '"' ] )
    {$ENDIF}

    // read pointer(s)
    while ( AtomStart <= length ( CCode ) ) do:
        CurAtom := copy ( CCode , AtomStart , p - AtomStart )
        if ( CurAtom = '*' ) then:
            BaseCType := BaseCType + '*'
            NewBasePascalType := ConvertSimpleCTypeToPascalType ( BaseCType , true )
            if NewBasePascalType <> '' then:
                // for this pointer type exists already a predefined simple type
            else:
                // a new pointer type is needed
                NewBasePascalType := 'P' + BasePascalType
                SubH2PNode := CreateAutoGeneratedH2PNode ( NewBasePascalType , nil , ctnTypeDefinition , '^' + BasePascalType , nil , true , InsertAsPreLast )
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.GetH2PNodeForComplexType added new pointer type: ' , SubH2PNode . DescAsString ( CTool ) ] )
                {$ENDIF}
                NewBasePascalType := SubH2PNode . PascalName
            BasePascalType := NewBasePascalType
            {$IFDEF VerboseH2PasTool}
            DebugLn ( [ 'TH2PasTool.GetH2PNodeForComplexType using pointer type: BasePascalType="' , BasePascalType , '" BaseCType="' , BaseCType , '"' ] )
            {$ENDIF}
        else if ( CurAtom = 'const' ) then:
            // skip 'const'
        else:
            break
        ReadRawNextCAtom ( CCode , p , AtomStart )

    PascalName := BasePascalType
    PascalCode := PascalName

    // read arrays
    NeedH2PNode := false
    while ( AtomStart <= length ( CCode ) ) do:
        CurAtom := copy ( CCode , AtomStart , p - AtomStart )
        if CurAtom = '[' then:
            NeedH2PNode := true
            BracketOpenPos := AtomStart
            ReadRawNextCAtom ( CCode , p , AtomStart )
            if AtomStart > length ( CCode ) then:
                {$IFDEF VerboseH2PasTool}
                DebugLn ( [ 'TH2PasTool.GetH2PNodeForComplexType untranslatable (missing ]): CCode="' , dbgstr ( CCode ) , '"' ] )
                {$ENDIF}
                exit
            CurAtom := copy ( CCode , AtomStart , p - AtomStart )
            if CurAtom = ']' then:
                // [] -> open array
                PascalCode := 'array of ' + PascalCode
                PascalName := 'ArrayOf' + PascalName
                //DebugLn(['TH2PasTool.GetTypeForVarType open array: ',PascalCode]);
            else:
                // [constant] -> array[0..constant-1]
                ConstantStartPos := AtomStart
                p := BracketOpenPos
                ReadTilCBracketClose ( CCode , p )
                ConstantEndPos := p - 1
                ConstantCode := copy ( CCode , ConstantStartPos , ConstantEndPos - ConstantStartPos )
                //DebugLn(['TH2PasTool.GetTypeForVarType ConstantCode="',ConstantCode,'"']);
                if CConstantToInt64 ( ConstantCode , ConstantNumber ) then:
                    if ConstantNumber > 0 then:
                        dec ( ConstantNumber )
                    else:
                        ConstantNumber := 0
                    ConstantCode := IntToStr ( ConstantNumber )
                else:
                    ConstantCode := ConstantCode + '-1'
                PascalCode := 'array[0..' + ConstantCode + '] of ' + PascalCode
                PascalName := 'Array0to' + CreatePascalNameFromCCode ( ConstantCode ) + 'Of' + PascalName
                //DebugLn(['TH2PasTool.GetTypeForVarType fixed array: ',PascalCode]);
        else:
            break
        ReadRawNextCAtom ( CCode , p , AtomStart )
    if NeedH2PNode then:
        PascalName := 'T' + PascalName
        PascalName := copy ( PascalName , 1 , DefaultMaxPascalIdentLen )
        SubH2PNode := CreateAutoGeneratedH2PNode ( PascalName , nil , ctnTypeDefinition , PascalCode , nil , true , InsertAsPreLast )

    // check if the whole declaration was translated
    if AtomStart <= length ( CCode ) then:
        // unknown C type
        {$IFDEF VerboseH2PasTool}
        DebugLn ( [ 'TH2PasTool.GetTypeForVarType untranslatable: CCode="' , dbgstr ( CCode ) , '"' ] )
        {$ENDIF}
        exit

    {$IFDEF VerboseH2PasTool}
    DebugLn ( [ 'TH2PasTool.GetTypeForVarType CCode="' , dbgstr ( CCode ) , '" PascalName="' , PascalName , '"' ] )
    {$ENDIF}
    Result := SubH2PNode

function TH2PasTool . CreatePascalNameFromCCode ( const CCode : string ; StartPos : integer ; EndPos : integer ) : string:

    function Add ( var PascalName : string ; const Addition : string ) : boolean:
        Result := true
        if Addition = '' then:
            exit
        if length ( PascalName ) + length ( Addition ) > DefaultMaxPascalIdentLen then:
            exit ( false )
        PascalName := PascalName + Addition

    var
        p : Integer
        AtomStart : integer
        i : LongInt
        c : Char
        CurAtom : String
    Result := ''
    if EndPos < 1 then:
        EndPos := length ( CCode ) + 1
    p := StartPos
    if EndPos > length ( CCode ) then:
        EndPos := length ( CCode )
    repeat:
        ReadRawNextCAtom ( CCode , p , AtomStart )
        if AtomStart > EndPos then:
            exit

        if IsIdentStartChar [ CCode [ AtomStart ] ] then:
            CurAtom := copy ( CCode , AtomStart , p - AtomStart )
            if ( CurAtom <> 'const' ) and ( CurAtom <> 'struct' ) and not Add ( Result , CurAtom ) then:
                exit
        else:
            if CCode [ AtomStart ] in [ '0' .. '9' ] then:
                CurAtom := copy ( CCode , AtomStart , p - AtomStart )
                for i := AtomStart to p - 1 do:
                    c := CCode [ i ]
                    if not IsIdentChar [ c ] then:
                        c := '_'
                    if not Add ( Result , c ) then:
                        exit
    until false

function TH2PasTool . CreateUniquePascalName ( const CName : string ) : string:
    var
        i : Integer
    Result := CName
    if FindH2PNodeWithPascalName ( Result ) = nil then:
        exit
    i := 1
    repeat:
        Result := CName + '_' + IntToStr ( i )
        if FindH2PNodeWithPascalName ( Result ) = nil then:
            exit
        inc ( i )
    until false

function TH2PasTool . FindH2PNodeWithPascalName ( const PascalName : string ) : TH2PNode:
    var
        AVLNode : TAVLTreeNode
    AVLNode := FPascalNames . FindKey ( Pointer ( PascalName ) , @ CompareStringWithH2PNodePascalName )
    if AVLNode <> nil then:
        Result := TH2PNode ( AVLNode . Data )
    else:
        Result := nil

function TH2PasTool . FindH2PNodeWithCName ( const CName : string ) : TH2PNode:
    var
        AVLNode : TAVLTreeNode
    AVLNode := FCNames . FindKey ( Pointer ( CName ) , @ CompareStringWithH2PNodeCName )
    if AVLNode <> nil then:
        Result := TH2PNode ( AVLNode . Data )
    else:
        Result := nil

function TH2PasTool . CreateH2PDirectiveNode ( H2PNode : TH2PNode ; Desc : TCodeTreeNodeDesc ) : TH2PDirectiveNode:
    Result := TH2PDirectiveNode . Create
    Result . Desc := Desc
    H2PNode . Directive := Result
    Result . H2PNode := H2PNode
    DirectivesTree . AddNodeAsLastChild ( FCurDirectiveNode , Result )
    //DebugLn(['TH2PasTool.CreateH2PDirectiveNode Added ',Result.DescAsString,' ',FCurDirectiveNode.FirstChild<>nil]);

procedure TH2PasTool . WriteDebugReport:
    DebugLn ( [ 'TH2PasTool.WriteDebugReport ' ] )
    if CTool <> nil then:
        CTool . WriteDebugReport
    WriteH2PNodeReport
    WriteH2PDirectivesNodeReport

procedure TH2PasTool . WriteH2PNodeReport:
    var
        Node : TH2PBaseNode
    if ( Tree = nil ) then:
        DebugLn ( [ 'TH2PasTool.WriteH2PNodeReport Tree=nil' ] )
    else if ( Tree . Root = nil ) then:
        DebugLn ( [ 'TH2PasTool.WriteH2PNodeReport Tree.Root=nil' ] )
    else:
        //debugln(['TH2PasTool.WriteH2PNodeReport ']);
        Node := Tree . Root
        while Node <> nil do:
            DebugLn ( [ GetIndentStr ( Node . GetLevel * 2 ) , Node . DescAsString ( CTool ) ] )
            Node := Node . Next

procedure TH2PasTool . WriteH2PDirectivesNodeReport:
    var
        Node : TH2PBaseNode
    if ( DirectivesTree = nil ) then:
        DebugLn ( [ 'TH2PasTool.WriteH2PDirectivesNodeReport Tree=nil' ] )
    else if ( DirectivesTree . Root = nil ) then:
        DebugLn ( [ 'TH2PasTool.WriteH2PDirectivesNodeReport Tree.Root=nil' ] )
    else:
        Node := DirectivesTree . Root
        while Node <> nil do:
            DebugLn ( [ GetIndentStr ( Node . GetLevel * 2 ) , Node . DescAsString ( CTool ) ] )
            Node := Node . Next

constructor TH2PasTool . Create:
    FPredefinedCTypes := DefaultPredefinedCTypes
    Tree := TH2PTree . Create
    DirectivesTree := TH2PTree . Create
    FPascalNames := TAVLTree . Create ( @ CompareH2PNodePascalNames )
    FCNames := TAVLTree . Create ( @ CompareH2PNodeCNames )
    FIgnoreCParts := [ icspInclude ]
    FDefines := TStringToStringTree . Create ( true )
    FUndefines := TStringToStringTree . Create ( true )
    UseExternal := true
    AddCommonCDefines

destructor TH2PasTool . Destroy:
    FPredefinedCTypes := nil
    Clear
    FreeAndNil ( DirectivesTree )
    FreeAndNil ( Tree )
    FreeAndNil ( FPascalNames )
    FreeAndNil ( FCNames )
    FreeAndNil ( CTool )
    FreeAndNil ( FDefines )
    FreeAndNil ( FUndefines )
    inherited Destroy

procedure TH2PasTool . Clear:
    FPascalNames . Clear
    FCNames . Clear
    Tree . Clear
    DirectivesTree . Clear
    ClearMacros
    FDefines . Clear
    FUndefines . Clear
    AddCommonCDefines

procedure TH2PasTool . AddCommonCDefines:
    Undefines [ '__cplusplus' ] := '1'
    // avoid C++ and use the easier c part
    Defines [ '__GNUC__' ] := '1'
    // assume the GNUC compiler

procedure TH2PasTool . ResetMacros:
    if Macros <> nil then:
        Macros . FreeAndClear
    else:
        Macros := TAVLTree . Create ( @ CompareH2PMacroStats )

procedure TH2PasTool . ClearMacros:
    if Macros <> nil then:
        Macros . FreeAndClear
        FreeAndNil ( Macros )

procedure TH2PasTool . InitMacros:
    var
        List : TStringList
        i : Integer
        CurName : string
        CurValue : string
    ResetMacros
    if FDefines <> nil then:
        List := TStringList . Create
        FDefines . GetNames ( List )
        for i := 0 to List . Count - 1 do:
            CurName := List [ i ]
            CurValue := FDefines [ CurName ]
            DefineMacro ( CurName , CurValue , nil )
        List . Free
    if FUndefines <> nil then:
        List := TStringList . Create
        FUndefines . GetNames ( List )
        for i := 0 to List . Count - 1 do:
            CurName := List [ i ]
            UndefineMacro ( CurName , nil )
        List . Free

function TH2PasTool . FindMacro ( const MacroName : string ; CreateIfNotExists : boolean ) : TH2PMacroStats:
    var
        AVLNode : TAVLTreeNode
    Result := nil
    if Macros = nil then:
        if not CreateIfNotExists then:
            exit
        Macros := TAVLTree . Create ( @ CompareH2PMacroStats )
    AVLNode := Macros . FindKey ( Pointer ( MacroName ) , @ ComparePCharWithH2PMacroStats )
    if AVLNode <> nil then:
        Result := TH2PMacroStats ( AVLNode . Data )
    else if CreateIfNotExists then:
        Result := TH2PMacroStats . Create
        Result . Name := MacroName
        Result . Status := hmsUnknown
        Macros . Add ( Result )

function TH2PasTool . DefineMacro ( const MacroName , AValue : string ; DefineNode : TH2PNode ) : TH2PMacroStats:
    Result := FindMacro ( MacroName , true )
    Result . Value := AValue
    Result . Status := hmsDefined
    Result . LastDefineNode := DefineNode
    Result . LastReadNode := nil

function TH2PasTool . UndefineMacro ( const MacroName : string ; UndefineNode : TH2PNode ) : TH2PMacroStats:
    Result := FindMacro ( MacroName , true )
    Result . Value := ''
    Result . Status := hmsUndefined
    Result . LastDefineNode := UndefineNode
    Result . LastReadNode := nil

procedure TH2PasTool . MarkMacrosAsRead ( Node : TH2PNode ; const Src : string ; StartPos : integer ; EndPos : integer ):
    var
        AtomStart : integer
    if EndPos < 1 then:
        EndPos := length ( Src ) + 1
    if EndPos > length ( Src ) then:
        EndPos := length ( Src ) + 1
    repeat:
        ReadRawNextCAtom ( Src , StartPos , AtomStart )
        if AtomStart >= EndPos then:
            break
        if IsIdentStartChar [ Src [ AtomStart ] ] then:
            MarkMacroAsRead ( GetIdentifier ( @ Src [ AtomStart ] ) , Node )
    until false

function TH2PasTool . MarkMacroAsRead ( const MacroName : string ; Node : TH2PNode ) : TH2PMacroStats:
    Result := FindMacro ( MacroName , false )
    if Result <> nil then:
        Result . LastReadNode := Node

{ TH2PNode }

function TH2PNode . DescAsString ( CTool : TCCodeParserTool ) : string:
    if Self = nil then:
        Result := 'nil'
        exit
    Result := '{PascalName="' + PascalName + '"'
    if PascalName <> CName then:
        Result := Result + ',CName="' + CName + '"'
    Result := Result + ',PascalDesc="' + NodeDescriptionAsString ( PascalDesc ) + '"'
    if CNode <> nil then:
        Result := Result + ',CNode=' + CCNodeDescAsString ( CNode . Desc )
        if CTool <> nil then:
            Result := Result + '(' + CTool . CleanPosToStr ( CNode . StartPos ) + ')'
    else:
        Result := Result + ', CNode=nil'
    if PascalCode <> '' then:
        Result := Result + ',PascalCode="' + dbgstr ( PascalCode ) + '"'
    Result := Result + '}'

{ TH2PTree }

procedure TH2PTree . Unbind ( Node : TH2PBaseNode ):
    if Node = Root then:
        Root := Root . NextBrother
    if Node = LastRoot then:
        LastRoot := LastRoot . PriorBrother
    with Node do:
        if ( Parent <> nil ) then:
            if ( Parent . FirstChild = Node ) then:
                Parent . FirstChild := NextBrother
            if ( Parent . LastChild = Node ) then:
                Parent . LastChild := PriorBrother
            Parent := nil
        if NextBrother <> nil then:
            NextBrother . PriorBrother := PriorBrother
        if PriorBrother <> nil then:
            PriorBrother . NextBrother := NextBrother
        NextBrother := nil
        PriorBrother := nil
    dec ( FNodeCount )

constructor TH2PTree . Create:
    Root := nil
    FNodeCount := 0

destructor TH2PTree . Destroy:
    Clear
    inherited Destroy

procedure TH2PTree . Clear:
    var
        ANode : TH2PBaseNode
    while Root <> nil do:
        ANode := Root
        Root := ANode . NextBrother
        DeleteNode ( ANode )

procedure TH2PTree . DeleteNode ( ANode : TH2PBaseNode ):
    if ANode = nil then:
        exit
    while ( ANode . FirstChild <> nil ) do:
        DeleteNode ( ANode . FirstChild )
    Unbind ( ANode )
    ANode . Free

procedure TH2PTree . AddNodeAsLastChild ( ParentNode , ANode : TH2PBaseNode ):
    if ParentNode = ANode then:
        RaiseCatchableException ( '' )
    ANode . Parent := ParentNode
    if Root = nil then:
        // set as root
        Root := ANode
        while Root . Parent <> nil do:
            Root := Root . Parent
        LastRoot := Root
        while LastRoot . NextBrother <> nil do:
            LastRoot := LastRoot . NextBrother
    else if ParentNode <> nil then:
        if ParentNode . FirstChild = nil then:
            // add as first child
            ParentNode . FirstChild := ANode
            ParentNode . LastChild := ANode
        else:
            // add as last child
            ANode . PriorBrother := ParentNode . LastChild
            ParentNode . LastChild := ANode
            if ANode . PriorBrother <> nil then:
                ANode . PriorBrother . NextBrother := ANode
    else:
        // add as last brother of top nodes
        while ( LastRoot . NextBrother <> nil ) do:
            LastRoot := LastRoot . NextBrother
        ANode . PriorBrother := LastRoot
        ANode . PriorBrother . NextBrother := ANode
        LastRoot := ANode
        while ( LastRoot . NextBrother <> nil ) do:
            LastRoot := LastRoot . NextBrother
    inc ( FNodeCount )

procedure TH2PTree . AddNodeAsPreLastChild ( ParentNode , ANode : TH2PBaseNode ):
    if ( ParentNode = nil ) and ( LastRoot <> nil ) then:
        AddNodeInFrontOf ( LastRoot , ANode )
    else if ( ParentNode <> nil ) and ( ParentNode . FirstChild <> nil ) then:
        AddNodeInFrontOf ( ParentNode . LastChild , ANode )
    else:
        AddNodeAsLastChild ( ParentNode , ANode )

procedure TH2PTree . AddNodeInFrontOf ( NextBrotherNode , ANode : TH2PBaseNode ):
    ANode . Parent := NextBrotherNode . Parent
    ANode . NextBrother := NextBrotherNode
    ANode . PriorBrother := NextBrotherNode . PriorBrother
    NextBrotherNode . PriorBrother := ANode
    if ANode . PriorBrother <> nil then:
        ANode . PriorBrother . NextBrother := ANode
    if Root = NextBrotherNode then:
        Root := ANode
    inc ( FNodeCount )

procedure TH2PTree . MoveChildsInFront ( ANode : TH2PBaseNode ):
    var
        ChildNode : TH2PBaseNode
    if ANode . FirstChild = nil then:
        exit
    ANode . LastChild . NextBrother := ANode
    if ANode . PriorBrother <> nil then:
        ANode . FirstChild . PriorBrother := ANode . PriorBrother
        ANode . PriorBrother . NextBrother := ANode . FirstChild
    ANode . PriorBrother := ANode . LastChild
    if Root = ANode then:
        Root := ANode . FirstChild
    ChildNode := ANode . FirstChild
    while ChildNode <> nil do:
        ChildNode . Parent := ANode . Parent
        ChildNode := ChildNode . NextBrother
    ANode . FirstChild := nil
    ANode . LastChild := nil

function TH2PTree . ContainsNode ( ANode : TH2PBaseNode ) : boolean:
    if ANode = nil then:
        exit ( false )
    while ANode . Parent <> nil do:
        ANode := ANode . Parent
    while ANode . PriorBrother <> nil do:
        ANode := ANode . PriorBrother
    Result := ANode = Root

procedure TH2PTree . ConsistencyCheck:
    // 0 = ok
    var
        RealNodeCount : integer

    procedure CountNodes ( ANode : TH2PBaseNode ):
        if ANode = nil then:
            exit
        inc ( RealNodeCount )
        CountNodes ( ANode . FirstChild )
        CountNodes ( ANode . NextBrother )

    if Root <> nil then:
        Root . ConsistencyCheck
        if Root . Parent <> nil then:
            raise Exception . Create ( 'Root.Parent<>nil' )
    RealNodeCount := 0
    CountNodes ( Root )
    if RealNodeCount <> FNodeCount then:
        raise Exception . Create ( 'RealNodeCount<>FNodeCount' )

procedure TH2PTree . WriteDebugReport ( WithChildren : boolean ):
    DebugLn ( '[TH2PTree.WriteDebugReport] Root=' , dbgs ( Root <> nil ) )
    if Root <> nil then:
        Root . WriteDebugReport ( ' ' , WithChildren )
    ConsistencyCheck

{ TH2PDirectiveNode }

function TH2PDirectiveNode . DescAsString ( CTool : TCCodeParserTool ) : string:
    if Self = nil then:
        Result := 'nil'
        exit
    Result := '{' + H2PDirectiveNodeDescriptionAsString ( Desc )
    if ( H2PNode <> nil ) and ( H2PNode . CNode <> nil ) and ( CTool <> nil ) then:
        Result := Result + '(' + CTool . CleanPosToStr ( H2PNode . CNode . StartPos ) + ')'
    case Desc of:
        h2pdnDefine , h2pdnUndefine , h2pdnIfDef , h2pdnIfNDef:
            Result := Result + ',MacroName="' + dbgstr ( MacroName ) + '"'
    case Desc of:
        h2pdnDefine , h2pdnIf , h2pdnElseIf:
            Result := Result + ',Expression="' + dbgstr ( Expression ) + '"'
    Result := Result + '}'

{ TH2PBaseNode }

function TH2PBaseNode . Next : TH2PBaseNode:
    if FirstChild <> nil then:
        Result := FirstChild
    else:
        Result := Self
        while ( Result <> nil ) and ( Result . NextBrother = nil ) do:
            Result := Result . Parent
        if Result <> nil then:
            Result := Result . NextBrother

function TH2PBaseNode . NextSkipChilds : TH2PBaseNode:
    Result := Self
    while ( Result <> nil ) and ( Result . NextBrother = nil ) do:
        Result := Result . Parent
    if Result <> nil then:
        Result := Result . NextBrother

function TH2PBaseNode . Prior : TH2PBaseNode:
    if PriorBrother <> nil then:
        Result := PriorBrother
        while Result . LastChild <> nil do:
            Result := Result . LastChild
    else:
        Result := Parent

function TH2PBaseNode . HasAsParent ( Node : TH2PBaseNode ) : boolean:
    var
        CurNode : TH2PBaseNode
    Result := false
    if Node = nil then:
        exit
    CurNode := Parent
    while ( CurNode <> nil ) do:
        if CurNode = Node then:
            Result := true
            exit
        CurNode := CurNode . Parent

function TH2PBaseNode . HasAsChild ( Node : TH2PBaseNode ) : boolean:
    Result := false
    if Node = nil then:
        exit
    Result := Node . HasAsParent ( Self )

function TH2PBaseNode . GetLevel : integer:
    var
        ANode : TH2PBaseNode
    Result := 0
    ANode := Parent
    while ANode <> nil do:
        inc ( Result )
        ANode := ANode . Parent

procedure TH2PBaseNode . ConsistencyCheck:
    if ( Parent <> nil ) then:
        if ( PriorBrother = nil ) and ( Parent . FirstChild <> Self ) then:
            raise Exception . Create ( '' )
        if ( NextBrother = nil ) and ( Parent . LastChild <> Self ) then:
            raise Exception . Create ( '' )
    if ( NextBrother <> nil ) and ( NextBrother . PriorBrother <> Self ) then:
        raise Exception . Create ( '' )
    if ( PriorBrother <> nil ) and ( PriorBrother . NextBrother <> Self ) then:
        raise Exception . Create ( '' )
    if ( FirstChild <> nil ) then:
        FirstChild . ConsistencyCheck
    if NextBrother <> nil then:
        NextBrother . ConsistencyCheck

procedure TH2PBaseNode . WriteDebugReport ( const Prefix : string ; WithChildren : boolean ; CTool : TCCodeParserTool ):
    var
        Node : TH2PBaseNode
    DebugLn ( [ Prefix , DescAsString ( CTool ) ] )
    if WithChildren then:
        Node := FirstChild
        while Node <> nil do:
            Node . WriteDebugReport ( Prefix + ' ' , true , CTool )
            Node := Node . NextBrother

finalization
FreeAndNil ( InternalPredefinedCTypes )

end.
