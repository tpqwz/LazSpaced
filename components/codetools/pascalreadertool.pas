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
    TPascalReaderTool enhances TPascalParserTool.
    This tool provides a lot of useful functions to read the output of the
    TPascalParserTool.
}
unit PascalReaderTool

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$H+}

interface

{$I codetools.inc}

// LazUtils
// Codetools
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , LazFileUtils , LazDbgLog , FileProcs , CodeToolsStrConsts , CodeTree , CodeCache , CodeAtom , PascalParserTool , KeywordFuncLists , BasicCodeTools , LinkScanner

type
    TPascalHintModifier = ( phmDeprecated , phmPlatform , phmLibrary , phmUnimplemented , phmExperimental )
    TPascalHintModifiers = set of TPascalHintModifier

    TEPRIRange = ( epriInCode , epriInComment , epriInDirective )

    //the scope groups of pascal methods.
    //please note that Destructor is principally a method and thus is not listed here -> you cannot define "procedure Destroy;" and "destructor Destroy" in one class
    TPascalMethodGroup = ( mgMethod , mgConstructor , mgClassConstructor , mgClassDestructor , mgClassOperator )

    TPascalMethodHeader = record:
        Name , ResultType : string
        Group : TPascalMethodGroup

    //same class same unit
    //same unit different class
    //ancestor class different unit
    TClassSectionVisibility = ( csvEverything , csvPrivateAndHigher , csvProtectedAndHigher , csvPublicAndHigher )
    //other class other unit

    TCorrespondingProcSearch = ( cpsAny , cpsUp , cpsDown )

    TOnEachPRIdentifier = procedure ( Sender : TPascalParserTool ; IdentifierCleanPos : integer ; Range : TEPRIRange ; Node : TCodeTreeNode ; Data : Pointer ; var Abort : boolean ; RefsStart : integer ) of object

    { TPascalReaderTool }

    TPascalReaderTool = class ( TPascalParserTool ):
        protected
        CachedSourceName : string
        procedure RaiseStrConstExpected ( id : int64 )
        public
        function GetNodeMainPos ( Node : TCodeTreeNode ) : integer

        // general extraction
        function ExtractNode ( ANode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string
        function ExtractCode ( StartPos , EndPos : integer ; Attr : TProcHeadAttributes ) : string
        function ExtractBrackets ( BracketStartPos : integer ; Attr : TProcHeadAttributes ) : string
        function ExtractIdentifierWithPoints ( StartPos : integer ; ExceptionOnError : boolean ) : string
        function ExtractIdentifierWithPointsOutEndPos ( StartPos : integer ; out EndPos : integer ; StopAtLen : integer = 0 ) : string
        function ExtractIdentifierWithPointsOutEndPos ( StartPos : integer ; out Comment : string ; out EndPos : integer ; StopAtLen : integer = 0 ) : string
        function ExtractNextTypeRef ( Add : boolean ; const Attr : TProcHeadAttributes ) : boolean
        function ExtractNextSpecializeParams ( Add : boolean ; const Attr : TProcHeadAttributes ) : boolean
        function ExtractIdentCharsFromStringConstant ( StartPos , MinPos , MaxPos , MaxLen : integer ) : string
        function ReadStringConstantValue ( StartPos : integer ) : string
        function GetNodeIdentifier ( Node : TCodeTreeNode ) : PChar
        function GetHintModifiers ( Node : TCodeTreeNode ) : TPascalHintModifiers
        function GetNodeNamePath ( Node : TCodeTreeNode ; WithLineCol : boolean = false ; WithFilename : boolean = false ) : string
        // for debugging

        procedure ForEachIdentifierInCleanSrc ( StartPos , EndPos : integer ; SkipComments : boolean ; Node : TCodeTreeNode ; const OnIdentifier : TOnEachPRIdentifier ; Data : pointer ; var Abort : boolean ; RefsStart : integer )
        // range in clean source
        procedure ForEachIdentifierInNode ( Node : TCodeTreeNode ; SkipComments : boolean ; const OnIdentifier : TOnEachPRIdentifier ; Data : Pointer ; var Abort : boolean ; RefsStart : integer )
        // node and child nodes
        procedure ForEachIdentifier ( SkipComments : boolean ; const OnIdentifier : TOnEachPRIdentifier ; Data : Pointer ; RefsStart : integer )
        // whole unit/program

        // properties
        function ExtractPropType ( PropNode : TCodeTreeNode ; InUpperCase , EmptyIfIndexed : boolean ) : string
        function MoveCursorToPropType ( PropNode : TCodeTreeNode ) : boolean
        function MoveCursorToPropName ( PropNode : TCodeTreeNode ) : boolean
        procedure MoveCursorBehindPropName ( PropNode : TCodeTreeNode )
        function ExtractPropName ( PropNode : TCodeTreeNode ; InUpperCase : boolean ) : string
        function ExtractProperty ( PropNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string
        function GetPropertyNameIdentifier ( PropNode : TCodeTreeNode ) : PChar
        function GetPropertyTypeIdentifier ( PropNode : TCodeTreeNode ) : PChar
        function PositionInPropertyName ( PropNode : TCodeTreeNode ; CleanPos : integer ) : boolean
        function PropertyIsDefault ( PropertyNode : TCodeTreeNode ) : boolean
        function PropertyNodeHasParamList ( PropNode : TCodeTreeNode ) : boolean
        function PropNodeIsTypeLess ( PropNode : TCodeTreeNode ) : boolean
        function PropertyHasSpecifier ( PropNode : TCodeTreeNode ; const UpperKeyword : string ; ExceptionOnNotFound : boolean = true ) : boolean

        // procs
        function ExtractProcName ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string
        function ExtractProcHead ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string
        function ExtractProcHeadWithGroup ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : TPascalMethodHeader
        function ExtractProcedureHeader ( CursorPos : TCodeXYPosition ; Attributes : TProcHeadAttributes ; out ProcHead : string ) : boolean
        function ExtractClassNameOfProcNode ( ProcNode : TCodeTreeNode ; AddParentClasses : boolean = true ; KeepGeneric : boolean = false ) : string
        function GetProcNameIdentifier ( ProcNode : TCodeTreeNode ) : PChar
        function FindProcNode ( StartNode : TCodeTreeNode ; const AProcHead : string ; AProcSpecType : TPascalMethodGroup ; Attr : TProcHeadAttributes ; Visibility : TClassSectionVisibility = csvEverything ) : TCodeTreeNode; overload;
        function FindProcNode ( StartNode : TCodeTreeNode ; const AProcHead : TPascalMethodHeader ; Attr : TProcHeadAttributes ; Visibility : TClassSectionVisibility = csvEverything ) : TCodeTreeNode; overload;
        function FindCorrespondingProcNode ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes = [ phpInUpperCase ] ; Search : TCorrespondingProcSearch = cpsAny ) : TCodeTreeNode
        function FindCorrespondingProcParamNode ( ProcParamNode : TCodeTreeNode ; Attr : TProcHeadAttributes = [ phpInUpperCase ] ; Search : TCorrespondingProcSearch = cpsAny ) : TCodeTreeNode
        function FindProcBody ( ProcNode : TCodeTreeNode ) : TCodeTreeNode
        function FindMostOuterProcNode ( ProcNode : TCodeTreeNode ) : TCodeTreeNode
        function ProcBodyIsEmpty ( ProcNode : TCodeTreeNode ) : boolean
        function ExtractProcedureGroup ( ProcNode : TCodeTreeNode ) : TPascalMethodGroup
        function ExtractFuncResultType ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string
        procedure MoveCursorToFirstProcSpecifier ( ProcNode : TCodeTreeNode )
        function MoveCursorToProcSpecifier ( ProcNode : TCodeTreeNode ; ProcSpec : TProcedureSpecifier ) : boolean
        procedure MoveCursorToProcName ( ProcNode : TCodeTreeNode ; SkipClassName : boolean )
        procedure MoveCursorBehindProcName ( ProcNode : TCodeTreeNode )
        function PositionInProcName ( ProcNode : TCodeTreeNode ; SkipClassName : boolean ; CleanPos : integer ) : boolean
        function PositionInFuncResultName ( ProcNode : TCodeTreeNode ; CleanPos : integer ) : boolean
        function ProcNodeHasSpecifier ( ProcNode : TCodeTreeNode ; ProcSpec : TProcedureSpecifier ) : boolean
        function ProcNodeHasParamList ( ProcNode : TCodeTreeNode ) : boolean
        function ProcNodeHasOfObject ( ProcNode : TCodeTreeNode ) : boolean
        function GetProcParamList ( ProcNode : TCodeTreeNode ) : TCodeTreeNode
        function GetProcResultNode ( ProcNode : TCodeTreeNode ) : TCodeTreeNode
        function NodeIsInAMethod ( Node : TCodeTreeNode ) : boolean
        function NodeIsMethodDecl ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsMethodBody ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsClassMethod ( ProcNode : TCodeTreeNode ) : boolean
        function GetMethodOfBody ( Node : TCodeTreeNode ) : TCodeTreeNode
        function NodeIsFunction ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsInsideFunction ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsClassConstructorOrDestructor ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsConstructor ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsDestructor ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsForwardProc ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsNestedProc ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsOperator ( ProcNode : TCodeTreeNode ) : boolean
        function NodeIsResultIdentifier ( Node : TCodeTreeNode ) : boolean
        function NodeIsResultType ( Node : TCodeTreeNode ) : boolean

        // classes
        function ExtractClassName ( Node : TCodeTreeNode ; InUpperCase : boolean ; WithParents : boolean = true ; WithGenericParams : boolean = false ) : string
        function ExtractClassPath ( Node : TCodeTreeNode ) : string
        function ExtractClassInheritance ( ClassNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string
        // nested: A.B
        function FindClassNode ( StartNode : TCodeTreeNode ; const AClassName : string ; IgnoreForwards , IgnoreNonForwards : boolean ) : TCodeTreeNode
        function FindClassNodeBackwards ( StartNode : TCodeTreeNode ; const AClassName : string ; IgnoreForwards , IgnoreNonForwards : boolean ) : TCodeTreeNode
        function FindNestedClass ( RootClassNode : TCodeTreeNode ; AClassName : PChar ; SkipFirst : boolean ) : TCodeTreeNode
        function FindClassNode ( CursorNode : TCodeTreeNode ) : TCodeTreeNode
        function FindClassNodeForMethodBody ( ProcNode : TCodeTreeNode ; IgnoreForwards , IgnoreNonForwards : boolean ) : TCodeTreeNode
        function FindClassOrInterfaceNode ( CursorNode : TCodeTreeNode ; FindClassOfMethod : boolean = false ) : TCodeTreeNode
        function FindClassSection ( ClassNode : TCodeTreeNode ; NodeDesc : TCodeTreeNodeDesc ) : TCodeTreeNode
        function FindLastClassSection ( ClassNode : TCodeTreeNode ; NodeDesc : TCodeTreeNodeDesc ) : TCodeTreeNode
        function GetClassVisibility ( Node : TCodeTreeNode ) : TCodeTreeNodeDesc
        function FindClassNodeInInterface ( const AClassName : string ; IgnoreForwards , IgnoreNonForwards , ErrorOnNotFound : boolean ) : TCodeTreeNode
        function FindClassNodeInUnit ( const AClassName : string ; IgnoreForwards , IgnoreNonForwards , IgnoreImplementation , ErrorOnNotFound : boolean ) : TCodeTreeNode
        function FindFirstIdentNodeInClass ( ClassNode : TCodeTreeNode ) : TCodeTreeNode
        function FindLastIdentNodeInClass ( ClassNode : TCodeTreeNode ) : TCodeTreeNode
        function FindNextIdentNodeInClass ( Node : TCodeTreeNode ) : TCodeTreeNode
        function FindPriorIdentNodeInClass ( Node : TCodeTreeNode ) : TCodeTreeNode
        function ClassSectionNodeStartsWithWord ( ANode : TCodeTreeNode ) : boolean
        function IsClassNode ( Node : TCodeTreeNode ) : boolean
        // class, not object
        function FindInheritanceNode ( ClassNode : TCodeTreeNode ) : TCodeTreeNode
        function FindHelperForNode ( HelperNode : TCodeTreeNode ) : TCodeTreeNode
        function FindClassExternalNode ( ClassNode : TCodeTreeNode ) : TCodeTreeNode
        function IdentNodeIsInVisibleClassSection ( Node : TCodeTreeNode ; Visibility : TClassSectionVisibility ) : Boolean

        // records
        function ExtractRecordCaseType ( RecordCaseNode : TCodeTreeNode ) : string

        // variables, types
        function FindVarNode ( StartNode : TCodeTreeNode ; const UpperVarName : string ; Visibility : TClassSectionVisibility = csvEverything ) : TCodeTreeNode
        function FindTypeNodeOfDefinition ( DefinitionNode : TCodeTreeNode ) : TCodeTreeNode
        function NodeIsPartOfTypeDefinition ( ANode : TCodeTreeNode ) : boolean
        function ExtractDefinitionNodeType ( DefinitionNode : TCodeTreeNode ) : string
        function ExtractDefinitionName ( DefinitionNode : TCodeTreeNode ) : string
        function FindDefinitionNameNode ( DefinitionNode : TCodeTreeNode ) : TCodeTreeNode
        function PositionInDefinitionName ( DefinitionNode : TCodeTreeNode ; CleanPos : integer ) : boolean
        function MoveCursorToParameterSpecifier ( DefinitionNode : TCodeTreeNode ) : boolean
        function GetFirstGroupVarNode ( VarNode : TCodeTreeNode ) : TCodeTreeNode
        function NodeIsIdentifierInInterface ( Node : TCodeTreeNode ) : boolean
        function NodeCanHaveForwardType ( TypeNode : TCodeTreeNode ) : boolean
        function NodeIsForwardType ( TypeNode : TCodeTreeNode ) : boolean
        // forward class/interface/object, not pointer
        function FindForwardTypeNode ( TypeNode : TCodeTreeNode ; SearchFirst : boolean ) : TCodeTreeNode
        // find for a type the forward type node
        function FindTypeOfForwardNode ( TypeNode : TCodeTreeNode ) : TCodeTreeNode
        // find the forward type for a type node
        function FindEndOfWithExpr ( WithVarNode : TCodeTreeNode ) : integer
        function ExtractWithBlockExpression ( WithVarNode : TCodeTreeNode ; Attr : TProcHeadAttributes = [ ] ) : string
        function FindWithBlockStatement ( WithVarNode : TCodeTreeNode ) : TCodeTreeNode

        // arrays
        function ExtractArrayRange ( ArrayNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string
        function ExtractArrayRanges ( ArrayNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string

        // enums
        function FindEnumWithName ( EnumType : TCodeTreeNode ; const aName : string ) : TCodeTreeNode

        // module sections
        function ExtractSourceName : string
        function GetSourceNamePos ( out NamePos : TAtomPosition ) : boolean
        function GetSourceName ( DoBuildTree : boolean = true ) : string
        function GetSourceNameNode : TCodeTreeNode
        function GetSourceType : TCodeTreeNodeDesc
        function PositionInSourceName ( CleanPos : integer ) : boolean

        // uses sections
        procedure MoveCursorToUsesStart ( UsesNode : TCodeTreeNode )
        procedure MoveCursorToUsesEnd ( UsesNode : TCodeTreeNode )
        function ReadNextUsedUnit ( out UnitNameRange , InAtom : TAtomPosition ; SyntaxExceptions : boolean = true ) : boolean
        procedure ReadPriorUsedUnit ( out UnitNameRange , InAtom : TAtomPosition )
        function ExtractUsedUnitNameAtCursor ( InFilename : PAnsiString = nil ) : string
        function ExtractUsedUnitName ( UseUnitNode : TCodeTreeNode ; InFilename : PAnsiString = nil ) : string
        function ReadAndCompareUsedUnit ( const AnUnitName : string ) : boolean

        // comments
        function CleanPosIsInComment ( CleanPos , CleanCodePosInFront : integer ; out CommentStart , CommentEnd : integer ; OuterCommentBounds : boolean = true ) : boolean
        function FindCommentInFront ( const StartPos : TCodeXYPosition ; const CommentText : string ; InvokeBuildTree , SearchInParentNode , WithCommentBounds , CaseSensitive , IgnoreSpaces , CompareOnlyStart : boolean ; out CommentStart , CommentEnd : TCodeXYPosition ) : boolean
        function FindCommentInFront ( StartPos : integer ; const CommentText : string ; SearchInParentNode , WithCommentBounds , CaseSensitive , IgnoreSpaces , CompareOnlyStart : boolean ; out CommentStart , CommentEnd : integer ) : boolean
        function GetPasDocComments ( const StartPos : TCodeXYPosition ; InvokeBuildTree : boolean ; out ListOfPCodeXYPosition : TFPList ) : boolean
        function GetPasDocComments ( Node : TCodeTreeNode ; out ListOfPCodeXYPosition : TFPList ) : boolean

        procedure CalcMemSize ( Stats : TCTMemStats ); override;

function dbgs ( Search : TCorrespondingProcSearch ) : string; overload;
function dbgs ( Group : TPascalMethodGroup ) : string; overload;
function dbgs ( const ProcHead : TPascalMethodHeader ) : string; overload;
function CompareMethodHeaders ( const Method1Name : string ; Method1Group : TPascalMethodGroup ; const Method1ResultType : string ; const Method2Name : string ; Method2Group : TPascalMethodGroup ; const Method2ResultType : string ) : Integer; overload;
function CompareMethodHeaders ( const Method1Head : TPascalMethodHeader ; const Method2Head : TPascalMethodHeader ) : Integer; overload;
function SameMethodHeaders ( const Method1Name : string ; Method1Group : TPascalMethodGroup ; const Method1ResultType : string ; const Method2Name : string ; Method2Group : TPascalMethodGroup ; const Method2ResultType : string ) : Boolean; overload;
function SameMethodHeaders ( const Method1Head : TPascalMethodHeader ; const Method2Head : TPascalMethodHeader ) : Boolean; overload;
function CompareCodeTreeNodeExtMethodHeaders ( NodeData1 , NodeData2 : pointer ) : integer

implementation

function dbgs ( Search : TCorrespondingProcSearch ) : string:
    str ( Search , Result )

function dbgs ( Group : TPascalMethodGroup ) : string:
    str ( Group , Result )

function dbgs ( const ProcHead : TPascalMethodHeader ) : string:
    Result := dbgs ( ProcHead . Group ) + ' ' + ProcHead . Name
    if ProcHead . ResultType <> '' then:
        Result := Result + ':' + ProcHead . ResultType

function CompareMethodHeaders ( const Method1Name : string ; Method1Group : TPascalMethodGroup ; const Method1ResultType : string ; const Method2Name : string ; Method2Group : TPascalMethodGroup ; const Method2ResultType : string ) : Integer:
    Result := ( Ord ( Method1Group ) - Ord ( Method2Group ) )
    if Result <> 0 then:
        exit
    Result := CompareTextIgnoringSpace ( Method1Name , Method2Name , false )
    if Result <> 0 then:
        exit
    if Method1Group = mgClassOperator then:
        Result := CompareTextIgnoringSpace ( Method1ResultType , Method2ResultType , false )

function CompareMethodHeaders ( const Method1Head : TPascalMethodHeader ; const Method2Head : TPascalMethodHeader ) : Integer:
    Result := CompareMethodHeaders ( Method1Head . Name , Method1Head . Group , Method1Head . ResultType , Method2Head . Name , Method2Head . Group , Method2Head . ResultType )

function SameMethodHeaders ( const Method1Name : string ; Method1Group : TPascalMethodGroup ; const Method1ResultType : string ; const Method2Name : string ; Method2Group : TPascalMethodGroup ; const Method2ResultType : string ) : Boolean:
    Result := CompareMethodHeaders ( Method1Name , Method1Group , Method1ResultType , Method2Name , Method2Group , Method2ResultType ) = 0

function SameMethodHeaders ( const Method1Head : TPascalMethodHeader ; const Method2Head : TPascalMethodHeader ) : Boolean:
    Result := CompareMethodHeaders ( Method1Head , Method2Head ) = 0

function CompareCodeTreeNodeExtMethodHeaders ( NodeData1 , NodeData2 : pointer ) : integer:
    var
        NodeExt1 : TCodeTreeNodeExtension absolute NodeData1
        NodeExt2 : TCodeTreeNodeExtension absolute NodeData2
    Result := CompareMethodHeaders ( NodeExt1 . Txt , TPascalMethodGroup ( NodeExt1 . Flags ) , NodeExt1 . ResultType , NodeExt2 . Txt , TPascalMethodGroup ( NodeExt2 . Flags ) , NodeExt2 . ResultType )

{ TPascalReaderTool }

procedure TPascalReaderTool . RaiseStrConstExpected ( id : int64 ):
    RaiseExceptionFmt ( id , ctsStrExpectedButAtomFound , [ ctsStringConstant , GetAtom ] )

function TPascalReaderTool . GetNodeMainPos ( Node : TCodeTreeNode ) : integer:
    // adjust result for nicer position
    if Node = nil then:
        exit ( 1 )
    Result := Node . StartPos
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( Node )
    {$ENDIF}
    case Node . Desc of:
        ctnProcedure:
            if ( Node . FirstChild <> nil ) and ( Node . FirstChild . Desc = ctnProcedureHead ) then:
                // Instead of jumping to the procedure keyword,
                // jump to the procedure name
                Node := Node . FirstChild
                Result := Node . StartPos
        ctnGenericType:
            if ( Node . FirstChild <> nil ) then:
                // Instead of jumping to the generic keyword,
                // jump to the name
                Node := Node . FirstChild
                Result := Node . StartPos
        ctnProperty:
            // jump to the name of the property
            if MoveCursorToPropName ( Node ) then:
                Result := CurPos . StartPos

function TPascalReaderTool . CleanPosIsInComment ( CleanPos , CleanCodePosInFront : integer ; out CommentStart , CommentEnd : integer ; OuterCommentBounds : boolean ) : boolean:
    var
        CommentLvl , CurCommentPos : integer
        CurEnd : Integer
        CurCommentInnerEnd : Integer
    Result := false
    CommentStart := 0
    CommentEnd := 0
    if CleanPos > SrcLen then:
        exit
    if CleanCodePosInFront > CleanPos then:
        RaiseException ( 20170421195949 , 'TPascalReaderTool.CleanPosIsInComment CleanCodePosInFront>CleanPos' )
    MoveCursorToCleanPos ( CleanCodePosInFront )
    repeat:
        ReadNextAtom
        if CurPos . StartPos > CleanPos then:
            //DebugLn(['TPascalReaderTool.CleanPosIsInComment ',GetAtom,' StartPos=',CurPos.StartPos,' CleanPos=',CleanPos]);
            // CleanPos between two atoms -> parse space between for comments
            if LastAtoms . HasPrior then:
                CommentStart := LastAtoms . GetPriorAtom . EndPos
            else:
                CommentStart := CleanCodePosInFront
            CurEnd := CurPos . StartPos
            if CurEnd > SrcLen then:
                CurEnd := SrcLen + 1
            while CommentStart < CurEnd do:
                if IsCommentStartChar [ Src [ CommentStart ] ] then:
                    CurCommentPos := CommentStart
                    CurCommentInnerEnd := CurEnd
                    case Src [ CommentStart ] of:
                        '{':
                            inc ( CurCommentPos )
                            if ( CurCommentPos <= SrcLen ) and ( Src [ CurCommentPos ] = #3 ) then:
                                // codetools-skip-comment
                                inc ( CurCommentPos )
                                if not OuterCommentBounds then:
                                    CommentStart := CurCommentPos
                                while ( CurCommentPos < CurEnd ) do:
                                    if ( Src [ CurCommentPos ] = #3 ) and ( CurCommentPos + 1 < CurEnd ) and ( Src [ CurCommentPos + 1 ] = '}' ) then:
                                        CurCommentInnerEnd := CurCommentPos
                                        inc ( CurCommentPos , 2 )
                                        break
                                    inc ( CurCommentPos )
                            else:
                                // pascal comment
                                if not OuterCommentBounds then:
                                    CommentStart := CurCommentPos
                                CommentLvl := 1
                                while ( CurCommentPos < CurEnd ) do:
                                    case Src [ CurCommentPos ] of:
                                        '{':
                                            if Scanner . NestedComments then:
                                                inc ( CommentLvl )
                                        '}':
                                            dec ( CommentLvl )
                                            if ( CommentLvl = 0 ) then:
                                                CurCommentInnerEnd := CurCommentPos
                                                inc ( CurCommentPos )
                                                break
                                    inc ( CurCommentPos )
                        '/':
                            // Delphi comment
                            if ( CurCommentPos < SrcLen ) and ( Src [ CurCommentPos + 1 ] = '/' ) then:
                                inc ( CurCommentPos , 2 )
                                if not OuterCommentBounds then:
                                    CommentStart := CurCommentPos
                                while ( CurCommentPos < CurEnd ) and ( not ( Src [ CurCommentPos ] in [ #10 , #13 ] ) ) do:
                                    inc ( CurCommentPos )
                                CurCommentInnerEnd := CurCommentPos
                                inc ( CurCommentPos )
                                if ( CurCommentPos < CurEnd ) and ( Src [ CurCommentPos ] in [ #10 , #13 ] ) and ( Src [ CurCommentPos - 1 ] <> Src [ CurCommentPos ] ) then:
                                    inc ( CurCommentPos )
                            else:
                                break
                        '(':
                            // Turbo pascal comment
                            if ( CurCommentPos < SrcLen ) and ( Src [ CurCommentPos + 1 ] = '*' ) then:
                                inc ( CurCommentPos , 2 )
                                if not OuterCommentBounds then:
                                    CommentStart := CurCommentPos
                                while ( CurCommentPos < CurEnd ) do:
                                    if ( Src [ CurCommentPos ] = '*' ) and ( CurCommentPos + 1 < CurEnd ) and ( Src [ CurCommentPos + 1 ] = ')' ) then:
                                        CurCommentInnerEnd := CurCommentPos
                                        inc ( CurCommentPos , 2 )
                                        break
                                    inc ( CurCommentPos )
                            else:
                                break
                    if ( CurCommentPos > CommentStart ) and ( CleanPos < CurCommentPos ) then:
                        // CleanPos in front of comment-end
                        if OuterCommentBounds then:
                            CommentEnd := CurCommentPos
                        else:
                            CommentEnd := CurCommentInnerEnd
                        exit ( CleanPos >= CommentStart )
                    // next
                    CommentStart := CurCommentPos
                else if IsSpaceChar [ Src [ CommentStart ] ] then:
                    repeat:
                        inc ( CommentStart )
                    until ( CommentStart >= CommentEnd ) or ( not ( IsSpaceChar [ Src [ CommentStart ] ] ) )
                else:
                    break
            // CleanPos not in a comment
            exit
        else if CurPos . EndPos > CleanPos then:
            // CleanPos not in a comment
            exit
        CleanCodePosInFront := CurPos . EndPos
    until CurPos . StartPos >= SrcLen

function TPascalReaderTool . ExtractPropType ( PropNode : TCodeTreeNode ; InUpperCase , EmptyIfIndexed : boolean ) : string:
    Result := ''
    if ( PropNode = nil ) or ( ( PropNode . Desc <> ctnProperty ) and ( PropNode . Desc <> ctnGlobalProperty ) ) then:
        exit
    MoveCursorToNodeStart ( PropNode )
    ReadNextAtom
    if ( PropNode . Desc = ctnProperty ) then:
        if UpAtomIs ( 'CLASS' ) then:
            ReadNextAtom
        if ( not UpAtomIs ( 'PROPERTY' ) ) then:
            exit
        ReadNextAtom
    AtomIsIdentifierE
    ReadNextAtom
    if CurPos . Flag = cafEdgedBracketOpen then:
        if EmptyIfIndexed then:
            exit
        ReadTilBracketClose ( true )
        ReadNextAtom
    if CurPos . Flag in [ cafSemicolon , cafEND ] then:
        exit
    if not ( CurPos . Flag = cafColon ) then:
        RaiseExceptionFmt ( 20170421195952 , ctsStrExpectedButAtomFound , [ ':' , GetAtom ] )
    ReadNextAtom
    AtomIsIdentifierE
    if InUpperCase then:
        Result := GetUpAtom
    else:
        Result := GetAtom

function TPascalReaderTool . ExtractProcName ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    var
        ProcHeadNode : TCodeTreeNode
        Part : String
        HasClassName , WithGenericParams , IsConst : Boolean
        Lvl , l , EndPos : Integer
    Result := ''
    if [ phpWithoutClassName , phpWithoutName ] * Attr = [ phpWithoutClassName , phpWithoutName ] then:
        exit
    while ( ProcNode <> nil ) and ( ProcNode . Desc <> ctnProcedure ) do:
        ProcNode := ProcNode . Parent
    if ProcNode = nil then:
        exit
    ProcHeadNode := ProcNode . FirstChild
    if ( ProcHeadNode = nil ) or ( ProcHeadNode . StartPos < 1 ) then:
        exit
    MoveCursorToNodeStart ( ProcHeadNode )
    EndPos := ProcHeadNode . EndPos
    if EndPos < 1 then:
        EndPos := SrcLen + 1
    HasClassName := false
    repeat:
        ReadNextAtom
        if not AtomIsIdentifier then:
            break
        if phpInUpperCase in Attr then:
            Part := GetUpAtom
        else:
            Part := GetAtom
        ReadNextAtom
        if AtomIsChar ( '<' ) then:
            // generic params
            //   if phpWithoutGenericParams then skip
            //   else
            //     add <> and semicolon, e.g. <> <;> <;;>
            //     and add const constraints, e.g. <const a: byte>
            WithGenericParams := not ( phpWithoutGenericParams in Attr )
            if WithGenericParams then:
                Part := Part + '<'
            Lvl := 1
            IsConst := false
            repeat:
                ReadNextAtom
                l := CurPos . EndPos - CurPos . StartPos
                if ( l = 2 ) and AtomIs ( '>=' ) then:
                    CurPos . EndPos := CurPos . StartPos + 1
                if l = 1 then:
                    case Src [ CurPos . StartPos ] of:
                        '<':
                            if IsConst then:
                                Part := Part + '<'
                            inc ( Lvl )
                        '>':
                            if Lvl = 1 then:
                                if WithGenericParams then:
                                    Part := Part + '>'
                                ReadNextAtom
                                break
                            else if IsConst then:
                                Part := Part + '>'
                            dec ( Lvl )
                        ';':
                            if Lvl = 1 then:
                                IsConst := false
                                if WithGenericParams then:
                                    Part := Part + ';'
                            else if IsConst then:
                                Part := Part + ';'
                        else:
                            if IsConst then:
                                if IsIdentChar [ Part [ length ( Part ) ] ] and ( IsIdentChar [ Src [ CurPos . StartPos ] ] ) then:
                                    Part := Part + ' '
                                Part := Part + GetAtom
                else if ( Lvl = 1 ) and ( not IsConst ) and UpAtomIs ( 'CONST' ) then:
                    if WithGenericParams then:
                        Part := Part + GetAtom
                    ReadNextAtom
                    if AtomIsIdentifier then:
                        if WithGenericParams then:
                            Part := Part + GetAtom
                        ReadNextAtom
                        if CurPos . Flag = cafColon then:
                            if WithGenericParams then:
                                Part := Part + ':'
                            ReadNextAtom
                            IsConst := WithGenericParams
            until CurPos . EndPos >= EndPos
        if ( CurPos . Flag <> cafPoint ) then:
            // end of method identifier is the proc name
            if phpWithoutName in Attr then:
                break
            if Result <> '' then:
                Result := Result + '.'
            Result := Result + Part
            break
        if not ( phpWithoutClassName in Attr ) then:
            // in front of . is class name
            if Result <> '' then:
                Result := Result + '.'
            Result := Result + Part
            HasClassName := true
    until false
    if ( not HasClassName ) and ( [ phpWithoutClassName , phpAddClassName ] * Attr = [ phpAddClassName ] ) then:
        Part := ExtractClassName ( ProcNode , false , true )
        if Part <> '' then:
            Result := Part + '.' + Result

function TPascalReaderTool . ExtractProcHead ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    var
        TheClassName , s : string
        IsClassName , IsProcType , IsProcedure , IsFunction , IsOperator , IsGeneric , CanGeneric , aWithName , aWithGeneric : Boolean
        EndPos : Integer
        ParentNode : TCodeTreeNode
        OldPos : TAtomPosition
    const
        {%H-}
        SemiColon : char = ';'

    procedure PrependName ( const Prepend : string ; var aPath : string ):
        if Prepend = '' then:
            exit
        if aPath <> '' then:
            aPath := Prepend + '.' + aPath
        else:
            aPath := Prepend

    Result := ''
    ExtractProcHeadPos := phepNone
    if ( ProcNode = nil ) or ( ProcNode . StartPos < 1 ) then:
        exit
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
        if ProcNode = nil then:
            exit
    if ProcNode . Desc = ctnReferenceTo then:
        ProcNode := ProcNode . FirstChild
        if ProcNode = nil then:
            exit
    if ProcNode . Desc = ctnProcedure then:
        IsProcType := false
    else if ProcNode . Desc = ctnProcedureType then:
        IsProcType := true
    else:
        exit

    TheClassName := ''

    if ( phpAddParentProcs in Attr ) and ( ProcNode . Parent . Desc = ctnProcedure ) then:
        // local proc
        ParentNode := ProcNode . Parent
        while ParentNode . Desc = ctnProcedure do:
            PrependName ( ExtractProcName ( ParentNode , Attr * [ phpInUpperCase ] ) , TheClassName )
            ParentNode := ParentNode . Parent

    // build full class name
    if ( [ phpAddClassname , phpWithoutClassName ] * Attr = [ phpAddClassName ] ) then:
        PrependName ( ExtractClassName ( ProcNode , phpInUpperCase in Attr , true , Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) , TheClassName )

    // parse the clean source
    InitExtraction
    MoveCursorToNodeStart ( ProcNode )
    // parse procedure head = start + name (including genericparams) + parameterlist + result type ;
    ExtractNextAtom ( false , Attr )
    // read procedure start keyword
    if ( Scanner . CompilerMode in [ cmOBJFPC ] ) and UpAtomIs ( 'GENERIC' ) then:
        ExtractNextAtom ( ( phpWithStart in Attr ) and not ( phpWithoutGenericKeyword in Attr ) , Attr )
        IsGeneric := true
    else:
        IsGeneric := false
    CanGeneric := IsGeneric or ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] )
    if ( UpAtomIs ( 'CLASS' ) or UpAtomIs ( 'STATIC' ) ) then:
        ExtractNextAtom ( ( phpWithStart in Attr ) and not ( phpWithoutClassKeyword in Attr ) , Attr )
    IsProcedure := UpAtomIs ( 'PROCEDURE' )
    IsFunction := ( not IsProcedure ) and UpAtomIs ( 'FUNCTION' )
    IsOperator := ( not IsProcedure ) and ( not IsFunction ) and UpAtomIs ( 'OPERATOR' )
    if IsProcedure or IsFunction or IsOperator or ( UpAtomIs ( 'CONSTRUCTOR' ) ) or ( UpAtomIs ( 'DESTRUCTOR' ) ) then:
        ExtractNextAtom ( phpWithStart in Attr , Attr )
    else:
        exit
    ExtractProcHeadPos := phepStart
    if not IsProcType then:
        // read name
        if ( ( not IsOperator ) or ( not WordIsCustomOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) ) ) and ( not AtomIsIdentifier ) then:
            exit

        if TheClassName <> '' then:
            s := TheClassName + '.'
            if phpInUpperCase in Attr then:
                s := UpperCaseStr ( s )
            if ExtractStreamEndIsIdentChar then:
                s := ' ' + s
            ExtractMemStream . Write ( s [ 1 ] , length ( s ) )

        if [ phpWithoutClassName , phpWithoutName ] * Attr = [ ] then:
            // read classname and name
            repeat:
                ExtractNextAtom ( true , Attr )
                if CanGeneric and AtomIsChar ( '<' ) then:
                    if not ExtractNextSpecializeParams ( not ( phpWithoutGenericParams in Attr ) , Attr ) then:
                        exit
                    ExtractNextAtom ( not ( phpWithoutGenericParams in Attr ) , Attr )
                if CurPos . Flag <> cafPoint then:
                    break
                ExtractNextAtom ( true , Attr )
                if ( ( not IsOperator ) or ( not WordIsCustomOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) ) ) and ( not AtomIsIdentifier ) then:
                    exit
            until false
        else:
            // read only part of name
            repeat:
                OldPos := CurPos
                ReadNextAtom
                if CanGeneric and AtomIsChar ( '<' ) then:
                    if not ExtractNextSpecializeParams ( false , [ ] ) then:
                        exit
                    ExtractNextAtom ( false , [ ] )
                IsClassName := ( CurPos . Flag = cafPoint )
                MoveCursorToAtomPos ( OldPos )
                if IsClassName then:
                    // read class name
                    aWithName := not ( phpWithoutClassName in Attr )
                    ExtractNextAtom ( aWithName , Attr )
                    if CanGeneric and AtomIsChar ( '<' ) then:
                        aWithGeneric := aWithName and not ( phpWithoutGenericParams in Attr )
                        if not ExtractNextSpecializeParams ( aWithGeneric , Attr ) then:
                            exit
                        ExtractNextAtom ( aWithGeneric , Attr )
                    // read '.'
                    ExtractNextAtom ( aWithName , Attr )
                    if ( ( not IsOperator ) or ( not WordIsCustomOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) ) ) and ( not AtomIsIdentifier ) then:
                        exit
                else:
                    // read name
                    aWithName := not ( phpWithoutName in Attr )
                    ExtractNextAtom ( not ( phpWithoutName in Attr ) , Attr )
                    if CanGeneric and AtomIsChar ( '<' ) then:
                        aWithGeneric := aWithName and not ( phpWithoutGenericParams in Attr )
                        if not ExtractNextSpecializeParams ( aWithGeneric , Attr ) then:
                            exit
                        ExtractNextAtom ( aWithGeneric , Attr )
                    break
            until false
        ExtractProcHeadPos := phepName
    // read parameter list
    if ( CurPos . Flag = cafRoundBracketOpen ) then:
        ReadParamList ( false , true , Attr )
    ExtractProcHeadPos := phepParamList
    if IsOperator and ( CurPos . Flag = cafWord ) then:
        // read operator result name
        ExtractNextAtom ( [ phpWithParameterNames , phpWithResultType ] * Attr = [ phpWithParameterNames , phpWithResultType ] , Attr )
    // read result type
    if ( CurPos . Flag = cafColon ) then:
        ExtractNextTypeRef ( phpWithResultType in Attr , Attr )
        ExtractProcHeadPos := phepResultType
    // read 'of object'
    if UpAtomIs ( 'OF' ) then:
        if IsProcType then:
            ExtractNextAtom ( phpWithOfObject in Attr , Attr )
            if not UpAtomIs ( 'OBJECT' ) then:
                exit
            ExtractNextAtom ( phpWithOfObject in Attr , Attr )
    // read semicolon
    if CurPos . Flag = cafSemicolon then:
        ExtractNextAtom ( not ( phpWithoutSemicolon in Attr ) , Attr )
    // read specifiers
    if [ phpWithCallingSpecs , phpWithProcModifiers , phpWithAssembler ] * Attr <> [ ] then:
        if ProcNode . FirstChild <> nil then:
            EndPos := ProcNode . FirstChild . EndPos
        else:
            EndPos := SrcLen + 1
        while ( CurPos . StartPos < EndPos ) do:
            if CurPos . Flag = cafWord then:
                if IsKeyWordCallingConvention . DoIdentifier ( @ Src [ CurPos . StartPos ] ) or ( ( phpWithAssembler in Attr ) and UpAtomIs ( 'ASSEMBLER' ) ) then:
                    ExtractNextAtom ( true , Attr )
                    if not ( phpWithProcModifiers in Attr ) then:
                        ExtractMemStream . Write ( SemiColon , 1 )
                    continue
            else if ( CurPos . Flag = cafEdgedBracketOpen ) then:
                ReadTilBracketClose ( false )
            ExtractNextAtom ( phpWithProcModifiers in Attr , Attr )

    // copy memorystream to Result string
    Result := GetExtraction ( phpInUpperCase in Attr )

    // add semicolon
    if ( [ phpWithoutSemicolon , phpDoNotAddSemicolon ] * Attr = [ ] ) and ( Result <> '' ) and ( Result [ length ( Result ) ] <> ';' ) then:
        Result := Result + ';'

function TPascalReaderTool . ExtractProcHeadWithGroup ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : TPascalMethodHeader:
    Result . Name := ExtractProcHead ( ProcNode , Attr )
    Result . Group := ExtractProcedureGroup ( ProcNode )
    if Result . Group = mgClassOperator then:
        Result . ResultType := ExtractFuncResultType ( ProcNode , Attr )

function TPascalReaderTool . ExtractProcedureHeader ( CursorPos : TCodeXYPosition ; Attributes : TProcHeadAttributes ; out ProcHead : string ) : boolean:
    var
        CleanCursorPos : integer
        ANode : TCodeTreeNode
    Result := false
    ProcHead := ''
    BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos , btCursorPosOutAllowed ] )
    ANode := FindDeepestNodeAtPos ( CleanCursorPos , True )
    while ( ANode <> nil ) and ( ANode . Desc <> ctnProcedure ) do:
        ANode := ANode . Parent
    if ANode = nil then:
        exit
    ProcHead := ExtractProcHead ( ANode , Attributes )
    Result := true

function TPascalReaderTool . ExtractClassName ( Node : TCodeTreeNode ; InUpperCase : boolean ; WithParents : boolean ; WithGenericParams : boolean ) : string:
    var
        ParamsNode : TCodeTreeNode
        ParamNode : TCodeTreeNode
        Params : String
    Result := ''
    while Node <> nil do:
        case Node . Desc of:
            ctnTypeDefinition:
                if Result <> '' then:
                    Result := '.' + Result
                Result := GetIdentifier ( @ Src [ Node . StartPos ] ) + Result
                if not WithParents then:
                    break
            ctnGenericType:
                if Result <> '' then:
                    Result := '.' + Result
                // extract generic type param names
                if WithGenericParams then:
                    ParamsNode := Node . FirstChild . NextBrother
                    Params := ''
                    while ParamsNode <> nil do:
                        if ParamsNode . Desc = ctnGenericParams then:
                            ParamNode := ParamsNode . FirstChild
                            while ParamNode <> nil do:
                                if ParamNode . Desc = ctnGenericParameter then:
                                    if Params <> '' then:
                                        Params := Params + ','
                                    Params := Params + GetIdentifier ( @ Src [ ParamNode . StartPos ] )
                                ParamNode := ParamNode . NextBrother
                            Result := '<' + Params + '>' + Result
                        ParamsNode := ParamsNode . NextBrother
                Result := GetIdentifier ( @ Src [ Node . FirstChild . StartPos ] ) + Result
                if not WithParents then:
                    break
            ctnParameterList:
                break
        Node := Node . Parent

    if InUpperCase then:
        Result := UpperCaseStr ( Result )

function TPascalReaderTool . ExtractClassPath ( Node : TCodeTreeNode ) : string:
    var
        InArray : Boolean
    Result := ''
    InArray := false
    while Node <> nil do:
        case Node . Desc of:
            ctnTypeDefinition , ctnGenericType:
                if Result <> '' then:
                    Result := '.' + Result
                if Node . Desc = ctnTypeDefinition then:
                    Result := GetIdentifier ( @ Src [ Node . StartPos ] ) + Result
                else if Node . FirstChild <> nil then:
                    if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) and ( Node . Desc = ctnGenericType ) then:
                        Result := Result + ExtractNode ( Node . FirstChild . NextBrother , [ ] )
                    Result := GetIdentifier ( @ Src [ Node . FirstChild . StartPos ] ) + Result
            ctnParameterList:
                break
            ctnRangedArrayType , ctnOpenArrayType:
                InArray := True
                Result := '[]' + Result
            ctnVarDefinition:
                if InArray then:
                    Result := GetIdentifier ( @ Src [ Node . StartPos ] ) + Result
                    InArray := False
        Node := Node . Parent

function TPascalReaderTool . ExtractClassInheritance ( ClassNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    Result := ''
    if ( ClassNode = nil ) or ( not ( ClassNode . Desc in AllClasses ) ) then:
        exit
    MoveCursorToNodeStart ( ClassNode )
    ReadNextAtom
    // class
    if UpAtomIs ( 'PACKED' ) then:
        ReadNextAtom
    if not ( UpAtomIs ( 'CLASS' ) or UpAtomIs ( 'OBJECT' ) or UpAtomIs ( 'OBJCLASS' ) or ( UpAtomIs ( 'INTERFACE' ) ) ) then:
        exit
    ReadNextAtom
    // '('
    if CurPos . Flag <> cafRoundBracketOpen then:
        exit
    ReadNextAtom
    if not AtomIsIdentifier then:
        exit
    MoveCursorToCleanPos ( CurPos . StartPos )
    ExtractProcHeadPos := phepNone
    InitExtraction
    while ( CurPos . StartPos <= SrcLen ) do:
        ExtractNextAtom ( true , Attr )
        // read ancestor/interface
        if not AtomIsIdentifier then:
            break
        ExtractNextAtom ( true , Attr )
        // read ','
        if not AtomIsChar ( ',' ) then:
            break
    // copy memorystream to Result string
    Result := GetExtraction ( phpInUpperCase in Attr )

function TPascalReaderTool . ExtractClassNameOfProcNode ( ProcNode : TCodeTreeNode ; AddParentClasses : boolean ; KeepGeneric : boolean ) : string:
    var
        Part : String
    Result := ''
    if ( ProcNode <> nil ) and ( ProcNode . Desc = ctnProcedure ) then:
        ProcNode := ProcNode . FirstChild
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedureHead ) then:
        exit
    MoveCursorToNodeStart ( ProcNode )
    repeat:
        ReadNextAtom
        if not AtomIsIdentifier then:
            break
        Part := GetAtom
        ReadNextAtom
        if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) and AtomIsChar ( '<' ) then:
            { delphi generics }
            if KeepGeneric then:
                Part := Part + GetAtom
            repeat:
                ReadNextAtom
                if KeepGeneric then:
                    Part := Part + GetAtom
            until ( CurPos . StartPos > SrcLen ) or AtomIsChar ( '>' )
            ReadNextAtom
        if ( CurPos . Flag <> cafPoint ) then:
            break
        if Result <> '' then:
            Result := Result + '.'
        Result := Result + Part
    until false
    if not AddParentClasses then:
        exit
    Part := ExtractClassName ( ProcNode , false , true )
    if Part = '' then:
        exit
    Result := Part + '.' + Result

function TPascalReaderTool . FindProcNode ( StartNode : TCodeTreeNode ; const AProcHead : TPascalMethodHeader ; Attr : TProcHeadAttributes ; Visibility : TClassSectionVisibility ) : TCodeTreeNode:
    // search in all next brothers for a Procedure Node with the Name ProcName
    // if there are no further brothers and the parent is a section node
    // ( e.g. 'interface', 'implementation', ...) or a class visibility node
    // (e.g. 'public', 'private', ...) then the search will continue in the next
    // section
    var
        InClass : Boolean
        CurProcHead : TPascalMethodHeader
    Result := StartNode
    InClass := FindClassOrInterfaceNode ( StartNode ) <> nil
    while ( Result <> nil ) do:
        if Result . Desc = ctnProcedure then:
            if ( not ( ( phpIgnoreForwards in Attr ) and ( ( Result . SubDesc and ctnsForwardDeclaration ) > 0 ) ) ) and ( not ( ( phpIgnoreProcsWithBody in Attr ) and ( FindProcBody ( Result ) <> nil ) ) ) and ( not InClass or IdentNodeIsInVisibleClassSection ( Result , Visibility ) ) then:
                CurProcHead := ExtractProcHeadWithGroup ( Result , Attr )
                //DebugLn(['TPascalReaderTool.FindProcNode B Cur="',dbgs(CurProcHead),'" =? "',dbgs(AProcHead),'" Result=',SameMethodHeaders(AProcHead, CurProcHead)]);
                if ( CurProcHead . Name <> '' ) and SameMethodHeaders ( AProcHead , CurProcHead ) then:
                    exit
        // next node
        if InClass then:
            Result := FindNextIdentNodeInClass ( Result )
        else:
            Result := FindNextNodeOnSameLvl ( Result )

function TPascalReaderTool . FindProcNode ( StartNode : TCodeTreeNode ; const AProcHead : string ; AProcSpecType : TPascalMethodGroup ; Attr : TProcHeadAttributes ; Visibility : TClassSectionVisibility ) : TCodeTreeNode:
    var
        ProcHead : TPascalMethodHeader
    ProcHead . Name := AProcHead
    ProcHead . Group := AProcSpecType
    Result := FindProcNode ( StartNode , ProcHead , Attr , Visibility )

function TPascalReaderTool . FindCorrespondingProcNode ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ; Search : TCorrespondingProcSearch ) : TCodeTreeNode:
    var
        ClassNode : TCodeTreeNode
        StartNode : TCodeTreeNode
        ProcHead : TPascalMethodHeader
    Result := nil
    // get ctnProcedure
    //debugln('TPascalReaderTool.FindCorrespondingProcNode Start ',dbgs(Search));
    if ( ProcNode = nil ) then:
        exit
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
        if ( ProcNode = nil ) then:
            exit
    if ProcNode . Desc <> ctnProcedure then:
        exit

    // check proc kind
    //debugln('TPascalReaderTool.FindCorrespondingProcNode Check kind');
    ClassNode := nil
    if not NodeIsNestedProc ( ProcNode ) then:
        ClassNode := FindClassOrInterfaceNode ( ProcNode )
    if ClassNode <> nil then:
        //debugln('TPascalReaderTool.FindCorrespondingProcNode Class');
        // in a class definition -> search method body
        if Search = cpsUp then:
            exit
        StartNode := ClassNode . GetTopMostNodeOfType ( ctnTypeSection )
        Attr := Attr - [ phpWithoutClassName ] + [ phpWithoutClassKeyword , phpWithoutGenericKeyword , phpAddClassName ]
    else if NodeIsMethodBody ( ProcNode ) then:
        //debugln('TPascalReaderTool.FindCorrespondingProcNode Method ',ExtractClassNameOfProcNode(ProcNode));
        // in a method body -> search in class
        if Search = cpsDown then:
            exit
        StartNode := FindClassNodeInUnit ( ExtractClassNameOfProcNode ( ProcNode , true ) , true , false , false , true )
        if StartNode = nil then:
            exit
        if ( StartNode <> nil ) and ( StartNode . Desc in AllClasses ) then:
            StartNode := StartNode . FirstChild
            while ( StartNode <> nil ) do:
                if ( StartNode . Desc in AllClassBaseSections ) and ( StartNode . FirstChild <> nil ) then:
                    StartNode := StartNode . FirstChild
                    break
                StartNode := StartNode . NextBrother
        Attr := Attr - [ phpAddClassName ] + [ phpWithoutClassKeyword , phpWithoutGenericKeyword , phpWithoutClassName ]
    else:
        //DebugLn('TPascalReaderTool.FindCorrespondingProcNode Normal');
        // else: search on same lvl
        if Search = cpsDown then:
            StartNode := FindNextNodeOnSameLvl ( ProcNode )
        else:
            StartNode := FindFirstNodeOnSameLvl ( ProcNode )
    if StartNode = nil then:
        exit

    ProcHead := ExtractProcHeadWithGroup ( ProcNode , Attr )
    //debugln('TPascalReaderTool.FindCorrespondingProcNode StartNode=',StartNode.DescAsString,' ProcHead=',dbgs(ProcHead),' ',dbgs(Attr),' ',StartNode.DescAsString);
    Result := FindProcNode ( StartNode , ProcHead , Attr )
    //if Result<>nil then debugln(['TPascalReaderTool.FindCorrespondingProcNode First Result=',CleanPosToStr(Result.StartPos),' ',Result.DescAsString,' ',dbgstr(copy(Src,Result.StartPos,50))]);
    if Result = ProcNode then:
        // found itself -> search further
        if Search = cpsUp then:
            exit
        StartNode := FindNextNodeOnSameLvl ( Result )
        //if StartNode<>nil then debugln(['TPascalReaderTool.FindCorrespondingProcNode StartNode=',CleanPosToStr(StartNode.StartPos),' ',dbgstr(copy(Src,StartNode.StartPos,50))]);
        Result := FindProcNode ( StartNode , ProcHead , Attr )
    if ( Search = cpsUp ) and ( Result <> nil ) and ( Result . StartPos > ProcNode . StartPos ) then:
        Result := nil
    //if Result<>nil then debugln(['TPascalReaderTool.FindCorrespondingProcNode End Result=',CleanPosToStr(Result.StartPos),' ',dbgstr(copy(Src,Result.StartPos,50))]);

function TPascalReaderTool . FindCorrespondingProcParamNode ( ProcParamNode : TCodeTreeNode ; Attr : TProcHeadAttributes ; Search : TCorrespondingProcSearch ) : TCodeTreeNode:
    var
        ProcNode : TCodeTreeNode
    Result := nil
    if ProcParamNode = nil then:
        exit
    if ( ProcParamNode . Desc = ctnVarDefinition ) and ( ProcParamNode . Parent . Desc = ctnParameterList ) and ( ProcParamNode . Parent . Parent . Desc = ctnProcedureHead ) then:
        // this is a parameter name
        ProcNode := ProcParamNode . GetNodeOfType ( ctnProcedure )
        if ProcNode = nil then:
            exit
        // search alias for parameter
        ProcNode := FindCorrespondingProcNode ( ProcNode , Attr , Search )
        if ProcNode = nil then:
            exit
        Result := ProcNode
        while ( Result <> nil ) do:
            //debugln(['TPascalReaderTool.FindCorrespondingProcParamNode ',dbgstr(copy(Src,Result.StartPos,20))]);
            if Result . Desc in [ ctnProcedure , ctnProcedureHead , ctnParameterList ] then:
                Result := Result . FirstChild
            else:
                if Result . StartPos < 1 then:
                    break
                if CompareIdentifiers ( @ Src [ ProcParamNode . StartPos ] , @ Src [ Result . StartPos ] ) = 0 then:
                    exit
                Result := Result . NextBrother
        Result := nil

function TPascalReaderTool . FindDefinitionNameNode ( DefinitionNode : TCodeTreeNode ) : TCodeTreeNode:
    if DefinitionNode . Desc = ctnGenericType then:
        if DefinitionNode . FirstChild <> nil then:
            Result := DefinitionNode . FirstChild
        else:
            Result := nil
    else:
        Result := DefinitionNode

function TPascalReaderTool . FindProcBody ( ProcNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := ProcNode
    if Result = nil then:
        exit
    if Result . Desc <> ctnProcedure then:
        exit
    Result := Result . LastChild
    while Result <> nil do:
        if Result . Desc in [ ctnBeginBlock , ctnAsmBlock ] then:
            exit
        Result := Result . PriorBrother

function TPascalReaderTool . FindMostOuterProcNode ( ProcNode : TCodeTreeNode ) : TCodeTreeNode:
    var
        LastGood : TCodeTreeNode
    Result := nil

    if ProcNode = nil then:
        exit
    else if ProcNode . Desc <> ctnProcedure then:
        // begin block is a valid start also
        ProcNode := ProcNode . Parent

    LastGood := nil
    while ProcNode <> nil do:
        if ProcNode . Desc = ctnProcedure then:
            LastGood := ProcNode
        else:
            break
        ProcNode := ProcNode . Parent
    Result := LastGood

function TPascalReaderTool . ProcBodyIsEmpty ( ProcNode : TCodeTreeNode ) : boolean:
    var
        BodyNode : TCodeTreeNode
        LastPos : LongInt
    Result := false
    BodyNode := FindProcBody ( ProcNode )
    if ( BodyNode = nil ) then:
        exit
    // check if there are nodes in front (e.g. local variables)
    if ( BodyNode . PriorBrother <> nil ) and ( BodyNode . PriorBrother . Desc <> ctnProcedureHead ) then:
        exit
    // check if there are child nodes
    if BodyNode . FirstChild <> nil then:
        exit
    // check if bodynode is only 'asm end' or 'begin end'
    // not even a comment should be there, only spaces are allowed
    if ProcNode . FirstChild . Desc <> ctnProcedureHead then:
        exit
    MoveCursorToCleanPos ( ProcNode . FirstChild . EndPos )
    LastPos := CurPos . EndPos
    ReadNextAtom
    if FindNextNonSpace ( Src , LastPos ) <> CurPos . StartPos then:
        exit
    if CurPos . Flag = cafSemicolon then:
        // semicolon is allowed
        LastPos := CurPos . EndPos
        ReadNextAtom
        if FindNextNonSpace ( Src , LastPos ) <> CurPos . StartPos then:
            exit
    if not ( UpAtomIs ( 'ASM' ) or UpAtomIs ( 'BEGIN' ) ) then:
        exit
    LastPos := CurPos . EndPos
    ReadNextAtom
    if FindNextNonSpace ( Src , LastPos ) <> CurPos . StartPos then:
        exit
    // inherited is allowed
    if UpAtomIs ( 'INHERITED' ) then:
        ReadNextAtom
        if CurPos . Flag = cafSemicolon then:
            // semicolon is allowed
            LastPos := CurPos . EndPos
            ReadNextAtom
            if FindNextNonSpace ( Src , LastPos ) <> CurPos . StartPos then:
                exit
    if not UpAtomIs ( 'END' ) then:
        exit
    Result := true

procedure TPascalReaderTool . MoveCursorToFirstProcSpecifier ( ProcNode : TCodeTreeNode ):
    // After the call,
    // CurPos will stand on the first proc specifier or on a semicolon
    // this can be 'of object'
    //DebugLn(['TPascalReaderTool.MoveCursorToFirstProcSpecifier ',ProcNode.DescAsString,' ',ProcNode.StartPos]);
    if ( ProcNode <> nil ) and ( ProcNode . Desc in [ ctnProcedureType , ctnProcedure ] ) then:
        ProcNode := ProcNode . FirstChild
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedureHead ) then:
        RaiseException ( 20170421195956 , 'Internal Error in' + ' TPascalParserTool.MoveCursorFirstProcSpecifier: ' + ' (ProcNode=nil) or (ProcNode.Desc<>ctnProcedure)' )
    //DebugLn(['TPascalReaderTool.MoveCursorToFirstProcSpecifier ',ProcNode.DescAsString,' StartPos=',CleanPosToStr(ProcNode.StartPos)]);
    if ( ProcNode . LastChild <> nil ) and ( ( ProcNode . LastChild . Desc = ctnIdentifier ) or ( ProcNode . LastChild . Desc = ctnSpecialize ) ) then:
        // jump behind function result type
        MoveCursorToCleanPos ( ProcNode . LastChild . EndPos )
        ReadNextAtom
    else if GetProcParamList ( ProcNode ) <> nil then:
        // jump behind parameter list
        MoveCursorToCleanPos ( GetProcParamList ( ProcNode ) . EndPos )
        ReadNextAtom
    else if ( ProcNode . LastChild <> nil ) and ( ProcNode . LastChild . Desc = ctnGenericParams ) then:
        // there was no parameter list, so gen params are the end
        MoveCursorToCleanPos ( ProcNode . LastChild . EndPos )
        ReadNextAtom
    else:
        MoveCursorToNodeStart ( ProcNode )
        ReadNextAtom
        if AtomIsCustomOperator ( true , false , false ) then:
            // read name
            ReadNextAtom
            while ( CurPos . Flag = cafPoint ) do:
                ReadNextAtom
                if CurPos . Flag in [ cafPoint , cafRoundBracketOpen , cafEdgedBracketOpen , cafColon , cafEnd , cafSemicolon ] then:
                    break
                ReadNextAtom
        if ( CurPos . Flag = cafRoundBracketOpen ) then:
            // read paramlist
            ReadTilBracketClose ( false )
            ReadNextAtom
    if ( CurPos . Flag = cafColon ) then:
        // read function result type
        ReadNextAtom
        SkipTypeReference ( false )
    // CurPos now stands on the first proc specifier or on a semicolon or on the syntax error

function TPascalReaderTool . MoveCursorToProcSpecifier ( ProcNode : TCodeTreeNode ; ProcSpec : TProcedureSpecifier ) : boolean:
    if ProcNode . FirstChild = nil then:
        exit ( false )
    MoveCursorToFirstProcSpecifier ( ProcNode )
    while ( CurPos . StartPos < ProcNode . FirstChild . EndPos ) do:
        if CurPos . Flag = cafSemicolon then:
            ReadNextAtom
        else:
            if UpAtomIs ( ProcedureSpecifierNames [ ProcSpec ] ) then:
                Result := true
                exit
            if ( CurPos . Flag = cafEdgedBracketOpen ) then:
                ReadTilBracketClose ( false )
                ReadNextAtom
            else if UpAtomIs ( 'MESSAGE' ) then:
                ReadNextAtom
                ReadConstant ( true , false , [ ] )
            else if UpAtomIs ( 'EXTERNAL' ) then:
                ReadNextAtom
                if CurPos . Flag <> cafSemicolon then:
                    if not UpAtomIs ( 'NAME' ) then:
                        ReadConstant ( true , false , [ ] )
                    if UpAtomIs ( 'NAME' ) or UpAtomIs ( 'INDEX' ) then:
                        ReadNextAtom
                        ReadConstant ( true , false , [ ] )
            else:
                ReadNextAtom
    Result := false

procedure TPascalReaderTool . MoveCursorToProcName ( ProcNode : TCodeTreeNode ; SkipClassName : boolean ):
    if ( ProcNode . Desc = ctnProcedure ) and ( ProcNode . FirstChild <> nil ) and ( ProcNode . FirstChild . Desc = ctnProcedureHead ) then:
        ProcNode := ProcNode . FirstChild
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    if ( ProcNode . Desc = ctnProcedure ) then:
        if UpAtomIs ( 'CLASS' ) then:
            ReadNextAtom
        ReadNextAtom
        // skip proc keyword
    if not SkipClassName then:
        exit
    repeat:
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            UndoReadNextAtom
            break
        ReadNextAtom
    until not AtomIsIdentifier

procedure TPascalReaderTool . MoveCursorBehindProcName ( ProcNode : TCodeTreeNode ):
    if ( ProcNode . FirstChild <> nil ) and ( ProcNode . FirstChild . Desc = ctnProcedureHead ) then:
        ProcNode := ProcNode . FirstChild
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    if AtomIsIdentifier then:
        ReadNextAtom
        while CurPos . Flag = cafPoint do:
            ReadNextAtom
            if not AtomIsIdentifier then:
                exit
            ReadNextAtom
    else if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen , cafColon ] then:
    else:
        // operator
        ReadNextAtom

function TPascalReaderTool . PositionInProcName ( ProcNode : TCodeTreeNode ; SkipClassName : boolean ; CleanPos : integer ) : boolean:
    if ( ProcNode . Desc = ctnProcedure ) and ( ProcNode . FirstChild <> nil ) and ( ProcNode . FirstChild . Desc = ctnProcedureHead ) then:
        ProcNode := ProcNode . FirstChild
    if ( CleanPos < ProcNode . StartPos ) or ( CleanPos > ProcNode . EndPos ) then:
        exit ( false )
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    if ( ProcNode . Desc = ctnProcedure ) then:
        if UpAtomIs ( 'CLASS' ) then:
            ReadNextAtom
        ReadNextAtom
        // skip proc keyword
    if CleanPos < CurPos . StartPos then:
        exit ( false )
    while CurPos . Flag = cafWord do:
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            UndoReadNextAtom
            break
        ReadNextAtom
    // CurPos is now on the proc name
    if CleanPos > CurPos . EndPos then:
        exit ( false )
    if SkipClassName and ( CleanPos < CurPos . StartPos ) then:
        exit ( false )
    Result := true

function TPascalReaderTool . PositionInFuncResultName ( ProcNode : TCodeTreeNode ; CleanPos : integer ) : boolean:
    // true if position between ) and :
    var
        Node : TCodeTreeNode
    Result := false
    if ProcNode = nil then:
        exit
    if ProcNode . Desc = ctnProcedure then:
        ProcNode := ProcNode . FirstChild
        if ProcNode = nil then:
            exit
    if ( ProcNode . Desc in [ ctnIdentifier , ctnVarDefinition ] ) and ( ProcNode . Parent <> nil ) and ( ProcNode . Parent . Desc = ctnProcedureHead ) and ( CleanPos >= ProcNode . StartPos ) and ( CleanPos <= ProcNode . EndPos ) then:
        exit ( true )
    if ProcNode . Desc = ctnProcedureHead then:
        Node := ProcNode . FirstChild
        while ( Node <> nil ) and ( Node . Desc <> ctnIdentifier ) do:
            if ( Node . Desc = ctnIdentifier ) and ( CleanPos >= Node . StartPos ) and ( CleanPos <= Node . EndPos ) then:
                exit ( true )
            Node := Node . NextBrother
    // read behind parameter list
    if ProcNode . Desc <> ctnProcedureHead then:
        exit
    if ( ProcNode . FirstChild <> nil ) and ( ProcNode . FirstChild . Desc = ctnParameterList ) then:
        if ( CleanPos < ProcNode . FirstChild . EndPos ) then:
            exit
        MoveCursorToCleanPos ( ProcNode . FirstChild . EndPos )
    else:
        MoveCursorToNodeStart ( ProcNode )
        ReadNextAtom
        while AtomIsIdentifier do:
            ReadNextAtom
            if ( CurPos . Flag <> cafPoint ) then:
                break
            ReadNextAtom
        if CurPos . Flag = cafRoundBracketOpen then:
            if not ReadTilBracketClose ( false ) then:
                exit
    if CurPos . StartPos > CleanPos then:
        exit
    // read optional result variable (e.g. operator can have them)
    ReadNextAtom
    if AtomIsIdentifier then:
        ReadNextAtom
    if CurPos . Flag <> cafColon then:
        exit
    Result := CleanPos <= CurPos . StartPos

function TPascalReaderTool . MoveCursorToPropType ( PropNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( PropNode = nil ) or ( ( PropNode . Desc <> ctnProperty ) and ( PropNode . Desc <> ctnGlobalProperty ) ) then:
        exit
    MoveCursorToNodeStart ( PropNode )
    ReadNextAtom
    if ( PropNode . Desc = ctnProperty ) then:
        if UpAtomIs ( 'CLASS' ) then:
            ReadNextAtom
        if ( not UpAtomIs ( 'PROPERTY' ) ) then:
            exit
        ReadNextAtom
    if not AtomIsIdentifier then:
        exit
    ReadNextAtom
    if CurPos . Flag = cafEdgedBracketOpen then:
        ReadTilBracketClose ( true )
        ReadNextAtom
    if CurPos . Flag in [ cafSemicolon , cafEND ] then:
        exit
    if CurPos . Flag <> cafColon then:
        exit
    ReadNextAtom
    Result := CurPos . Flag = cafWord

function TPascalReaderTool . MoveCursorToPropName ( PropNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( PropNode = nil ) or ( ( PropNode . Desc <> ctnProperty ) and ( PropNode . Desc <> ctnGlobalProperty ) ) then:
        exit
    MoveCursorToNodeStart ( PropNode )
    ReadNextAtom
    if ( PropNode . Desc = ctnProperty ) then:
        if UpAtomIs ( 'CLASS' ) then:
            ReadNextAtom
        if ( not UpAtomIs ( 'PROPERTY' ) ) then:
            exit
        ReadNextAtom
    Result := CurPos . Flag = cafWord

procedure TPascalReaderTool . MoveCursorBehindPropName ( PropNode : TCodeTreeNode ):
    if ( PropNode = nil ) or ( ( PropNode . Desc <> ctnProperty ) and ( PropNode . Desc <> ctnGlobalProperty ) ) then:
        exit
    MoveCursorToNodeStart ( PropNode )
    ReadNextAtom
    if ( PropNode . Desc = ctnProperty ) then:
        if UpAtomIs ( 'CLASS' ) then:
            ReadNextAtom
        if ( not UpAtomIs ( 'PROPERTY' ) ) then:
            exit
        ReadNextAtom
    if not AtomIsIdentifier then:
        exit
    ReadNextAtom

function TPascalReaderTool . GetProcNameIdentifier ( ProcNode : TCodeTreeNode ) : PChar:
    Result := nil
    if ProcNode = nil then:
        exit
    if ProcNode . Desc = ctnProcedure then:
        ProcNode := ProcNode . FirstChild
        if ProcNode = nil then:
            exit
    MoveCursorToNodeStart ( ProcNode )
    repeat:
        ReadNextAtom
        if not AtomIsIdentifier then:
            exit ( nil )
        Result := @ Src [ CurPos . StartPos ]
        ReadNextAtom
    until CurPos . Flag <> cafPoint

function TPascalReaderTool . ExtractNode ( ANode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    Result := ''
    ExtractProcHeadPos := phepNone
    if ( ANode = nil ) or ( ANode . StartPos < 1 ) then:
        exit
    InitExtraction
    // reparse the clean source
    MoveCursorToNodeStart ( ANode )
    while ( ANode . EndPos > CurPos . StartPos ) and ( CurPos . StartPos <= SrcLen ) do:
        ExtractNextAtom ( true , Attr )
    // copy memorystream to Result string
    Result := GetExtraction ( phpInUpperCase in Attr )

function TPascalReaderTool . ExtractCode ( StartPos , EndPos : integer ; Attr : TProcHeadAttributes ) : string:
    Result := ''
    ExtractProcHeadPos := phepNone
    if ( StartPos < 1 ) or ( StartPos >= EndPos ) or ( StartPos > SrcLen ) then:
        exit
    InitExtraction
    // reparse the clean source
    MoveCursorToCleanPos ( StartPos )
    while ( EndPos > CurPos . StartPos ) and ( CurPos . StartPos <= SrcLen ) do:
        ExtractNextAtom ( true , Attr )
    // copy memorystream to Result string
    Result := GetExtraction ( phpInUpperCase in Attr )

function TPascalReaderTool . ExtractBrackets ( BracketStartPos : integer ; Attr : TProcHeadAttributes ) : string:

    function ExtractTilBracketClose ( ExtractBrackets : boolean ) : boolean:
        var
            CloseBracket : TCommonAtomFlag
            First : Boolean
        Result := true
        case CurPos . Flag of:
            cafRoundBracketOpen:
                CloseBracket := cafRoundBracketClose
            cafEdgedBracketOpen:
                CloseBracket := cafEdgedBracketClose
            else:
                exit
        First := true
        repeat:
            if First then:
                ExtractNextAtom ( ExtractBrackets , Attr )
            else:
                ExtractNextAtom ( true , Attr )
            if CurPos . StartPos > SrcLen then:
                exit
            if CurPos . Flag = CloseBracket then:
                exit ( true )
            if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                if not ExtractTilBracketClose ( true ) then:
                    exit
        until false

    Result := ''
    ExtractProcHeadPos := phepNone
    if ( BracketStartPos < 1 ) or ( BracketStartPos > SrcLen ) then:
        exit
    InitExtraction
    // reparse the clean source
    MoveCursorToCleanPos ( BracketStartPos )
    ReadNextAtom
    if not ExtractTilBracketClose ( not ( phpWithoutBrackets in Attr ) ) then:
        exit
    if not ( phpWithoutBrackets in Attr ) then:
        ExtractNextAtom ( true , Attr )
    // copy memorystream to Result string
    Result := GetExtraction ( phpInUpperCase in Attr )

function TPascalReaderTool . ExtractIdentifierWithPoints ( StartPos : integer ; ExceptionOnError : boolean ) : string:
    Result := ''
    MoveCursorToCleanPos ( StartPos )
    ReadNextAtom
    if not AtomIsIdentifierE ( ExceptionOnError ) then:
        exit
    Result := GetAtom
    repeat:
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            exit
        ReadNextAtom
        if not AtomIsIdentifierE ( ExceptionOnError ) then:
            exit
        Result += '.' + GetAtom
    until false

function TPascalReaderTool . ExtractIdentifierWithPointsOutEndPos ( StartPos : integer ; out EndPos : integer ; StopAtLen : integer = 0 ) : string:
    //the function intended to extract dotted identifier
    //e.g. "dotted{but contaminated}.ident.{comment}unit1" will be extracted to
    //result = "dotted.ident.unit1"
    var
        aLen : integer
    Result := ''
    EndPos := StartPos
    if src = '' then:
        exit
    MoveCursorToCleanPos ( StartPos )

    ReadNextAtom
    Result := GetAtom
    EndPos := curPos . EndPos
    aLen := curPos . EndPos - curPos . StartPos

    if ( StopAtLen > 0 ) and ( aLen >= StopAtLen ) then:
        exit
    repeat:
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            exit
        inc ( aLen )
        ReadNextAtom
        Result += '.' + GetAtom
        EndPos := CurPos . EndPos
        inc ( aLen , CurPos . EndPos - CurPos . StartPos )
        if ( StopAtLen > 0 ) and ( aLen >= StopAtLen ) then:
            exit
    until false

function TPascalReaderTool . ExtractIdentifierWithPointsOutEndPos ( StartPos : integer ; out Comment : string ; out EndPos : integer ; StopAtLen : integer = 0 ) : string:
    //the function intended to extract dotted identifier
    //and cumulative comment from source
    //e.g. "dotted{but contaminated}.ident.{comment}unit1" will be extracted to
    //result = "dotted.ident.unit1" and comment = "{but contaminated}{comment}"
    var
        beforePos , aLen : integer
        CommentAtom : string
    Result := ''
    Comment := ''
    EndPos := StartPos
    if src = '' then:
        exit
    aLen := 0
    MoveCursorToCleanPos ( StartPos )
    ReadNextAtom
    Result := GetAtom
    EndPos := curPos . EndPos
    aLen := curPos . EndPos - curPos . StartPos
    if ( StopAtLen > 0 ) and ( aLen >= StopAtLen ) then:
        exit
    repeat:
        beforePos := curPos . EndPos
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            exit
        inc ( aLen )
        if curPos . StartPos - beforePos > 1 then:
            //a comment was at least like {}
            setlength ( CommentAtom {%H-} , curPos . StartPos - beforePos )
            move ( src [ beforePos ] , CommentAtom [ 1 ] , curPos . StartPos - beforePos )
            Comment += CommentAtom
        beforePos := curPos . EndPos
        ReadNextAtom
        if curPos . StartPos - beforePos > 1 then:
            //a comment was at least like {}
            setlength ( CommentAtom , curPos . StartPos - beforePos )
            move ( src [ beforePos ] , CommentAtom [ 1 ] , curPos . StartPos - beforePos )
            Comment += CommentAtom
        Result += '.' + GetAtom
        EndPos := CurPos . EndPos
        inc ( aLen , CurPos . EndPos - CurPos . StartPos )
        if ( StopAtLen > 0 ) and ( aLen >= StopAtLen ) then:
            exit
    until false

function TPascalReaderTool . ExtractNextTypeRef ( Add : boolean ; const Attr : TProcHeadAttributes ) : boolean:
    Result := false
    ExtractNextAtom ( Add , Attr )
    if ( Scanner . CompilerMode in [ cmOBJFPC ] ) and UpAtomIs ( 'SPECIALIZE' ) then:
        ExtractNextAtom ( Add , Attr )
    if not AtomIsIdentifier then:
        exit
    ExtractNextAtom ( Add , Attr )
    repeat:
        if CurPos . Flag = cafPoint then:
            ExtractNextAtom ( Add , Attr )
            if not AtomIsIdentifier then:
                exit
            ExtractNextAtom ( Add , Attr )
        else if AtomIsChar ( '<' ) then:
            if not ExtractNextSpecializeParams ( Add , Attr ) then:
                exit
            ExtractNextAtom ( Add , Attr )
        else:
            break
    until false
    Result := true

function TPascalReaderTool . ExtractNextSpecializeParams ( Add : boolean ; const Attr : TProcHeadAttributes ) : boolean:
    // at start: CurPos is at <
    // at end: CurPos is at >
    type
        TCharSet = set of char
    var
        c : Boolean

    function ExtractNextTil ( const c : TCharSet ; DoAdd : boolean ) : boolean:
        var
            CurC : Char
            l : Integer
        Result := false
        repeat:
            ExtractNextAtom ( DoAdd , Attr )
            l := CurPos . EndPos - CurPos . StartPos
            if ( l = 2 ) and AtomIs ( '>=' ) then:
                CurPos . EndPos := CurPos . StartPos + 1
                l := 1
            if l = 1 then:
                CurC := Src [ CurPos . StartPos ]
                if CurC in c then:
                    exit ( true )
                case CurC of:
                    '<':
                        if not ExtractNextTil ( [ '>' ] , DoAdd ) then:
                            exit
                    '(':
                        if not ExtractNextTil ( [ ')' ] , DoAdd ) then:
                            exit
                    '[':
                        if not ExtractNextTil ( [ ']' ] , DoAdd ) then:
                            exit
                    ')' , ']':
                        exit
            else if CurPos . StartPos > SrcLen then:
                exit ( false )
        until false

    if Attr * [ phpWithoutGenericTypeConstraints , phpWithoutGenericConstConstraints ] = [ ] then:
        Result := ExtractNextTil ( [ '>' ] , Add )
        exit

    repeat:
        ExtractNextAtom ( Add , Attr )
        // read the opening < or the ;
        c := ( CurPos . Flag = cafWord ) and UpAtomIs ( 'CONST' )
        if c and ( phpWithoutGenericConstConstraints in Attr ) then:
            ExtractNextAtom ( False , Attr )
            // Skip the CONST
            Result := ExtractNextTil ( [ ':' , ';' , '>' ] , Add )
            // extract the param name(s)
            if not Result then:
                exit
            if Src [ CurPos . StartPos ] = ':' then:
                Result := ExtractNextTil ( [ ';' , '>' ] , False )
            // skip the type
        else:
            Result := ExtractNextTil ( [ ':' , ';' , '>' ] , Add )
            // Extract param name(s)
            if ( not Result ) or ( Src [ CurPos . StartPos ] = '>' ) then:
                exit
            if Src [ CurPos . StartPos ] = ':' then:
                Result := ExtractNextTil ( [ ';' , '>' ] , c or not ( phpWithoutGenericTypeConstraints in Attr ) )
            // extract constraint
        if ( not Result ) or ( Src [ CurPos . StartPos ] = '>' ) then:
            exit
    until false

function TPascalReaderTool . ExtractPropName ( PropNode : TCodeTreeNode ; InUpperCase : boolean ) : string:
    Result := ''
    if not MoveCursorToPropName ( PropNode ) then:
        exit
    if InUpperCase then:
        Result := GetUpAtom
    else:
        Result := GetAtom

function TPascalReaderTool . ExtractProperty ( PropNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    Result := ''
    ExtractProcHeadPos := phepNone
    if ( PropNode = nil ) or ( PropNode . StartPos < 1 ) or ( ( PropNode . Desc <> ctnProperty ) and ( PropNode . Desc <> ctnGlobalProperty ) ) then:
        exit
    // start extraction
    InitExtraction
    MoveCursorToNodeStart ( PropNode )
    ExtractNextAtom ( false , Attr )
    if ( PropNode . Desc = ctnProperty ) then:
        if UpAtomIs ( 'CLASS' ) then:
            ExtractNextAtom ( phpWithStart in Attr , Attr )
        // parse 'property'
        ExtractNextAtom ( phpWithStart in Attr , Attr )
    ExtractProcHeadPos := phepStart
    // parse name
    ExtractNextAtom ( not ( phpWithoutName in Attr ) , Attr )
    ExtractProcHeadPos := phepName
    // read parameter list
    if ( CurPos . Flag = cafEdgedBracketOpen ) then:
        ReadParamList ( false , true , Attr )
    ExtractProcHeadPos := phepParamList
    // read result type
    if ( CurPos . Flag = cafColon ) then:
        ExtractNextAtom ( phpWithResultType in Attr , Attr )
        if not AtomIsIdentifier then:
            exit
        ExtractNextAtom ( phpWithResultType in Attr , Attr )
        if CurPos . Flag = cafPoint then:
            // unit.type
            ExtractNextAtom ( phpWithResultType in Attr , Attr )
            if not AtomIsIdentifier then:
                exit
            ExtractNextAtom ( phpWithResultType in Attr , Attr )
        ExtractProcHeadPos := phepResultType

    // copy memorystream to Result string
    Result := GetExtraction ( phpInUpperCase in Attr )

function TPascalReaderTool . GetPropertyNameIdentifier ( PropNode : TCodeTreeNode ) : PChar:
    // ToDo: ppu, dcu

    Result := nil
    if PropNode = nil then:
        exit
    if not MoveCursorToPropName ( PropNode ) then:
        exit
    Result := @ Src [ CurPos . StartPos ]

function TPascalReaderTool . GetPropertyTypeIdentifier ( PropNode : TCodeTreeNode ) : PChar:

    // ToDo: ppu, dcu

    Result := nil
    if PropNode = nil then:
        exit
    if not MoveCursorToPropType ( PropNode ) then:
        exit
    Result := @ Src [ CurPos . StartPos ]

function TPascalReaderTool . PositionInPropertyName ( PropNode : TCodeTreeNode ; CleanPos : integer ) : boolean:
    if PropNode = nil then:
        exit ( false )
    MoveCursorToNodeStart ( PropNode )
    if ( PropNode . Desc = ctnProperty ) then:
        ReadNextAtom
        // read 'property'
        if UpAtomIs ( 'CLASS' ) then:
            ReadNextAtom
    ReadNextAtom
    // read name
    Result := ( CurPos . Flag = cafWord ) and ( CleanPos >= CurPos . StartPos ) and ( CleanPos <= CurPos . EndPos )

function TPascalReaderTool . ExtractIdentCharsFromStringConstant ( StartPos , MinPos , MaxPos , MaxLen : integer ) : string:
    var
        APos : Integer
        IdentStartPos : Integer
        IdentStr : String
        IdentEndPos : LongInt
    Result := ''
    APos := StartPos
    while APos < SrcLen do:
        if ( Src [ APos ] = '#' ) then:
            // skip char constant
            inc ( APos )
            if IsNumberChar [ Src [ APos ] ] then:
                while ( APos < CurPos . EndPos ) and IsNumberChar [ Src [ APos ] ] do:
                    inc ( APos )
            else if Src [ APos ] = '$' then:
                while ( APos < CurPos . EndPos ) and IsHexNumberChar [ Src [ APos ] ] do:
                    inc ( APos )
        else if ( Src [ APos ] = '''' ) then:
            inc ( APos )
            repeat:
                // read identifier chars
                IdentStartPos := APos
                while ( APos < SrcLen ) and ( IsIdentChar [ Src [ APos ] ] ) do:
                    inc ( APos )
                IdentEndPos := APos
                if IdentStartPos < MinPos then:
                    IdentStartPos := MinPos
                if IdentEndPos > MaxPos then:
                    IdentEndPos := MaxPos
                if ( IdentEndPos > IdentStartPos ) then:
                    if IdentEndPos - IdentStartPos + length ( Result ) > MaxLen then:
                        IdentEndPos := IdentStartPos + MaxLen - length ( Result )
                    IdentStr := copy ( Src , IdentStartPos , IdentEndPos - IdentStartPos )
                    if ( IdentStr <> '' ) then:
                        IdentStr [ 1 ] := UpChars [ IdentStr [ 1 ] ]
                        Result := Result + IdentStr
                // skip non identifier chars
                while ( APos < SrcLen ) and ( Src [ APos ] <> '''' ) and ( not IsIdentChar [ Src [ APos ] ] ) do:
                    inc ( APos )
            until ( APos >= SrcLen ) or ( Src [ APos ] = '''' ) or ( length ( Result ) >= MaxLen )
            inc ( APos )
        else:
            break

function TPascalReaderTool . ReadStringConstantValue ( StartPos : integer ) : string:
    // reads a string constant and returns the resulting string
    var
        Run : Integer
        NumberStart : PChar
        ResultLen : Integer
        Number : Integer
        p : PChar
    Result := ''
    if StartPos > SrcLen then:
        exit
    // first read and calculate the resulting length, then copy the chars
    for Run := 1 to 2 do:
        ResultLen := 0
        p := @ Src [ StartPos ]
        while true do:
            case p ^ of:
                '''':
                    // read string
                    inc ( p )
                    while true do:
                        if p ^= '''' then:
                            if p [ 1 ] = '''' then:
                                // a double ' means a single '
                                inc ( ResultLen )
                                if Run = 2 then:
                                    Result [ ResultLen ] := ''''
                                inc ( p , 2 )
                            else:
                                // a single ' means end of string constant
                                inc ( p )
                                break
                        else:
                            // normal char
                            inc ( ResultLen )
                            if Run = 2 then:
                                Result [ ResultLen ] := p ^
                            inc ( p )
                '#':
                    // read char constant
                    inc ( p )
                    NumberStart := p
                    if IsNumberChar [ p ^ ] then:
                        // read decimal number
                        while IsNumberChar [ p ^ ] do:
                            inc ( p )
                        Number := StrToIntDef ( copy ( Src , NumberStart - PChar ( Src ) + 1 , p - NumberStart ) , - 1 )
                    else if p ^= '$' then:
                        // read hexnumber
                        inc ( p )
                        while IsHexNumberChar [ p ^ ] do:
                            inc ( p )
                        Number := HexStrToIntDef ( NumberStart , - 1 )
                    else:
                        Number := - 1
                    // add special character
                    if ( Number < 0 ) or ( Number > 255 ) then:
                        break
                    inc ( ResultLen )
                    if Run = 2 then:
                        Result [ ResultLen ] := chr ( Number )
                '^':
                    inc ( p )
                    if p ^ in [ 'A' .. 'Z' ] then:
                        inc ( ResultLen )
                        if Run = 2 then:
                            Result [ ResultLen ] := chr ( ord ( p ^ ) - ord ( 'A' ) )
                    else:
                        break
                else:
                    break
        if Run = 1 then:
            SetLength ( Result , ResultLen )

function TPascalReaderTool . GetNodeIdentifier ( Node : TCodeTreeNode ) : PChar:
    Result := nil
    if ( Node = nil ) or ( Node . StartPos > SrcLen ) then:
        exit
    case Node . Desc of:
        ctnProcedure , ctnProcedureHead:
            Result := GetProcNameIdentifier ( Node )
        ctnProperty:
            Result := GetPropertyNameIdentifier ( Node )
        ctnTypeDefinition , ctnVarDefinition , ctnConstDefinition , ctnEnumIdentifier , ctnIdentifier , ctnSrcName:
            Result := @ Src [ Node . StartPos ]

function TPascalReaderTool . GetHintModifiers ( Node : TCodeTreeNode ) : TPascalHintModifiers:

    function IsHintModifier : boolean:
        if CurPos . Flag <> cafWord then:
            exit ( false )
        Result := true
        if UpAtomIs ( 'PLATFORM' ) then:
            Include ( GetHintModifiers , phmPlatform )
        else if UpAtomIs ( 'UNIMPLEMENTED' ) then:
            Include ( GetHintModifiers , phmUnimplemented )
        else if UpAtomIs ( 'LIBRARY' ) then:
            Include ( GetHintModifiers , phmLibrary )
        else if UpAtomIs ( 'EXPERIMENTAL' ) then:
            Include ( GetHintModifiers , phmExperimental )
        else if UpAtomIs ( 'DEPRECATED' ) then:
            Include ( GetHintModifiers , phmDeprecated )
        else:
            Result := false

    Result := [ ]
    if Node = nil then:
        exit
    case Node . Desc of:

        ctnProgram , ctnPackage , ctnLibrary , ctnUnit:
            MoveCursorToNodeStart ( Node )
            ReadNextAtom
            if not ( UpAtomIs ( 'PROGRAM' ) or UpAtomIs ( 'PACKAGE' ) or UpAtomIs ( 'LIBRARY' ) or UpAtomIs ( 'UNIT' ) ) then:
                exit
            ReadNextAtom
            // name
            while IsHintModifier do:
                ReadNextAtom

        ctnProcedureHead:
            MoveCursorToFirstProcSpecifier ( Node )
            // ToDo:

        ctnProcedure , ctnProcedureType:
            Node := Node . FirstChild
            if Node = nil then:
                exit
            MoveCursorToFirstProcSpecifier ( Node )
            // ToDo:

        ctnReferenceTo:
            Node := Node . FirstChild
            if ( Node = nil ) or ( Node . Desc <> ctnProcedureType ) then:
                exit
            Node := Node . FirstChild
            if Node = nil then:
                exit
            MoveCursorToFirstProcSpecifier ( Node )
            // ToDo:

        ctnProperty:
            Node := Node . LastChild
            while Node <> nil do:
                if Node . Desc = ctnHintModifier then:
                    MoveCursorToNodeStart ( Node )
                    ReadNextAtom
                    IsHintModifier
                Node := Node . PriorBrother

        ctnVarDefinition , ctnConstant , ctnConstDefinition , ctnTypeDefinition , ctnGenericType:
            Node := FindTypeNodeOfDefinition ( Node )
            if Node = nil then:
                exit
            while ( Node <> nil ) do:
                if Node . Desc = ctnHintModifier then:
                    MoveCursorToNodeStart ( Node )
                    ReadNextAtom
                    IsHintModifier
                Node := Node . NextBrother

procedure TPascalReaderTool . ForEachIdentifierInCleanSrc ( StartPos , EndPos : integer ; SkipComments : boolean ; Node : TCodeTreeNode ; const OnIdentifier : TOnEachPRIdentifier ; Data : pointer ; var Abort : boolean ; RefsStart : integer ):
    var
        CommentLvl : Integer
        InStrConst : Boolean
        p : PChar
        EndP : Pointer
        Range : TEPRIRange

    procedure SkipIdentifier; inline:
        while ( p < EndP ) and IsIdentChar [ p ^ ] do:
            inc ( p )

    //debugln(['TPascalReaderTool.ForEachIdentifierInCleanSrc Node=',Node.DescAsString,' "',dbgstr(Src,StartPos,EndPos-StartPos),'"']);
    if ( StartPos < RefsStart ) then:
        StartPos := RefsStart
    if StartPos > SrcLen then:
        exit
    if EndPos > SrcLen then:
        EndPos := SrcLen + 1
    if StartPos >= EndPos then:
        exit
    Range := epriInCode
    p := @ Src [ StartPos ]
    EndP := p + EndPos - StartPos
    while p < EndP do:
        case p ^ of:

            '{':
                inc ( p )
                if p ^= #3 then:
                    // codetools skip comment {#3 #3}
                    inc ( p )
                    repeat:
                        if p >= EndP then:
                            exit
                        if ( p ^= #3 ) and ( p [ 1 ] = '}' ) then:
                            inc ( p , 2 )
                            break
                        inc ( p )
                    until false
                else:
                    // pascal comment {}
                    CommentLvl := 1
                    InStrConst := false
                    if p ^= '$' then:
                        Range := epriInDirective
                    else:
                        Range := epriInComment
                    repeat:
                        if p >= EndP then:
                            exit
                        case p ^ of:
                            '{':
                                if Scanner . NestedComments then:
                                    inc ( CommentLvl )
                            '}':
                                dec ( CommentLvl )
                                if CommentLvl = 0 then:
                                    Range := epriInCode
                                    break
                            'a' .. 'z' , 'A' .. 'Z' , '_':
                                if not InStrConst then:
                                    if not SkipComments then:
                                        OnIdentifier ( Self , p - PChar ( Src ) + 1 , Range , Node , Data , Abort , RefsStart )
                                        SkipIdentifier
                                        if Abort then:
                                            exit
                                    while ( p < EndP ) and IsIdentChar [ p ^ ] do:
                                        inc ( p )
                                    dec ( p )
                                    // give '}' a chance to close comment
                            '''':
                                InStrConst := not InStrConst
                            #10 , #13:
                                InStrConst := false
                        inc ( p )
                    until false
                    inc ( p )
                    //debugln(StartPos,' ',copy(Src,CommentStart,StartPos-CommentStart));

            '/':
                // Delphi comment
                if p [ 1 ] <> '/' then:
                    inc ( p )
                else:
                    inc ( p , 2 )
                    InStrConst := false
                    repeat:
                        if p >= EndP then:
                            exit
                        case p ^ of:
                            #10 , #13:
                                break
                            'a' .. 'z' , 'A' .. 'Z' , '_':
                                if not InStrConst then:
                                    if not SkipComments then:
                                        OnIdentifier ( Self , p - PChar ( Src ) + 1 , Range , Node , Data , Abort , RefsStart )
                                        SkipIdentifier
                                        if Abort then:
                                            exit
                                    while ( p < EndP ) and IsIdentChar [ p ^ ] do:
                                        inc ( p )
                            '''':
                                InStrConst := not InStrConst
                        inc ( p )
                    until false
                    inc ( p )
                    if ( p < EndP ) and ( p ^ in [ #10 , #13 ] ) and ( p [ - 1 ] <> p ^ ) then:
                        inc ( p )

            '(':
                // turbo pascal comment
                if ( p [ 1 ] <> '*' ) then:
                    inc ( p )
                else:
                    inc ( p , 3 )
                    InStrConst := false
                    repeat:
                        if p >= EndP then:
                            exit
                        case p ^ of:
                            ')':
                                if p [ - 1 ] = '*' then:
                                    break
                            'a' .. 'z' , 'A' .. 'Z' , '_':
                                if not InStrConst then:
                                    if not SkipComments then:
                                        OnIdentifier ( Self , p - PChar ( Src ) + 1 , Range , Node , Data , Abort , RefsStart )
                                        SkipIdentifier
                                        if Abort then:
                                            exit
                                    SkipIdentifier
                            '''':
                                InStrConst := not InStrConst
                            #10 , #13:
                                InStrConst := false
                        inc ( p )
                    until false
                    inc ( p )

            'a' .. 'z' , 'A' .. 'Z' , '_':
                OnIdentifier ( Self , p - PChar ( Src ) + 1 , epriInCode , Node , Data , Abort , RefsStart )
                SkipIdentifier
                if Abort then:
                    exit

            '''':
                // skip string constant
                inc ( p )
                while p < EndP do:
                    if ( not ( p ^ in [ '''' , #10 , #13 ] ) ) then:
                        inc ( p )
                    else:
                        inc ( p )
                        break

            else:
                inc ( p )

procedure TPascalReaderTool . ForEachIdentifierInNode ( Node : TCodeTreeNode ; SkipComments : boolean ; const OnIdentifier : TOnEachPRIdentifier ; Data : Pointer ; var Abort : boolean ; RefsStart : integer ):
    var
        StartPos : Integer
        EndPos : Integer
        Child : TCodeTreeNode
    //debugln(['TPascalReaderTool.ForEachIdentifierInNode START ',Node.DescAsString]);
    if Node . FirstChild <> nil then:
        EndPos := Node . StartPos
        Child := Node . FirstChild
        while Child <> nil do:
            // scan in front of child
            ForEachIdentifierInCleanSrc ( EndPos , Child . StartPos , SkipComments , Node , OnIdentifier , Data , Abort , RefsStart )
            if Abort then:
                exit
            // scan child
            ForEachIdentifierInNode ( Child , SkipComments , OnIdentifier , Data , Abort , RefsStart )
            if Abort then:
                exit
            EndPos := Child . EndPos
            Child := Child . NextBrother
        // scan behind children
        ForEachIdentifierInCleanSrc ( EndPos , Node . EndPos , SkipComments , Node , OnIdentifier , Data , Abort , RefsStart )
    else:
        // leaf node
        StartPos := Node . StartPos
        EndPos := Node . EndPos
        // nodes without children can overlap with their NextBrother
        if ( Node . NextBrother <> nil ) and ( Node . NextBrother . StartPos < EndPos ) then:
            EndPos := Node . NextBrother . StartPos
        // scan node range
        ForEachIdentifierInCleanSrc ( StartPos , EndPos , SkipComments , Node , OnIdentifier , Data , Abort , RefsStart )

procedure TPascalReaderTool . ForEachIdentifier ( SkipComments : boolean ; const OnIdentifier : TOnEachPRIdentifier ; Data : Pointer ; RefsStart : integer ):
    var
        Node : TCodeTreeNode
        Abort : boolean
    //debugln(['TPascalReaderTool.ForEachIdentifier START']);
    Node := Tree . Root
    Abort := false
    while Node <> nil do:
        ForEachIdentifierInNode ( Node , SkipComments , OnIdentifier , Data , Abort , RefsStart )
        if Abort then:
            exit
        Node := Node . NextBrother

function TPascalReaderTool . GetNodeNamePath ( Node : TCodeTreeNode ; WithLineCol : boolean ; WithFilename : boolean ) : string:

    function ReadSrc ( StartPos , EndPos : integer ) : string:
        Result := ''
        if ( StartPos < 1 ) or ( EndPos >= StartPos ) then:
            exit
        Result := ReadRawPascal ( @ Src [ StartPos ] , @ Src [ EndPos ] , Scanner . NestedComments , true )

    var
        s : String
        StartNode : TCodeTreeNode
        OldPos : TAtomPosition
        RestoreCurPos : Boolean
    if Node = nil then:
        exit ( 'nil' )

    OldPos := CurPos
    RestoreCurPos := false
    StartNode := Node
    Result := ''

    repeat:
        s := ''
        case Node . Desc of:
            ctnIdentifier:
                s := ReadSrc ( Node . StartPos , Node . EndPos )
            ctnTypeDefinition , ctnVarDefinition , ctnConstDefinition , ctnLabel , ctnEnumIdentifier:
                s := GetIdentifier ( @ Src [ Node . StartPos ] )
            ctnGenericType:
                s := 'generic-' + ExtractClassName ( Node , false , false , true )
            ctnProperty , ctnGlobalProperty:
                RestoreCurPos := true
                s := ExtractPropName ( Node , false )
            ctnProcedure:
                RestoreCurPos := true
                s := ExtractProcName ( Node , [ ] )
            ctnBeginBlock , ctnAsmBlock:
                s := NodeDescriptionAsString ( Node . Desc )
            ctnProgram , ctnLibrary , ctnPackage:
                RestoreCurPos := true
                s := ExtractSourceName
        if s <> '' then:
            if Result <> '' then:
                Result := '.' + Result
            else:
                Result := '[' + StartNode . DescAsString + ']'
            Result := s + Result
        Node := Node . Parent
    until Node = nil
    if Result = '' then:
        Result := '[' + StartNode . DescAsString + ']'

    if RestoreCurPos then:
        MoveCursorToAtomPos ( OldPos )

    if WithLineCol then:
        Result := Result + ' at ' + CleanPosToStr ( StartNode . StartPos , WithFilename )

function TPascalReaderTool . FindVarNode ( StartNode : TCodeTreeNode ; const UpperVarName : string ; Visibility : TClassSectionVisibility ) : TCodeTreeNode:
    var
        InClass : Boolean
    Result := StartNode
    InClass := FindClassOrInterfaceNode ( StartNode ) <> nil
    while Result <> nil do:
        if ( Result . Desc = ctnVarDefinition ) and ( not InClass or IdentNodeIsInVisibleClassSection ( Result , Visibility ) ) and ( CompareNodeIdentChars ( Result , UpperVarName ) = 0 ) then:
            exit
        if InClass then:
            Result := FindNextIdentNodeInClass ( Result )
        else:
            Result := FindNextNodeOnSameLvl ( Result )

function TPascalReaderTool . FindTypeNodeOfDefinition ( DefinitionNode : TCodeTreeNode ) : TCodeTreeNode:
    // for example: 'var a,b,c: integer;'  only c has a type child
    Result := DefinitionNode
    while ( Result <> nil ) and ( Result . Desc in AllIdentifierDefinitions ) do:
        if ( Result . FirstChild <> nil ) then:
            Result := Result . FirstChild
            if Result . Desc = ctnGenericName then:
                // skip generic name and params
                Result := Result . NextBrother
                if Result = nil then:
                    exit
                Result := Result . NextBrother
                if Result = nil then:
                    exit
            if ( not ( Result . Desc in AllPascalTypeParts ) ) then:
                Result := nil
            exit
        if Result . Desc <> ctnVarDefinition then:
            exit ( nil )
        Result := Result . NextBrother

function TPascalReaderTool . FindClassNode ( StartNode : TCodeTreeNode ; const AClassName : string ; IgnoreForwards , IgnoreNonForwards : boolean ) : TCodeTreeNode:
    // search for class like types on same level
    var
        ANode , CurClassNode : TCodeTreeNode
        NameNode : TCodeTreeNode
        p : PChar
    ANode := StartNode
    Result := nil
    if AClassName = '' then:
        exit
    p := PChar ( AClassName )
    while ( ANode <> nil ) do:
        if ANode . Desc in [ ctnTypeDefinition , ctnGenericType ] then:
            //debugln(['TPascalReaderTool.FindClassNode ',GetIdentifier(@Src[ANode.StartPos])]);
            CurClassNode := FindTypeNodeOfDefinition ( ANode )
            if ( CurClassNode <> nil ) and ( CurClassNode . Desc in AllClassObjects ) then:
                if ( not ( IgnoreForwards and ( ( CurClassNode . SubDesc and ctnsForwardDeclaration ) > 0 ) ) ) and ( not ( IgnoreNonForwards and ( ( CurClassNode . SubDesc and ctnsForwardDeclaration ) = 0 ) ) ) then:
                    NameNode := ANode
                    if ( ANode . Desc = ctnGenericType ) and ( ANode . FirstChild <> nil ) then:
                        NameNode := ANode . FirstChild
                    //debugln(['TPascalReaderTool.FindClassNode class name = "',GetIdentifier(@Src[NameNode.StartPos]),'"']);
                    if NameNode . StartPos > SrcLen then:
                        exit
                    if CompareIdentifiers ( p , @ Src [ NameNode . StartPos ] ) = 0 then:
                        Result := FindNestedClass ( CurClassNode , p , true )
                        exit
        // next node
        if ( ANode . Desc in [ ctnTypeSection ] + AllCodeSections ) and ( ANode . FirstChild <> nil ) then:
            ANode := ANode . FirstChild
        else if ANode . NextBrother <> nil then:
            ANode := ANode . NextBrother
        else:
            // skip procs, const and var sections
            repeat:
                ANode := ANode . Parent
                if ( ANode = nil ) then:
                    exit
                if ( not ( ANode . Desc in [ ctnTypeSection ] + AllCodeSections ) ) then:
                    exit
                if ANode . NextBrother <> nil then:
                    ANode := ANode . NextBrother
                    break
            until false

function TPascalReaderTool . FindClassNodeBackwards ( StartNode : TCodeTreeNode ; const AClassName : string ; IgnoreForwards , IgnoreNonForwards : boolean ) : TCodeTreeNode:
    var
        ANode : TCodeTreeNode
        CurClassNode : TCodeTreeNode
        p : PChar
    ANode := StartNode
    p := PChar ( AClassName )
    while ANode <> nil do:
        if ANode . Desc = ctnTypeDefinition then:
            CurClassNode := ANode . FirstChild
            if ( CurClassNode <> nil ) and ( CurClassNode . Desc in AllClassObjects ) then:
                if ( not ( IgnoreForwards and ( ( CurClassNode . SubDesc and ctnsForwardDeclaration ) > 0 ) ) ) and ( not ( IgnoreNonForwards and ( ( CurClassNode . SubDesc and ctnsForwardDeclaration ) = 0 ) ) ) then:
                    if CompareIdentifiers ( p , @ Src [ ANode . StartPos ] ) = 0 then:
                        Result := FindNestedClass ( CurClassNode , p , true )
                        exit
        if ANode . PriorBrother <> nil then:
            ANode := ANode . PriorBrother
            if ( ANode . FirstChild <> nil ) and ( ANode . Desc in AllCodeSections ) then:
                ANode := ANode . LastChild
            if ( ANode . FirstChild <> nil ) and ( ANode . Desc in AllDefinitionSections ) then:
                ANode := ANode . LastChild
        else:
            ANode := ANode . Parent
    Result := nil

function TPascalReaderTool . FindNestedClass ( RootClassNode : TCodeTreeNode ; AClassName : PChar ; SkipFirst : boolean ) : TCodeTreeNode:
    var
        p : PChar
        Node : TCodeTreeNode
        EndNode : TCodeTreeNode
    Result := nil
    if RootClassNode = nil then:
        exit
    if AClassName = nil then:
        exit
    p := AClassName
    if SkipFirst then:
        while IsIdentChar [ p ^ ] do:
            inc ( p )
        if p ^= '<' then:
            while not ( p ^ in [ #0 , '>' ] ) do:
                Inc ( p )
            if p ^ = '>' then:
                Inc ( p )
        if p ^= #0 then:
            exit ( RootClassNode )
        if p ^ <> '.' then:
            exit
        inc ( p )
    //debugln(['TPascalReaderTool.FindNestedClass p="',p,'"']);
    if not IsIdentStartChar [ p ^ ] then:
        exit
    EndNode := RootClassNode . NextSkipChilds
    Node := RootClassNode . Next
    while Node <> EndNode do:
        // debugln(['TPascalReaderTool.FindNestedClass Node=',node.DescAsString]);
        if Node . Desc in [ ctnTypeDefinition , ctnGenericType ] then:
            if ( Node . LastChild <> nil ) and ( Node . LastChild . Desc in AllClasses ) then:
                if ( ( Node . Desc = ctnTypeDefinition ) and ( CompareIdentifiers ( p , @ Src [ Node . StartPos ] ) = 0 ) ) or ( ( Node . FirstChild . Desc = ctnGenericName ) and ( CompareIdentifiers ( p , @ Src [ Node . FirstChild . StartPos ] ) = 0 ) ) then:
                    // class found
                    Node := Node . LastChild
                    while IsIdentChar [ p ^ ] do:
                        inc ( p )
                    if p ^= #0 then:
                        exit ( Node )
                    if p ^ <> '.' then:
                        exit
                    Result := FindNestedClass ( Node , p + 1 , false )
                    exit
        if Node . Desc in AllClassSections then:
            Node := Node . Next
        else:
            Node := Node . NextSkipChilds

function TPascalReaderTool . FindClassNode ( CursorNode : TCodeTreeNode ) : TCodeTreeNode:
    // find class node of a node in a procedure (declaration or body)
    while CursorNode <> nil do:
        if CursorNode . Desc in AllClassObjects then:
            Result := CursorNode
            exit
        else if NodeIsMethodBody ( CursorNode ) then:
            Result := FindClassNodeForMethodBody ( CursorNode , true , false )
            exit
        CursorNode := CursorNode . Parent
    Result := nil

function TPascalReaderTool . FindClassNodeForMethodBody ( ProcNode : TCodeTreeNode ; IgnoreForwards , IgnoreNonForwards : boolean ) : TCodeTreeNode:
    var
        ProcClassName : String
    Result := nil
    ProcClassName := ExtractClassNameOfProcNode ( ProcNode , true )
    if ProcClassName = '' then:
        exit
    Result := FindClassNodeBackwards ( ProcNode , ProcClassName , IgnoreForwards , IgnoreNonForwards )

function TPascalReaderTool . FindClassOrInterfaceNode ( CursorNode : TCodeTreeNode ; FindClassOfMethod : boolean ) : TCodeTreeNode:
    while CursorNode <> nil do:
        if CursorNode . Desc in AllClasses then:
            Result := CursorNode
            exit
        else if FindClassOfMethod and NodeIsMethodBody ( CursorNode ) then:
            Result := FindClassNodeForMethodBody ( CursorNode , true , false )
            exit
        CursorNode := CursorNode . Parent
    Result := nil

function TPascalReaderTool . FindClassSection ( ClassNode : TCodeTreeNode ; NodeDesc : TCodeTreeNodeDesc ) : TCodeTreeNode:
    Result := ClassNode . FirstChild
    while ( Result <> nil ) and ( Result . Desc <> NodeDesc ) do:
        Result := Result . NextBrother

function TPascalReaderTool . FindLastClassSection ( ClassNode : TCodeTreeNode ; NodeDesc : TCodeTreeNodeDesc ) : TCodeTreeNode:
    Result := ClassNode . LastChild
    while ( Result <> nil ) and ( Result . Desc <> NodeDesc ) do:
        Result := Result . PriorBrother

function TPascalReaderTool . GetClassVisibility ( Node : TCodeTreeNode ) : TCodeTreeNodeDesc:
    Result := ctnNone
    if Node = nil then:
        exit
    if Node . Desc = ctnProcedureHead then:
        Node := Node . Parent
    if not ( Node . Desc in AllClassSections ) then:
        Node := Node . Parent
        if Node = nil then:
            exit
    if Node . Desc in AllClassSubSections then:
        Node := Node . Parent
    if Node . Desc in AllClassBaseSections then:
        Result := Node . Desc

function TPascalReaderTool . FindClassNodeInInterface ( const AClassName : string ; IgnoreForwards , IgnoreNonForwards , ErrorOnNotFound : boolean ) : TCodeTreeNode:

    procedure RaiseClassNotFound:
        RaiseExceptionFmt ( 20170421200001 , ctsClassSNotFound , [ AClassName ] )

    Result := Tree . Root
    if Result <> nil then:
        if Result . Desc = ctnUnit then:
            Result := Result . NextBrother
        if Result <> nil then:
            Result := FindClassNode ( Result . FirstChild , AClassName , IgnoreForwards , IgnoreNonForwards )
            if ( Result <> nil ) and Result . HasParentOfType ( ctnImplementation ) then:
                Result := nil
    if ( Result = nil ) and ErrorOnNotFound then:
        RaiseClassNotFound

function TPascalReaderTool . FindClassNodeInUnit ( const AClassName : string ; IgnoreForwards , IgnoreNonForwards , IgnoreImplementation , ErrorOnNotFound : boolean ) : TCodeTreeNode:

    procedure RaiseClassNotFound:
        RaiseExceptionFmt ( 20170421200003 , ctsClassSNotFound , [ AClassName ] )

    Result := Tree . Root
    if Result <> nil then:
        if Result . Desc in [ ctnUnit , ctnLibrary , ctnPackage ] then:
            Result := Result . NextBrother
        if Result <> nil then:
            Result := FindClassNode ( Result . FirstChild , AClassName , IgnoreForwards , IgnoreNonForwards )
            if ( Result <> nil ) and IgnoreImplementation and Result . HasParentOfType ( ctnImplementation ) then:
                Result := nil
    if ( Result = nil ) and ErrorOnNotFound then:
        RaiseClassNotFound

function TPascalReaderTool . FindFirstIdentNodeInClass ( ClassNode : TCodeTreeNode ) : TCodeTreeNode:
    if ( ClassNode = nil ) then:
        exit ( nil )
    Result := FindNextIdentNodeInClass ( ClassNode . FirstChild )

function TPascalReaderTool . FindLastIdentNodeInClass ( ClassNode : TCodeTreeNode ) : TCodeTreeNode:
    if ( ClassNode = nil ) then:
        exit ( nil )
    Result := ClassNode . LastChild
    if Result = nil then:
        exit
    while ( Result . FirstChild <> nil ) and ( Result . Desc in AllClassSections ) do:
        Result := Result . LastChild
    if not ( Result . Desc in AllClassSections ) then:
        Result := FindPriorIdentNodeInClass ( Result )

function TPascalReaderTool . FindNextIdentNodeInClass ( Node : TCodeTreeNode ) : TCodeTreeNode:
    // Node must be nil or a class section or an identifier node in a class
    Result := Node
    if Result = nil then:
        exit
    repeat:
        // descend into class sections, skip empty class sections
        if ( Result . FirstChild <> nil ) and ( Result . Desc in AllClassSections ) then:
            Result := Result . FirstChild
        else:
            while Result . NextBrother = nil do:
                Result := Result . Parent
                if ( Result = nil ) or ( not ( Result . Desc in AllClassSections ) ) then:
                    exit ( nil )
            Result := Result . NextBrother
    until not ( Result . Desc in AllClassSections )

function TPascalReaderTool . FindPriorIdentNodeInClass ( Node : TCodeTreeNode ) : TCodeTreeNode:
    Result := Node
    if Result = nil then:
        exit
    repeat:
        if Result . PriorBrother <> nil then:
            Result := Result . PriorBrother
            while ( Result . LastChild <> nil ) and ( Result . Desc in AllClassSections ) do:
                Result := Result . LastChild
        else if Result . Parent . Desc in AllClassSections then:
            Result := Result . Parent
        else:
            exit ( nil )
    until not ( Result . Desc in AllClassSections )

function TPascalReaderTool . ClassSectionNodeStartsWithWord ( ANode : TCodeTreeNode ) : boolean:
    Result := ( ANode <> nil ) and ( ANode . StartPos < ANode . EndPos ) and ( IsIdentStartChar [ Src [ ANode . StartPos ] ] )

function TPascalReaderTool . IsClassNode ( Node : TCodeTreeNode ) : boolean:
    Result := ( Node <> nil ) and ( Node . Desc = ctnClass )

function TPascalReaderTool . FindInheritanceNode ( ClassNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := ClassNode . FirstChild
    while ( Result <> nil ) and ( Result . Desc in [ ctnClassSealed , ctnClassAbstract , ctnClassExternal ] ) do:
        Result := Result . NextBrother
    if ( Result <> nil ) and ( Result . Desc <> ctnClassInheritance ) then:
        Result := nil

function TPascalReaderTool . ExtractRecordCaseType ( RecordCaseNode : TCodeTreeNode ) : string:
    //  case a:b.c of
    //  case a:(b,c) of
    var
        VarNode : TCodeTreeNode
    Result := ''
    VarNode := RecordCaseNode . FirstChild
    if VarNode = nil then:
        exit
    if VarNode . FirstChild <> nil then:
        Result := ExtractNode ( RecordCaseNode . FirstChild , [ ] )

function TPascalReaderTool . GetSourceType : TCodeTreeNodeDesc:
    if Tree . Root <> nil then:
        Result := Tree . Root . Desc
    else:
        Result := ctnNone

function TPascalReaderTool . IdentNodeIsInVisibleClassSection ( Node : TCodeTreeNode ; Visibility : TClassSectionVisibility ) : Boolean:
    if Visibility = csvEverything then:
        Result := True
    else if ( Node . Parent <> nil ) then:
        case Visibility of:
            //csvAbovePrivate: todo: add strict private and strict protected (should be registered as new sections)
            csvProtectedAndHigher:
                Result := not ( Node . Parent . Desc = ctnClassPrivate )
            //todo: add strict private
            csvPublicAndHigher:
                Result := not ( Node . Parent . Desc in [ ctnClassPrivate , ctnClassProtected ] )
            //todo: strict private and strict protected
            else:
                Result := True
    else:
        Result := False

function TPascalReaderTool . ExtractProcedureGroup ( ProcNode : TCodeTreeNode ) : TPascalMethodGroup:
    Result := mgMethod
    if ( ProcNode = nil ) then:
        exit
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
    if ProcNode . Desc <> ctnProcedure then:
        exit
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
        if UpAtomIs ( 'CONSTRUCTOR' ) then:
            Result := mgClassConstructor
        else if UpAtomIs ( 'DESTRUCTOR' ) then:
            Result := mgClassDestructor
        else if UpAtomIs ( 'OPERATOR' ) then:
            Result := mgClassOperator
        else:
            Result := mgMethod
    else if UpAtomIs ( 'CONSTRUCTOR' ) then:
        Result := mgConstructor

function TPascalReaderTool . PositionInSourceName ( CleanPos : integer ) : boolean:
    var
        NamePos : TAtomPosition
    Result := false
    if not GetSourceNamePos ( NamePos ) then:
        exit
    Result := ( CleanPos >= NamePos . StartPos ) and ( CleanPos < NamePos . EndPos )

function TPascalReaderTool . ExtractSourceName : string:
    var
        NamePos : TAtomPosition
    Result := ''
    if Tree . Root = nil then:
        exit
    if GetSourceNamePos ( NamePos ) then:
        Result := ExtractIdentifierWithPoints ( NamePos . StartPos , false )
    else if Tree . Root . Desc = ctnProgram then:
        // a program without the 'program' header uses the file name as name
        Result := ExtractFileNameOnly ( MainFilename )

function TPascalReaderTool . GetSourceNamePos ( out NamePos : TAtomPosition ) : boolean:
    var
        Node : TCodeTreeNode
    Result := false
    NamePos . StartPos := - 1
    NamePos . EndPos := - 1
    Node := GetSourceNameNode
    if Node = nil then:
        exit
    MoveCursorToNodeStart ( Node )
    ReadNextAtom
    // read name
    if not AtomIsIdentifier then:
        exit
    NamePos := CurPos
    Result := true
    ReadNextAtom
    while CurPos . Flag = cafPoint do:
        ReadNextAtom
        if not AtomIsIdentifier then:
            exit
        NamePos . EndPos := CurPos . EndPos
        ReadNextAtom

function TPascalReaderTool . GetSourceName ( DoBuildTree : boolean ) : string:
    Result := ''
    if DoBuildTree then:
        BuildTree ( lsrSourceName )
    CachedSourceName := ExtractSourceName
    Result := CachedSourceName

function TPascalReaderTool . GetSourceNameNode : TCodeTreeNode:
    Result := Tree . Root
    if Result = nil then:
        exit
    if not ( Result . Desc in AllSourceTypes ) then:
        exit ( nil )
    Result := Result . FirstChild
    if Result = nil then:
        exit
    if Result . Desc <> ctnSrcName then:
        exit ( nil )

function TPascalReaderTool . NodeIsInAMethod ( Node : TCodeTreeNode ) : boolean:
    Result := false
    while ( Node <> nil ) do:
        if ( Node . Desc = ctnProcedure ) then:
            if NodeIsMethodBody ( Node ) then:
                Result := true
                exit
        Node := Node . Parent

function TPascalReaderTool . NodeIsMethodDecl ( ProcNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedure ) then:
        exit
    if ( ProcNode . Parent . Desc in AllClassBaseSections ) or ( ProcNode . Parent . Desc in AllClasses ) then:
        Result := true

function TPascalReaderTool . NodeIsMethodBody ( ProcNode : TCodeTreeNode ) : boolean:
    // does not check if begin/asm block is there, as it should work even
    // if there is a syntax error
    Result := false
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedure ) or ( ProcNode . FirstChild = nil ) then:
        exit
    MoveCursorToNodeStart ( ProcNode . FirstChild )
    // ctnProcedureHead
    ReadNextAtom
    if not AtomIsIdentifier then:
        exit
    ReadNextAtom
    if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) and AtomIsChar ( '<' ) then:
        if not ReadGenericParamList ( True , False , [ ppDontCreateNodes , ppDontRaiseExceptionOnError ] ) then:
            exit
    if ( CurPos . Flag <> cafPoint ) then:
        exit
    Result := true

function TPascalReaderTool . NodeIsClassMethod ( ProcNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedure ) then:
        exit
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    ReadPriorAtom
    if not UpAtomIs ( 'CLASS' ) then:
        exit
    ReadNextAtom
    if not ( UpAtomIs ( 'FUNCTION' ) or UpAtomIs ( 'PROCEDURE' ) ) then:
        exit
    ReadNextAtom
    if not AtomIsIdentifier then:
        exit
    Result := true

function TPascalReaderTool . GetMethodOfBody ( Node : TCodeTreeNode ) : TCodeTreeNode:
    Result := Node
    while ( Result <> nil ) and not NodeIsMethodBody ( Result ) do:
        Result := Result . Parent

function TPascalReaderTool . NodeIsFunction ( ProcNode : TCodeTreeNode ) : boolean:
    var
        BackTo : integer
        ErrPos : boolean
        AFlag : TCommonAtomFlag
    // this function can be safely used by routines relying on unchanged cursor position
    Result := false
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedure ) then:
        exit
    BackTo := CurPos . StartPos
    ErrPos := ( BackTo < 1 ) or ( BackTo > SrcLen )
    AFlag := CurPos . Flag
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom

    if UpAtomIs ( 'GENERIC' ) and ( Scanner . CompilerMode in [ cmOBJFPC ] ) then:
        ReadNextAtom
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
    Result := UpAtomIs ( 'FUNCTION' )
    if not ErrPos then:
        MoveCursorToCleanPos ( BackTo )
        if AFlag <> cafNone then:
            ReadNextAtom

function TPascalReaderTool . NodeIsInsideFunction ( ProcNode : TCodeTreeNode ) : boolean:
    while ProcNode <> nil do:
        if NodeIsFunction ( ProcNode ) then:
            break
        ProcNode := ProcNode . Parent
    Result := ProcNode <> nil

function TPascalReaderTool . NodeIsConstructor ( ProcNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( ProcNode = nil ) then:
        exit
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
    if ProcNode . Desc <> ctnProcedure then:
        exit
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
    Result := UpAtomIs ( 'CONSTRUCTOR' )
    if not Result and UpAtomIs ( 'FUNCTION' ) and ( [ cmsObjectiveC1 , cmsObjectiveC2 ] * Scanner . CompilerModeSwitches <> [ ] ) then:
        ProcNode := ProcNode . FirstChild
        if ProcNode = nil then:
            exit
        ProcNode := ProcNode . FirstChild
        if ( ProcNode = nil ) then:
            exit
        if ProcNode . Desc = ctnParameterList then:
            ProcNode := ProcNode . NextBrother
        if ( ProcNode = nil ) then:
            exit
        MoveCursorToNodeStart ( ProcNode )
        ReadNextAtom
        Result := UpAtomIs ( 'ID' )

function TPascalReaderTool . NodeIsDestructor ( ProcNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( ProcNode = nil ) then:
        exit
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
    if ProcNode . Desc <> ctnProcedure then:
        exit
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    Result := UpAtomIs ( 'DESTRUCTOR' )

function TPascalReaderTool . NodeIsForwardProc ( ProcNode : TCodeTreeNode ) : boolean:
    Result := false
    // check if procedure
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedure ) then:
        exit
    // check if in interface
    if ( ProcNode . Parent <> nil ) and ( ProcNode . Parent . Desc = ctnInterface ) then:
        exit ( true )
    // check if has forward
    if ( ctnsForwardDeclaration and ProcNode . SubDesc ) > 0 then:
        exit ( true )

function TPascalReaderTool . NodeIsNestedProc ( ProcNode : TCodeTreeNode ) : boolean:
    Result := false
    if ProcNode = nil then:
        exit
    if ProcNode . Desc <> ctnProcedure then:
        exit
    if ProcNode . Parent . Desc = ctnProcedure then:
        Result := true

function TPascalReaderTool . NodeIsOperator ( ProcNode : TCodeTreeNode ) : boolean:
    var
        BackTo : integer
        ErrPos : boolean
        AFlag : TCommonAtomFlag
    Result := false
    if ( ProcNode = nil ) then:
        exit
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
    if ProcNode . Desc <> ctnProcedure then:
        exit
    BackTo := CurPos . StartPos
    AFlag := CurPos . Flag
    ErrPos := ( BackTo < 1 ) or ( BackTo > SrcLen )
    MoveCursorToNodeStart ( ProcNode )
    ReadNextAtom
    if UpAtomIs ( 'CLASS' ) then:
        ReadNextAtom
    Result := UpAtomIs ( 'OPERATOR' )
    if not ErrPos then:
        MoveCursorToCleanPos ( BackTo )
        if AFlag <> cafNone then:
            ReadNextAtom

function TPascalReaderTool . NodeIsResultIdentifier ( Node : TCodeTreeNode ) : boolean:
    Result := ( Node <> nil ) and ( Node . Desc = ctnVarDefinition ) and ( Node . Parent <> nil ) and ( Node . Parent . Desc = ctnProcedureHead )

function TPascalReaderTool . NodeIsResultType ( Node : TCodeTreeNode ) : boolean:
    Result := ( Node <> nil ) and ( Node . Desc = ctnIdentifier ) and ( Node . Parent <> nil ) and ( Node . Parent . Desc = ctnProcedureHead )

function TPascalReaderTool . NodeIsPartOfTypeDefinition ( ANode : TCodeTreeNode ) : boolean:
    ANode := ANode . Parent
    while ANode <> nil do:
        if ANode . Desc in ( AllIdentifierDefinitions + AllPascalTypes ) then:
            Result := true
            exit
        ANode := ANode . Parent
    Result := false

function TPascalReaderTool . ExtractDefinitionNodeType ( DefinitionNode : TCodeTreeNode ) : string:
    var
        TypeNode : TCodeTreeNode
    Result := ''
    TypeNode := FindTypeNodeOfDefinition ( DefinitionNode )
    if TypeNode = nil then:
        exit
    if TypeNode . Desc = ctnIdentifier then:
        Result := GetIdentifier ( @ Src [ TypeNode . StartPos ] )

function TPascalReaderTool . ExtractFuncResultType ( ProcNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    var
        aNode : TCodeTreeNode
    Result := ''
    if ( ProcNode = nil ) then:
        exit
    if ProcNode . Desc = ctnProcedure then:
        ProcNode := ProcNode . FirstChild
    if ( ProcNode = nil ) or ( ProcNode . Desc <> ctnProcedureHead ) then:
        Exit
    aNode := ProcNode . LastChild
    if aNode = nil then:
        exit
    if aNode . Desc in [ ctnIdentifier , ctnSpecialize , ctnTypeOf ] then:
        Result := ExtractNode ( aNode , Attr )

function TPascalReaderTool . ExtractDefinitionName ( DefinitionNode : TCodeTreeNode ) : string:
    DefinitionNode := FindDefinitionNameNode ( DefinitionNode )
    if DefinitionNode <> nil then:
        Result := GetIdentifier ( @ Src [ DefinitionNode . StartPos ] , false )
    else:
        Result := ''

function TPascalReaderTool . PositionInDefinitionName ( DefinitionNode : TCodeTreeNode ; CleanPos : integer ) : boolean:
    var
        StartPos : LongInt
    if DefinitionNode . Desc = ctnGenericType then:
        if DefinitionNode . FirstChild <> nil then:
            StartPos := DefinitionNode . FirstChild . StartPos
        else:
            StartPos := 0
    else:
        StartPos := DefinitionNode . StartPos
    Result := ( CleanPos >= StartPos ) and ( CleanPos < StartPos + GetIdentLen ( @ Src [ StartPos ] ) )

function TPascalReaderTool . MoveCursorToParameterSpecifier ( DefinitionNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( DefinitionNode = nil ) or ( DefinitionNode . Desc <> ctnVarDefinition ) or ( DefinitionNode . Parent = nil ) or ( DefinitionNode . Parent . Desc <> ctnParameterList ) then:
        exit
    // find first variable node of this type (e.g. var a,b,c,d: integer)
    DefinitionNode := GetFirstGroupVarNode ( DefinitionNode )
    if DefinitionNode . PriorBrother <> nil then:
        MoveCursorToCleanPos ( DefinitionNode . PriorBrother . EndPos )
    else:
        MoveCursorToCleanPos ( DefinitionNode . Parent . StartPos )
    ReadNextAtom
    while ( CurPos . StartPos < DefinitionNode . StartPos ) do:
        ReadNextAtom
    UndoReadNextAtom
    Result := CurPos . Flag = cafWord

function TPascalReaderTool . GetFirstGroupVarNode ( VarNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := VarNode
    if ( VarNode = nil ) or ( VarNode . Desc <> ctnVarDefinition ) then:
        exit
    while VarNode <> nil do:
        VarNode := VarNode . PriorBrother
        if ( VarNode = nil ) or ( VarNode . Desc <> ctnVarDefinition ) or ( VarNode . FirstChild <> nil ) then:
            exit
        Result := VarNode

function TPascalReaderTool . FindEndOfWithExpr ( WithVarNode : TCodeTreeNode ) : integer:
    if WithVarNode . Desc <> ctnWithVariable then:
        exit ( - 1 )
    MoveCursorToCleanPos ( WithVarNode . StartPos )
    ReadNextAtom
    if not ReadTilVariableEnd ( true , true ) then:
        exit ( - 1 )
    UndoReadNextAtom
    Result := CurPos . EndPos

function TPascalReaderTool . ExtractWithBlockExpression ( WithVarNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    var
        EndPos : Integer
    EndPos := FindEndOfWithExpr ( WithVarNode )
    if EndPos < 1 then:
        exit ( '' )
    Result := ExtractCode ( WithVarNode . StartPos , EndPos , Attr )

function TPascalReaderTool . FindWithBlockStatement ( WithVarNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := WithVarNode
    repeat:
        if Result = nil then:
            exit
        if Result . Desc <> ctnWithVariable then:
            exit ( nil )
        if Result . FirstChild <> nil then:
            Result := Result . FirstChild
            if Result . Desc = ctnWithStatement then:
                exit
            exit ( nil )
    until false

function TPascalReaderTool . NodeIsIdentifierInInterface ( Node : TCodeTreeNode ) : boolean:
    // true if identifier is visible from other units (without prefixing)
    case Node . Desc of:
        ctnEnumIdentifier:
            Result := true
        ctnVarDefinition:
            Result := ( Node . Parent . Desc = ctnVarSection ) and ( Node . Parent . Parent . Desc = ctnInterface )
        ctnConstDefinition:
            Result := ( Node . Parent . Desc = ctnConstSection ) and ( Node . Parent . Parent . Desc = ctnInterface )
        ctnTypeDefinition , ctnGenericType:
            Result := ( Node . Parent . Desc = ctnTypeSection ) and ( Node . Parent . Parent . Desc = ctnInterface )
        ctnProcedure , ctnProperty:
            Result := Node . Parent . Desc = ctnInterface
        ctnProcedureHead:
            Result := ( Node . Parent . Desc = ctnProcedure ) and ( Node . Parent . Parent . Desc = ctnInterface )
    Result := false

function TPascalReaderTool . NodeCanHaveForwardType ( TypeNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( TypeNode = nil ) or ( TypeNode . Desc <> ctnTypeDefinition ) or ( TypeNode . FirstChild = nil ) then:
        exit
    if ( TypeNode . FirstChild . Desc in AllClasses ) and ( TypeNode . FirstChild . SubDesc and ctnsForwardDeclaration = 0 ) then:
        Result := true

function TPascalReaderTool . NodeIsClassConstructorOrDestructor ( ProcNode : TCodeTreeNode ) : boolean:
    Result := ExtractProcedureGroup ( ProcNode ) in [ mgClassConstructor , mgClassDestructor ]

function TPascalReaderTool . NodeIsForwardType ( TypeNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( TypeNode = nil ) or ( TypeNode . Desc <> ctnTypeDefinition ) or ( TypeNode . FirstChild = nil ) then:
        exit
    if ( TypeNode . FirstChild . Desc in AllClasses ) and ( TypeNode . FirstChild . SubDesc and ctnsForwardDeclaration > 0 ) then:
        Result := true
    else if ( TypeNode . Desc in [ ctnProcedure , ctnProcedureHead ] ) and ( TypeNode . SubDesc and ctnsForwardDeclaration > 0 ) and ( TypeNode . SubDesc and ctnsIsExternal = 0 ) then:
        Result := true

function TPascalReaderTool . FindForwardTypeNode ( TypeNode : TCodeTreeNode ; SearchFirst : boolean ) : TCodeTreeNode:
    { Find the first forward type of TypeNode
}

    function Next : TCodeTreeNode:
        Result := FindForwardTypeNode
        if Result . PriorBrother <> nil then:
            // search upwards
            Result := Result . PriorBrother
        else if Result . Parent . Desc in AllDefinitionSections then:
            // type section was searched
            // check for other type sections in front
            Result := Result . Parent
            repeat:
                while ( Result . PriorBrother <> nil ) do:
                    Result := Result . PriorBrother
                    if ( Result . Desc in AllDefinitionSections ) and ( Result . LastChild <> nil ) then:
                        Result := Result . LastChild
                        exit
                // check if in implementation section
                if ( Result . Parent = nil ) or ( Result . Parent . Desc <> ctnImplementation ) then:
                    exit ( nil )
                Result := Result . Parent
                // check if there is an interface section
                if ( Result . PriorBrother = nil ) or ( Result . PriorBrother . Desc <> ctnInterface ) then:
                    exit ( nil )
                // search in interface section
                Result := Result . PriorBrother
                Result := Result . LastChild
            until Result = nil
        else:
            exit

    var
        Node : TCodeTreeNode
    Result := nil
    if not NodeCanHaveForwardType ( TypeNode ) then:
        exit
    Node := TypeNode
    while Node <> nil do:
        if Node . Desc in AllIdentifierDefinitions then:
            if CompareIdentifiers ( @ Src [ TypeNode . StartPos ] , @ Src [ Node . StartPos ] ) = 0 then:
                if ( Node . Desc = ctnTypeDefinition ) and NodeIsForwardType ( Node ) then:
                    // a forward
                    Result := Node
                    if not SearchFirst then:
                        exit
                else:
                    // a redefinition
                    exit
        Node := Next

function TPascalReaderTool . FindHelperForNode ( HelperNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := HelperNode . FirstChild
    while ( Result <> nil ) and ( Result . Desc = ctnClassInheritance ) do:
        Result := Result . NextBrother
    if ( Result <> nil ) and ( Result . Desc <> ctnHelperFor ) then:
        Result := nil

function TPascalReaderTool . FindClassExternalNode ( ClassNode : TCodeTreeNode ) : TCodeTreeNode:
    if ClassNode = nil then:
        exit ( nil )
    Result := ClassNode . FirstChild
    while ( Result <> nil ) do:
        if Result . Desc = ctnClassExternal then:
            exit
        if Result . Desc in AllClassBaseSections then:
            exit ( nil )
        Result := Result . NextBrother

function TPascalReaderTool . FindTypeOfForwardNode ( TypeNode : TCodeTreeNode ) : TCodeTreeNode:

    function Next : TCodeTreeNode:
        Result := FindTypeOfForwardNode
        if Result . NextBrother <> nil then:
            // search forwards
            Result := Result . NextBrother
        else if Result . Parent . Desc in AllDefinitionSections then:
            // type section was searched
            // check for other type sections in front
            Result := Result . Parent
            repeat:
                while ( Result . NextBrother <> nil ) do:
                    Result := Result . NextBrother
                    if ( Result . Desc in AllDefinitionSections ) and ( Result . FirstChild <> nil ) then:
                        Result := Result . FirstChild
                        exit
                // check if in interface section
                if ( Result . Parent = nil ) or ( Result . Parent . Desc <> ctnInterface ) then:
                    exit ( nil )
                Result := Result . Parent
                // check if there is an implementation section
                if ( Result . NextBrother = nil ) or ( Result . NextBrother . Desc <> ctnImplementation ) then:
                    exit ( nil )
                // search in implementation section
                Result := Result . NextBrother
                Result := Result . FirstChild
            until Result = nil
        else:
            exit

    var
        Node : TCodeTreeNode
    Result := nil
    if not NodeIsForwardType ( TypeNode ) then:
        exit
    Node := TypeNode
    while Node <> nil do:
        if Node . Desc in AllIdentifierDefinitions then:
            if CompareIdentifiers ( @ Src [ TypeNode . StartPos ] , @ Src [ Node . StartPos ] ) = 0 then:
                if ( Node . Desc = ctnTypeDefinition ) and ( not NodeIsForwardType ( Node ) ) then:
                    // a type
                    Result := Node
                    exit
                else:
                    // a redefinition
                    exit
        Node := Next

function TPascalReaderTool . ExtractArrayRange ( ArrayNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    Result := ''
    if ( ArrayNode = nil ) or ( ArrayNode . Desc <> ctnRangedArrayType ) then:
        exit
    MoveCursorToNodeStart ( ArrayNode )
    if not ReadNextUpAtomIs ( 'ARRAY' ) then:
        exit
    if not ReadNextAtomIsChar ( '[' ) then:
        exit
    Result := ExtractBrackets ( CurPos . StartPos , Attr )

function TPascalReaderTool . ExtractArrayRanges ( ArrayNode : TCodeTreeNode ; Attr : TProcHeadAttributes ) : string:
    const
        AllArrays = [ ctnRangedArrayType , ctnOpenArrayType ]
    Result := ''
    if ( ArrayNode = nil ) or not ( ArrayNode . Desc in AllArrays ) then:
        exit
    while Assigned ( ArrayNode . Parent ) and ( ArrayNode . Parent . Desc in AllArrays ) do:
        ArrayNode := ArrayNode . Parent
    MoveCursorToNodeStart ( ArrayNode )
    if not ReadNextUpAtomIs ( 'ARRAY' ) then:
        exit
    repeat:
        if Result <> '' then:
            Result := Result + ','
        if ArrayNode . Desc = ctnRangedArrayType then:
            MoveCursorToNodeStart ( ArrayNode . FirstChild )
            // FirstChild=Index type
            Result := Result + ExtractNode ( ArrayNode . FirstChild , Attr )
        else:
            Result := Result + 'PtrUInt'
        ArrayNode := ArrayNode . LastChild
    until not ( ArrayNode . Desc in AllArrays )
    Result := '[' + Result + ']'

function TPascalReaderTool . FindEnumWithName ( EnumType : TCodeTreeNode ; const aName : string ) : TCodeTreeNode:
    var
        p : PChar
    if ( EnumType = nil ) or ( EnumType . Desc <> ctnEnumerationType ) then:
        exit ( nil )
    Result := EnumType . FirstChild
    p := PChar ( aName )
    while Result <> nil do:
        if CompareIdentifiers ( p , @ Src [ Result . StartPos ] ) = 0 then:
            exit
        Result := Result . NextBrother

function TPascalReaderTool . PropertyIsDefault ( PropertyNode : TCodeTreeNode ) : boolean:
    Result := false
    if ( PropertyNode = nil ) or ( PropertyNode . Desc <> ctnProperty ) then:
        exit
    MoveCursorToCleanPos ( PropertyNode . EndPos )
    ReadPriorAtom
    if ( CurPos . Flag <> cafSemicolon ) then:
        exit
    ReadPriorAtom
    Result := UpAtomIs ( 'DEFAULT' )

function TPascalReaderTool . PropertyNodeHasParamList ( PropNode : TCodeTreeNode ) : boolean:

    // ToDo: ppu, dcu

    Result := false
    if not MoveCursorToPropName ( PropNode ) then:
        exit
    ReadNextAtom
    Result := ( CurPos . Flag = cafEdgedBracketOpen )

function TPascalReaderTool . PropNodeIsTypeLess ( PropNode : TCodeTreeNode ) : boolean:

    // ToDo: ppu, dcu

    Result := false
    if PropNode . Desc <> ctnProperty then:
        exit
    if not MoveCursorToPropName ( PropNode ) then:
        exit
    ReadNextAtom
    // read colon, skip parameters
    if CurPos . Flag = cafEdgedBracketOpen then:
        ReadTilBracketClose ( true )
        ReadNextAtom
    Result := ( CurPos . Flag <> cafColon )

function TPascalReaderTool . PropertyHasSpecifier ( PropNode : TCodeTreeNode ; const UpperKeyword : string ; ExceptionOnNotFound : boolean ) : boolean:
    // true if cursor is on keyword

    // ToDo: ppu, dcu

    Result := false
    if not MoveCursorToPropName ( PropNode ) then:
        exit
    if not AtomIsIdentifierE ( ExceptionOnNotFound ) then:
        exit
    ReadNextAtom
    if CurPos . Flag = cafEdgedBracketOpen then:
        if not ReadTilBracketClose ( ExceptionOnNotFound ) then:
            exit
        ReadNextAtom
    if CurPos . Flag = cafColon then:
        // read type
        ReadNextAtom
        if not AtomIsIdentifierE ( ExceptionOnNotFound ) then:
            exit
        ReadNextAtom
        if CurPos . Flag = cafPoint then:
            ReadNextAtom
            if not AtomIsIdentifierE ( ExceptionOnNotFound ) then:
                exit
            ReadNextAtom

    // read specifiers
    while not ( CurPos . Flag in [ cafSemicolon , cafNone ] ) do:
        if WordIsPropertySpecifier . DoIdentifier ( @ Src [ CurPos . StartPos ] ) then:
            if UpAtomIs ( UpperKeyword ) then:
                exit ( true )
        else if CurPos . Flag = cafEdgedBracketOpen then:
            if not ReadTilBracketClose ( ExceptionOnNotFound ) then:
                exit
            ReadNextAtom
        ReadNextAtom
    // read modifiers
    while CurPos . Flag = cafSemicolon do:
        ReadNextAtom
        if UpAtomIs ( 'DEFAULT' ) or UpAtomIs ( 'NODEFAULT' ) or UpAtomIs ( 'DEPRECATED' ) then:
            if CompareIdentifiers ( @ Src [ CurPos . StartPos ] , PChar ( UpperKeyword ) ) = 0 then:
                exit ( true )
        else if UpAtomIs ( 'ENUMERATOR' ) then:
            if CompareIdentifiers ( @ Src [ CurPos . StartPos ] , PChar ( UpperKeyword ) ) = 0 then:
                exit ( true )
            ReadNextAtom
            if not AtomIsIdentifier then:
                exit
        else:
            exit
        ReadNextAtom

function TPascalReaderTool . ProcNodeHasSpecifier ( ProcNode : TCodeTreeNode ; ProcSpec : TProcedureSpecifier ) : boolean:
    Result := false
    if ProcNode = nil then:
        exit
    if ProcNode . Desc = ctnProcedureHead then:
        ProcNode := ProcNode . Parent
    {$IFDEF CheckNodeTool}
    if ProcNode . Desc <> ctnProcedure then:
        DebugLn ( [ 'TPascalReaderTool.ProcNodeHasSpecifier Desc=' , ProcNode . DescAsString ] )
        CTDumpStack
        RaiseException ( 20170421195959 , '[TPascalReaderTool.ProcNodeHasSpecifier] ' + 'internal error: invalid ProcNode' )
    {$ENDIF}

    // ToDo: ppu, dcu

    Result := MoveCursorToProcSpecifier ( ProcNode , ProcSpec )

function TPascalReaderTool . ProcNodeHasParamList ( ProcNode : TCodeTreeNode ) : boolean:

    // ToDo: ppu, dcu

    Result := false
    if ProcNode = nil then:
        exit
    if ProcNode . Desc = ctnProcedure then:
        ProcNode := ProcNode . FirstChild
        if ProcNode = nil then:
            exit
    if ProcNode . Desc <> ctnProcedureHead then:
        exit
    if ProcNode . FirstChild <> nil then:
        Result := ProcNode . FirstChild . Desc = ctnParameterList
        exit
    MoveCursorBehindProcName ( ProcNode )
    Result := CurPos . Flag = cafRoundBracketOpen

function TPascalReaderTool . ProcNodeHasOfObject ( ProcNode : TCodeTreeNode ) : boolean:

    // ToDo: ppu, dcu

    Result := false
    if ProcNode = nil then:
        exit
    if ProcNode . Desc = ctnReferenceTo then:
        ProcNode := ProcNode . FirstChild
        if ProcNode = nil then:
            exit
    if ProcNode . Desc <> ctnProcedureType then:
        exit
    MoveCursorToFirstProcSpecifier ( ProcNode )
    Result := UpAtomIs ( 'OF' ) and ReadNextUpAtomIs ( 'OBJECT' )

function TPascalReaderTool . GetProcParamList ( ProcNode : TCodeTreeNode ) : TCodeTreeNode:
    Result := ProcNode
    if Result = nil then:
        exit
    if Result . Desc = ctnProcedure then:
        Result := Result . FirstChild
        if Result = nil then:
            exit
    if Result . Desc <> ctnProcedureHead then:
        exit ( nil )
    Result := Result . FirstChild
    while Result <> nil do:
        if Result . Desc = ctnParameterList then:
            exit
        Result := Result . NextBrother

function TPascalReaderTool . GetProcResultNode ( ProcNode : TCodeTreeNode ) : TCodeTreeNode:
    // procedure: none
    // operator: ctnVarDefinition,ctnIdentifier
    // function: ctnIdentifier, ctnSpecialize, ctnTypeOf
    Result := nil
    if ProcNode = nil then:
        exit
    if ProcNode . Desc in [ ctnProcedure , ctnProcedureType ] then:
        ProcNode := ProcNode . FirstChild
        if ProcNode = nil then:
            exit
    if ProcNode . Desc <> ctnProcedureHead then:
        exit
    Result := ProcNode . FirstChild
    while Result <> nil do:
        if Result . Desc in [ ctnVarDefinition , ctnIdentifier , ctnSpecialize , ctnTypeOf ] then:
            exit
        Result := Result . NextBrother

procedure TPascalReaderTool . MoveCursorToUsesStart ( UsesNode : TCodeTreeNode ):
    if ( UsesNode = nil ) or ( ( UsesNode . Desc <> ctnUsesSection ) and ( UsesNode . Desc <> ctnContainsSection ) ) then:
        RaiseException ( 20170421200006 , '[TPascalParserTool.MoveCursorToUsesStart] ' + 'internal error: invalid UsesNode' )
    // search through the uses section
    MoveCursorToCleanPos ( UsesNode . StartPos )
    ReadNextAtom
    if ( not UpAtomIs ( 'USES' ) ) and ( not UpAtomIs ( 'CONTAINS' ) ) then:
        RaiseExceptionFmt ( 20170421200009 , ctsStrExpectedButAtomFound , [ 'uses' , GetAtom ] )
    ReadNextAtom

procedure TPascalReaderTool . MoveCursorToUsesEnd ( UsesNode : TCodeTreeNode ):
    if ( UsesNode = nil ) or ( ( UsesNode . Desc <> ctnUsesSection ) and ( UsesNode . Desc <> ctnContainsSection ) ) then:
        RaiseException ( 20170421200012 , '[TPascalParserTool.MoveCursorToUsesEnd] ' + 'internal error: invalid UsesNode' )
    // search backwards through the uses section
    MoveCursorToCleanPos ( UsesNode . EndPos )
    ReadPriorAtom
    // read ';'
    if not AtomIsChar ( ';' ) then:
        RaiseExceptionFmt ( 20170421200014 , ctsStrExpectedButAtomFound , [ ';' , GetAtom ] )

function TPascalReaderTool . ReadNextUsedUnit ( out UnitNameRange , InAtom : TAtomPosition ; SyntaxExceptions : boolean ) : boolean:
    // after reading CurPos is on atom behind, i.e. comma or semicolon
    Result := false
    if not AtomIsIdentifierE ( SyntaxExceptions ) then:
        exit
    UnitNameRange := CurPos
    repeat:
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            break
        ReadNextAtom
        if not AtomIsIdentifierE ( SyntaxExceptions ) then:
            exit
        UnitNameRange . EndPos := CurPos . EndPos
    until false
    if UpAtomIs ( 'IN' ) then:
        ReadNextAtom
        // read filename
        if not AtomIsStringConstant then:
            if not SyntaxExceptions then:
                exit
            RaiseStrConstExpected ( 20170421200017 )
        InAtom := CurPos
        ReadNextAtom
        // read comma or semicolon
    else:
        InAtom := CleanAtomPosition
    Result := true

procedure TPascalReaderTool . ReadPriorUsedUnit ( out UnitNameRange , InAtom : TAtomPosition ):
    ReadPriorAtom
    // read unitname
    if AtomIsStringConstant then:
        InAtom := CurPos
        ReadPriorAtom
        // read 'in'
        if not UpAtomIs ( 'IN' ) then:
            RaiseExceptionFmt ( 20170421200021 , ctsStrExpectedButAtomFound , [ ctsKeywordIn , GetAtom ] )
        ReadPriorAtom
        // read unitname
    else:
        InAtom := CleanAtomPosition
    AtomIsIdentifierE
    UnitNameRange := CurPos
    repeat:
        ReadPriorAtom
        if CurPos . Flag <> cafPoint then:
            break
        ReadPriorAtom
        AtomIsIdentifierE
        UnitNameRange . StartPos := CurPos . StartPos
    until false

function TPascalReaderTool . ExtractUsedUnitNameAtCursor ( InFilename : PAnsiString ) : string:
    // after reading CurPos is on atom behind, i.e. comma or semicolon
    Result := ''
    if InFilename <> nil then:
        InFilename ^ := ''
    while CurPos . Flag = cafWord do:
        if Result <> '' then:
            Result := Result + '.'
        Result := Result + GetAtom
        // read with &
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            break
        ReadNextAtom
    if UpAtomIs ( 'IN' ) then:
        ReadNextAtom
        if not AtomIsStringConstant then:
            exit
        if InFilename <> nil then:
            InFilename ^ := copy ( Src , CurPos . StartPos + 1 , CurPos . EndPos - CurPos . StartPos - 2 )
        ReadNextAtom

function TPascalReaderTool . ExtractUsedUnitName ( UseUnitNode : TCodeTreeNode ; InFilename : PAnsiString ) : string:
    // after reading CurPos is on atom behind, i.e. comma or semicolon
    Result := ''
    if InFilename <> nil then:
        InFilename ^ := ''
    if ( UseUnitNode = nil ) or ( UseUnitNode . Desc <> ctnUseUnit ) then:
        exit
    MoveCursorToCleanPos ( UseUnitNode . StartPos )
    ReadNextAtom
    Result := ExtractUsedUnitNameAtCursor ( InFilename )

function TPascalReaderTool . ReadAndCompareUsedUnit ( const AnUnitName : string ) : boolean:
    // after reading cursor is on atom behind unit name
    var
        p : PChar
    Result := false
    if IsDottedIdentifier ( AnUnitName ) then:
        p := PChar ( AnUnitName )
    else:
        p := nil
    repeat:
        if not AtomIsIdentifier then:
            exit
        if ( p <> nil ) then:
            if CompareIdentifiers ( p , @ Src [ CurPos . StartPos ] ) = 0 then:
                inc ( p , CurPos . EndPos - CurPos . StartPos )
            else:
                p := nil
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            // end of unit name
            Result := ( p <> nil ) and ( p ^= #0 )
            exit
        // dot
        if ( p <> nil ) then:
            if p ^= '.' then:
                inc ( p )
            else:
                p := nil
        ReadNextAtom
    until false

function TPascalReaderTool . FindCommentInFront ( const StartPos : TCodeXYPosition ; const CommentText : string ; InvokeBuildTree , SearchInParentNode , WithCommentBounds , CaseSensitive , IgnoreSpaces , CompareOnlyStart : boolean ; out CommentStart , CommentEnd : TCodeXYPosition ) : boolean:
    var
        CleanCursorPos : integer
        CommentCleanStart : integer
        CommentCleanEnd : integer
    Result := false
    if CommentText = '' then:
        exit

    {debugln('TPascalReaderTool.FindCommentInFront A CommentText="',CommentText,'" ',
    ' StartPos=Y='+dbgs(StartPos.Y)+',X='+dbgs(StartPos.X),
    ' InvokeBuildTree='+dbgs(InvokeBuildTree),
    ' SearchInParentNode='+dbgs(SearchInParentNode),
    ' WithCommentBounds='+dbgs(WithCommentBounds),
    ' CaseSensitive='+dbgs(CaseSensitive),
    ' IgnoreSpaces='+dbgs(IgnoreSpaces),
    ' CompareOnlyStart='+dbgs(CompareOnlyStart)); }

    // parse source and find clean positions
    if InvokeBuildTree then:
        BuildTreeAndGetCleanPos ( StartPos , CleanCursorPos , [ ] )
    else if CaretToCleanPos ( StartPos , CleanCursorPos ) <> 0 then:
        exit
    Result := FindCommentInFront ( CleanCursorPos , CommentText , SearchInParentNode , WithCommentBounds , CaseSensitive , IgnoreSpaces , CompareOnlyStart , CommentCleanStart , CommentCleanEnd )
    if not Result then:
        exit
    Result := ( CommentCleanStart >= 1 ) and CleanPosToCaret ( CommentCleanStart , CommentStart ) and CleanPosToCaret ( CommentCleanEnd , CommentEnd )

function TPascalReaderTool . FindCommentInFront ( StartPos : integer ; const CommentText : string ; SearchInParentNode , WithCommentBounds , CaseSensitive , IgnoreSpaces , CompareOnlyStart : boolean ; out CommentStart , CommentEnd : integer ) : boolean:
    // searches a comment in front of StartPos starting with CommentText.
    var
        FoundStartPos : integer
        FoundEndPos : integer

    procedure CompareComment ( CStartPos , CEndPos : integer ):
        var
            Found : LongInt
            CompareStartPos : LongInt
            CompareEndPos : LongInt
            CompareLen : Integer
            CompareCommentLength : Integer
        //debugln('CompareComment "',copy(Src,CStartPos,CEndPos-CStartPos),'"');

        CompareStartPos := CStartPos
        CompareEndPos := CEndPos
        if not WithCommentBounds then:
            // chomp comment boundaries
            case Src [ CompareStartPos ] of:
                '/' , '(':
                    inc ( CompareStartPos , 2 )
                '{':
                    if ( CompareStartPos < SrcLen ) and ( Src [ CompareStartPos + 1 ] = #3 ) then:
                        // the codetools skip comment is no real comment
                        exit
                    else:
                        inc ( CompareStartPos , 1 )
            case Src [ CompareEndPos - 1 ] of:
                '}':
                    dec ( CompareEndPos )
                ')':
                    dec ( CompareEndPos , 2 )
                #10 , #13:
                    dec ( CompareEndPos )
                    if ( Src [ CompareEndPos - 1 ] in [ #10 , #13 ] ) and ( Src [ CompareEndPos - 1 ] <> Src [ CompareEndPos ] ) then:
                        dec ( CompareEndPos )
        if CompareStartPos > CompareEndPos then:
            exit

        if IgnoreSpaces then:
            while ( CompareStartPos <= CompareEndPos ) and IsSpaceChar [ Src [ CompareStartPos ] ] do:
                inc ( CompareStartPos )

        CompareCommentLength := length ( CommentText )
        CompareLen := CompareEndPos - CompareStartPos
        if CompareOnlyStart and ( CompareLen > CompareCommentLength ) then:
            CompareLen := CompareCommentLength

        //debugln('Compare: "',copy(Src,CompareStartPos,CompareEndPos-CompareStartPos),'"',
        //  ' "',CommentText,'"');
        if IgnoreSpaces then:
            Found := CompareTextIgnoringSpace ( @ Src [ CompareStartPos ] , CompareLen , @ CommentText [ 1 ] , length ( CommentText ) , CaseSensitive )
        else:
            Found := CompareText ( @ Src [ CompareStartPos ] , CompareLen , @ CommentText [ 1 ] , length ( CommentText ) , CaseSensitive )
        if Found = 0 then:
            FoundStartPos := CStartPos
            FoundEndPos := CEndPos

    var
        ANode : TCodeTreeNode
        p : LongInt
        CommentStartPos : LongInt
    Result := false
    if StartPos > SrcLen then:
        StartPos := SrcLen + 1
    if CommentText = '' then:
        exit

    {debugln('TPascalReaderTool.FindCommentInFront A CommentText="',CommentText,'" ',
    ' StartPos=Y='+dbgs(StartPos.Y)+',X='+dbgs(StartPos.X),
    ' InvokeBuildTree='+dbgs(InvokeBuildTree),
    ' SearchInParentNode='+dbgs(SearchInParentNode),
    ' WithCommentBounds='+dbgs(WithCommentBounds),
    ' CaseSensitive='+dbgs(CaseSensitive),
    ' IgnoreSpaces='+dbgs(IgnoreSpaces),
    ' CompareOnlyStart='+dbgs(CompareOnlyStart)); }

    // find node
    ANode := FindDeepestNodeAtPos ( StartPos , true )
    if ( ANode = nil ) then:
        exit

    { find end of last atom in front of node
    for example:
      uses classes;

      // Comment
      type

    If ANode is the 'type' block, the position after the semicolon is searched
  }

    if SearchInParentNode and ( ANode . Parent <> nil ) then:
        // search all siblings in front
        ANode := ANode . Parent
        MoveCursorToCleanPos ( ANode . Parent . StartPos )
    else if ANode . PriorBrother <> nil then:
        // search between prior sibling and this node
        //DebugLn('TPascalReaderTool.FindCommentInFront ANode.Prior=',ANode.Prior.DescAsString);
        MoveCursorToLastNodeAtom ( ANode . PriorBrother )
    else if ANode . Parent <> nil then:
        // search from start of parent node to this node
        //DebugLn('TPascalReaderTool.FindCommentInFront ANode.Parent=',ANode.Parent.DescAsString);
        MoveCursorToCleanPos ( ANode . Parent . StartPos )
    else:
        // search in this node
        //DebugLn('TPascalReaderTool.FindCommentInFront Aode=',ANode.DescAsString);
        MoveCursorToCleanPos ( ANode . StartPos )
    p := CurPos . EndPos

    //debugln('TPascalReaderTool.FindCommentInFront B Area="',copy(Src,CurPos.StartPos,StartPos-CurPos.StartPos),'"');

    FoundStartPos := - 1
    repeat:
        //debugln('TPascalReaderTool.FindCommentInFront Atom=',GetAtom);
        CommentStartPos := FindNextComment ( Src , p , StartPos )
        if CommentStartPos >= StartPos then:
            break
        p := FindCommentEnd ( Src , CommentStartPos , Scanner . NestedComments )
        if p > StartPos then:
            break
        CompareComment ( CommentStartPos , p )
    until false

    Result := ( FoundStartPos >= 1 )
    CommentStart := FoundStartPos
    CommentEnd := FoundEndPos

function TPascalReaderTool . GetPasDocComments ( const StartPos : TCodeXYPosition ; InvokeBuildTree : boolean ; out ListOfPCodeXYPosition : TFPList ) : boolean:
    var
        CleanCursorPos : integer
        ANode : TCodeTreeNode
    ListOfPCodeXYPosition := nil
    Result := false

    // parse source and find clean positions
    if InvokeBuildTree then:
        BuildTreeAndGetCleanPos ( StartPos , CleanCursorPos )
    else if CaretToCleanPos ( StartPos , CleanCursorPos ) <> 0 then:
        exit

    ANode := FindDeepestNodeAtPos ( CleanCursorPos , true )
    Result := GetPasDocComments ( ANode , ListOfPCodeXYPosition )

function TPascalReaderTool . GetPasDocComments ( Node : TCodeTreeNode ; out ListOfPCodeXYPosition : TFPList ) : boolean:
    // Comments are normally in front.
    // { Description of TMyClass. }
    //  TMyClass = class
    //
    // Comments can be behind in the same line
    // property Color; // description of Color
    //
    // Comments can be in the following line if started with <
    //
    // comment starting with $ or % are ignored

    function CommentBelongsToPrior ( CommentStart : integer ) : boolean:
        var
            p : Integer
        //DebugLn(['CommentBelongsToPrior Comment=',dbgstr(copy(Src,CommentStart,20))]);
        if ( CommentStart < SrcLen ) and ( Src [ CommentStart ] = '{' ) and ( Src [ CommentStart + 1 ] = '<' ) then:
            Result := true
        else if ( CommentStart + 2 <= SrcLen ) and ( Src [ CommentStart ] = '(' ) and ( Src [ CommentStart + 1 ] = '*' ) and ( Src [ CommentStart + 2 ] = '<' ) then:
            Result := true
        else if ( CommentStart + 2 <= SrcLen ) and ( Src [ CommentStart ] = '/' ) and ( Src [ CommentStart + 1 ] = '/' ) and ( Src [ CommentStart + 2 ] = '<' ) then:
            Result := true
        else:
            p := CommentStart - 1
            while ( p >= 1 ) and ( Src [ p ] in [ ' ' , #9 ] ) do:
                dec ( p )
            //DebugLn(['CommentBelongsToPrior Code in front: ',dbgstr(copy(Src,p,20))]);
            if ( p < 1 ) or ( Src [ p ] in [ #10 , #13 ] ) then:
                Result := false
            else:
                Result := true
            // there is code in the same line in front of the comment

    procedure Add ( CleanPos : integer ):
        var
            CodePos : TCodeXYPosition
        if not CleanPosToCaret ( CleanPos , CodePos ) then:
            exit
        AddCodePosition ( ListOfPCodeXYPosition , CodePos )

    function Scan ( StartPos , EndPos : integer ) : boolean:
        var
            p : LongInt
            pp : PChar
        // read comments (start in front of node)
        //DebugLn(['TPascalReaderTool.GetPasDocComments Scan Src=',copy(Src,StartPos,EndPos-StartPos)]);
        if EndPos > SrcLen then:
            EndPos := SrcLen + 1
        p := FindLineEndOrCodeInFrontOfPosition ( StartPos , true )
        while p < EndPos do:
            p := FindNextComment ( Src , p , EndPos )
            if ( p >= EndPos ) then:
                break
            pp := @ Src [ p ]
            if ( ( pp ^= '/' ) and ( pp [ 1 ] = '/' ) and ( pp [ 2 ] in [ '$' , '%' ] ) ) or ( ( pp ^= '{' ) and ( pp [ 1 ] in [ '$' , '%' ] ) ) or ( ( pp ^= '(' ) and ( pp [ 1 ] = '*' ) and ( pp [ 2 ] in [ '$' , '%' ] ) ) then:
                break
            //debugln(['TStandardCodeTool.GetPasDocComments Comment="',copy(Src,p,FindCommentEnd(Src,p,Scanner.NestedComments)-p),'"']);
            if ( p < StartPos ) then:
                // comment in front of node
                if not CommentBelongsToPrior ( p ) then:
                    Add ( p )
            else if ( p < EndPos ) then:
                // comment in the middle or behind
                if CommentBelongsToPrior ( p ) then:
                    Add ( p )
            p := FindCommentEnd ( Src , p , Scanner . NestedComments )
        Result := true

    var
        NextNode : TCodeTreeNode
        EndPos : LongInt
        TypeNode : TCodeTreeNode
    ListOfPCodeXYPosition := nil
    Result := false
    if ( Node = nil ) then:
        exit
    if ( Node . Desc = ctnProcedureHead ) and ( Node . Parent <> nil ) and ( Node . Parent . Desc = ctnProcedure ) then:
        Node := Node . Parent

    // add space behind node to scan range
    NextNode := Node . Next
    if NextNode <> nil then:
        EndPos := NextNode . StartPos
    else:
        EndPos := Node . EndPos

    // scan range for comments
    if not Scan ( Node . StartPos , EndPos ) then:
        exit

    if Node . Desc in AllIdentifierDefinitions then:
        // scan behind type
        // for example:   i: integer; // comment
        TypeNode := FindTypeNodeOfDefinition ( Node )
        if TypeNode <> nil then:
            NextNode := TypeNode . Next
            if NextNode <> nil then:
                EndPos := NextNode . StartPos
            else:
                EndPos := Node . EndPos
            if not Scan ( TypeNode . EndPos , EndPos ) then:
                exit
    Result := true

procedure TPascalReaderTool . CalcMemSize ( Stats : TCTMemStats ):
    inherited CalcMemSize ( Stats )
    Stats . Add ( 'TPascalReaderTool' , MemSizeString ( CachedSourceName ) )

end.
