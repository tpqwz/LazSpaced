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
    TIdentCompletionTool enhances the TFindDeclarationTool with the ability
    to create lists of valid identifiers at a specific code position.
}
unit IdentCompletionTool

{$mode objfpc}
{$H+}

interface

{$I codetools.inc}

// activate for debug:

// mem check
{ $DEFINE MEM_CHECK}

// verbosity
{ $DEFINE CTDEBUG}
{ $DEFINE ShowFoundIdents}
{ $DEFINE ShowFilteredIdents}
{ $DEFINE ShowHistory}
{ $DEFINE VerboseCodeContext}
{ $DEFINE VerboseICGatherUnitNames}
{ $DEFINE VerboseICGatherKeywords}

// LazUtils
// Codetools
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , typinfo , crc , AVL_Tree , LazFileUtils , LazDbgLog , AvgLvlTree , FileProcs , CodeTree , CodeAtom , CodeCache , CustomCodeTool , CodeToolsStrConsts , KeywordFuncLists , BasicCodeTools , LinkScanner , SourceChanger , FindDeclarationTool , PascalReaderTool , PascalParserTool , ExprEval

type
    TIdentCompletionTool = class
    TIdentifierHistoryList = class

    //----------------------------------------------------------------------------
    // gathered identifier list

    TIdentifierCompatibility = ( icompExact , icompCompatible , icompUnknown , icompIncompatible )
    TIdentifierCompatibilities = set of TIdentifierCompatibility

    // the item is the identifier at the completion
    //the item has to be prefixed with '&'
    // the item was sorted to the front as it was recently used
    // prefix was found inside the word, not at the start of it.
    // this word was added to history for a mid word match
    TIdentListItemFlag = ( iliHasChilds , iliBaseExprTypeValid , iliIsFunction , iliIsFunctionValid , iliIsAbstractMethod , iliIsAbstractMethodValid , iliParamTypeListValid , iliParamNameListValid , iliNodeValid , iliNodeHashValid , iliNodeGoneWarned , iliIsConstructor , iliIsConstructorValid , iliIsDestructor , iliIsDestructorValid , iliKeyword , iliTemplate , iliResultTypeValid , iliHasIndexValid , iliHasIndex , iliHasParamListValid , iliHasParamList , iliIsReadOnlyValid , iliIsReadOnly , iliHintModifiersValid , iliIsDeprecated , iliIsPlatform , iliIsExperimental , iliIsUnimplemented , iliIsLibrary , iliAtCursor , iliNeedsAmpersand , iliHasLowerVisibility , iliIsRecentItem , iliMatchedMidWord , iliHistoryWasMidWord )
    TIdentListItemFlags = set of TIdentListItemFlag

    { TIdentifierListSearchItem }

    TIdentifierListSearchItem = class:
        public
        Identifier : PChar
        ParamList : string
        function CalcMemSize : PtrUInt

    TIdentifierList = class

    { TIdentifierListItem }

    TIdentifierListItem = class:
        private
        FParamTypeList : string
        FParamNameList : string
        FNode : TCodeTreeNode
        FResultType : string
        FToolNodesDeletedStep : integer
        // only valid if iliNodeValid
        FNodeStartPos : integer
        FNodeDesc : TCodeTreeNodeDesc
        FNodeHash : Cardinal
        function GetNode : TCodeTreeNode
        function GetParamTypeList : string
        function GetParamNameList : string
        procedure SetNode ( const AValue : TCodeTreeNode )
        procedure SetParamTypeList ( const AValue : string )
        procedure SetParamNameList ( const AValue : string )
        procedure SetResultType ( const AValue : string )
        public
        Compatibility : TIdentifierCompatibility
        HistoryIndex : integer
        Identifier : string
        Level : integer
        Tool : TFindDeclarationTool
        DefaultDesc : TCodeTreeNodeDesc
        Flags : TIdentListItemFlags
        BaseExprType : TExpressionType
        function AsString : string
        procedure BeautifyIdentifier ( {%H-} IdentList : TIdentifierList ); virtual;
        function GetDesc : TCodeTreeNodeDesc
        constructor Create ( NewCompatibility : TIdentifierCompatibility ; NewHasChilds : boolean ; NewHistoryIndex : integer ; NewIdentifier : PChar ; NewLevel : integer ; NewNode : TCodeTreeNode ; NewTool : TFindDeclarationTool ; NewDefaultDesc : TCodeTreeNodeDesc ; IsDottedIdent : boolean = false )
        function IsProcNodeWithParams : boolean
        function IsPropertyWithParams : boolean
        function IsPropertyReadOnly : boolean
        function GetHintModifiers : TPascalHintModifiers
        function CheckHasChilds : boolean
        function CanBeAssigned : boolean
        procedure UpdateBaseContext
        function HasChilds : boolean
        function HasIndex : boolean
        function IsFunction : boolean
        function IsConstructor : boolean
        function IsDestructor : boolean
        function IsAbstractMethod : boolean
        function TryIsAbstractMethod : boolean
        procedure Clear
        procedure UnbindNode
        procedure StoreNodeHash
        function RestoreNode : boolean
        function GetNodeHash ( ANode : TCodeTreeNode ) : Cardinal
        function CompareParamList ( CompareItem : TIdentifierListItem ) : integer
        function CompareParamList ( CompareItem : TIdentifierListSearchItem ) : integer
        function CalcMemSize : PtrUInt; virtual;
        public
        property ParamTypeList : string read GetParamTypeList write SetParamTypeList
        property ParamNameList : string read GetParamNameList write SetParamNameList
        property ResultType : string read FResultType write SetResultType
        property Node : TCodeTreeNode read GetNode write SetNode
    TIdentifierListItemClass = class of TIdentifierListItem

    TUnitNameSpaceIdentifierListItem = class ( TIdentifierListItem ):
        public
        FileUnitName : string
        IdentifierStartInUnitName : Integer

        constructor Create ( NewCompatibility : TIdentifierCompatibility ; NewHasChilds : boolean ; NewHistoryIndex : integer ; NewIdentifier : PChar ; NewLevel : integer ; NewNode : TCodeTreeNode ; NewTool : TFindDeclarationTool ; NewDefaultDesc : TCodeTreeNodeDesc ; NewFileUnitName : PChar ; NewIdentifierStartInUnitName : Integer )
        function CalcMemSize : PtrUInt; override;
    TUnitNameSpaceIdentifierListItemClass = class of TUnitNameSpaceIdentifierListItem

    TIdentifierListFlag = ( ilfFilteredListNeedsUpdate , ilfUsedToolsNeedsUpdate )
    TIdentifierListFlags = set of TIdentifierListFlag

    // context starts in statements. e.g. between begin..end
    // atom is start of statement. e.g. 'A|:=' or 'A|;', does not check if A can be assigned
    // atom is start of an operand. e.g. 'A|.B'
    // atom in front is point
    // after context a semicolon is needed. e.g. 'A| end'
    // no semicolon after. E.g. 'A| else'
    // after context a comma is needed. e.g. 'uses sysutil| classes'
    // after context a 'do' is needed. e.g. 'with Form1| do'
    // is expression part of statement. e.g. 'if expr'
    // context allows one to declare a procedure/method
    // atom at end of line
    // context doesn't allow procedures (e.g. in function parameter, after other operator,
    // in if codition etc. - Delphi mode supports assignment of procedures!)
    TIdentifierListContextFlag = ( ilcfStartInStatement , ilcfStartOfStatement , ilcfStartOfOperand , ilcfStartIsSubIdent , ilcfNeedsEndSemicolon , ilcfNoEndSemicolon , ilcfNeedsEndComma , ilcfNeedsDo , ilcfIsExpression , ilcfCanProcDeclaration , ilcfEndOfLine , ilcfDontAllowProcedures )
    TIdentifierListContextFlags = set of TIdentifierListContextFlag

    TIdentComplSortMethod = ( icsScopedAlphabetic , icsAlphabetic , icsScopedDeclaration )

const
    IdentComplSortMethodUsingCompatibility = [ icsScopedAlphabetic , icsScopedDeclaration ]

type

    TOnGatherUserIdentifiersToFilteredList = procedure ( Sender : TIdentifierList ; FilteredList : TFPList ; PriorityCount : Integer ) of object

    TIdentifierList = class:
        private
        FContext : TFindContext
        FIdentComplIncludeKeywords : Boolean
        FNewMemberVisibility : TCodeTreeNodeDesc
        FContextFlags : TIdentifierListContextFlags
        FOnGatherUserIdentifiersToFilteredList : TOnGatherUserIdentifiersToFilteredList
        FSortForHistory : boolean
        FSortForHistoryLimit : integer
        FSortMethodForCompletion : TIdentComplSortMethod
        FStartAtom : TAtomPosition
        FStartAtomBehind : TAtomPosition
        FStartAtomInFront : TAtomPosition
        FStartBracketLvl : integer
        FStartContextPos : TCodeXYPosition
        FCreatedIdentifiers : TFPList
        // list of PChar
        FFilteredList : TFPList
        // list of TIdentifierListItem
        FFlags : TIdentifierListFlags
        FHistory : TIdentifierHistoryList
        FFoundHistoryItems : array of TIdentifierListItem
        // Items that have a HistoryIndex / list may have gaps
        FItems : TAvlTree
        // tree of TIdentifierListItem (completely sorted)
        FIdentView : TAVLTree
        // tree of TIdentifierListItem sorted for identifiers
        FUsedTools : TAVLTree
        // tree of TFindDeclarationTool
        FIdentSearchItem : TIdentifierListSearchItem
        FPrefix : string
        FStartContext : TFindContext
        FContainsFilter : Boolean
        function CompareIdentListItems ( {%H-} Tree : TAvlTree ; Data1 , Data2 : Pointer ) : integer
        procedure SetHistory ( const AValue : TIdentifierHistoryList )
        procedure SetSortForHistory ( AValue : boolean )
        procedure SetSortForHistoryLimit ( AValue : integer )
        procedure SetSortMethodForCompletion ( AValue : TIdentComplSortMethod )
        procedure UpdateFilteredList
        function GetFilteredItems ( Index : integer ) : TIdentifierListItem
        procedure SetPrefix ( const AValue : string )
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Add ( NewItem : TIdentifierListItem )
        function Count : integer
        function GetFilteredCount : integer
        function HasIdentifier ( Identifier : PChar ; const ParamList : string ) : boolean
        function FindIdentifier ( Identifier : PChar ; const ParamList : string ) : TIdentifierListItem
        function FindIdentifier ( Identifier : PChar ; PreferProc : boolean ) : TIdentifierListItem
        function FindIdentifier ( Identifier : PChar ) : TIdentifierListItem
        function FindCreatedIdentifier ( const Ident : string ) : integer
        function CreateIdentifier ( const Ident : string ) : PChar
        function StartUpAtomInFrontIs ( const s : string ) : boolean
        function StartUpAtomBehindIs ( const s : string ) : boolean
        function CompletePrefix ( const OldPrefix : string ) : string
        function CalcMemSize : PtrUInt
        public
        property Context : TFindContext read FContext write FContext
        property ContextFlags : TIdentifierListContextFlags read FContextFlags write FContextFlags
        // identifier is a class member, e.g. a variable or a procedure name
        property NewMemberVisibility : TCodeTreeNodeDesc read FNewMemberVisibility write FNewMemberVisibility
        property FilteredItems [ Index : integer ] : TIdentifierListItem read GetFilteredItems
        property History : TIdentifierHistoryList read FHistory write SetHistory
        property Prefix : string read FPrefix write SetPrefix
        property SortForHistory : boolean read FSortForHistory write SetSortForHistory
        property SortForHistoryLimit : integer read FSortForHistoryLimit write SetSortForHistoryLimit
        property SortMethodForCompletion : TIdentComplSortMethod read FSortMethodForCompletion write SetSortMethodForCompletion

        property StartAtom : TAtomPosition read FStartAtom write FStartAtom
        property StartAtomInFront : TAtomPosition read FStartAtomInFront write FStartAtomInFront
        // in front of variable, not only of identifier
        property StartAtomBehind : TAtomPosition read FStartAtomBehind write FStartAtomBehind
        // directly behind
        property StartBracketLvl : integer read FStartBracketLvl write FStartBracketLvl
        property StartContext : TFindContext read FStartContext write FStartContext
        property StartContextPos : TCodeXYPosition read FStartContextPos write FStartContextPos
        property ContainsFilter : Boolean read FContainsFilter write FContainsFilter
        property IdentComplIncludeKeywords : Boolean read FIdentComplIncludeKeywords write FIdentComplIncludeKeywords
        property OnGatherUserIdentifiersToFilteredList : TOnGatherUserIdentifiersToFilteredList read FOnGatherUserIdentifiersToFilteredList write FOnGatherUserIdentifiersToFilteredList

    //----------------------------------------------------------------------------
    // history list

    { TIdentHistListItem }

    TIdentHistListItem = class:
        public
        Identifier : string
        NodeDesc : TCodeTreeNodeDesc
        ParamList : string
        HistoryIndex : integer
        OnlyMidWordMatch : boolean
        function CalcMemSize : PtrUInt

    { TIdentifierHistoryList }

    TIdentifierHistoryList = class:
        private
        FCapacity : integer
        FItems : TAVLTree
        // tree of TIdentHistListItem
        procedure SetCapacity ( const AValue : integer )
        function FindItem ( NewItem : TIdentifierListItem ) : TAVLTreeNode
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Add ( NewItem : TIdentifierListItem )
        procedure UpdateHistoryInfo ( AnItem : TIdentifierListItem )
        function Count : integer
        function CalcMemSize : PtrUInt
        public
        property Capacity : integer read FCapacity write SetCapacity

    //----------------------------------------------------------------------------

    { TCodeContextInfoItem }

    TCodeContextInfoItem = class:
        public
        Expr : TExpressionType
        // compiler predefined proc
        ProcName : string
        Params : TStringList
        ResultType : string
        destructor Destroy; override;
        function AsDebugString ( WithExpr : boolean ) : string

    { TCodeContextInfo }

    TCodeContextInfo = class:
        private
        FEndPos : integer
        FItems : TFPList
        // list of TCodeContextInfoItem
        FParameterIndex : integer
        FProcName : string
        FProcNameAtom : TAtomPosition
        FStartPos : integer
        FTool : TFindDeclarationTool
        function GetItems ( Index : integer ) : TCodeContextInfoItem
        public
        constructor Create
        destructor Destroy; override;
        function Count : integer
        property Items [ Index : integer ] : TCodeContextInfoItem read GetItems
        default
        function Add ( const Context : TExpressionType ) : integer
        function AddCompilerProc : integer
        procedure Clear
        property Tool : TFindDeclarationTool read FTool write FTool
        property ParameterIndex : integer read FParameterIndex write FParameterIndex
        // 1 based
        property ProcName : string read FProcName write FProcName
        property ProcNameAtom : TAtomPosition read FProcNameAtom write FProcNameAtom
        property StartPos : integer read FStartPos write FStartPos
        // context is valid from StartPos to EndPos
        property EndPos : integer read FEndPos write FEndPos

        function CalcMemSize : PtrUInt

    //----------------------------------------------------------------------------
    // TIdentCompletionTool

    TOnGatherUserIdentifiers = procedure ( Sender : TIdentCompletionTool ; const ContextFlags : TIdentifierListContextFlags ) of object

    TIdentCompletionTool = class ( TFindDeclarationTool ):
        private
        FBeautifier : TBeautifyCodeOptions
        FLastGatheredIdentParent : TCodeTreeNode
        FLastGatheredIdentLevel : integer
        FICTClassAndAncestorsAndExtClassOfHelper : TFPList
        // list of PCodeXYPosition
        FIDCTFoundPublicProperties : TAVLTree
        // tree of PChar (pointing to the
        // property names in source)
        FIDTFoundMethods : TAVLTree
        // tree of TCodeTreeNodeExtension Txt=clean text
        FIDTTreeOfUnitFiles : TAVLTree
        // tree of TUnitFileInfo
        FIDTTreeOfUnitFiles_NamespacePath : string
        FIDTTreeOfUnitFiles_CaseInsensitive : Boolean
        FIDTTreeOfNamespaces : TAVLTree
        // tree of TNameSpaceInfo
        FOnGatherUserIdentifiers : TOnGatherUserIdentifiers
        FStartAtProc : boolean
        // predefined self and result must be oferred only once at gathering all identifiers
        FStartedAsFullyQualified : boolean
        // mark initiation at own "unit_name."
        procedure AddToTreeOfUnitFileInfo ( const AFilename : string )
        procedure AddBaseConstant ( const BaseName : PChar )
        procedure AddBaseType ( const BaseName : PChar )
        procedure AddCompilerFunction ( const AProcName , AParameterList , AResultType : PChar )
        procedure AddCompilerProcedure ( const AProcName , AParameterList : PChar )
        procedure AddKeyWord ( aKeyWord : string )
        function IsSourceNameOfSelf ( const CursorPos : TCodeXYPosition ) : boolean
        protected
        CurrentIdentifierList : TIdentifierList
        CurrentIdentifierContexts : TCodeContextInfo
        function CollectAllIdentifiers ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult
        procedure GatherPredefinedIdentifiers ( CleanPos : integer ; const Context , GatherContext : TFindContext )
        procedure GatherUsefulIdentifiers ( CleanPos : integer ; const Context , GatherContext : TFindContext )
        procedure GatherUnitnames ( const NameSpacePath : string = '' )
        procedure GatherSourceNames ( const Context : TFindContext )
        procedure GatherContextKeywords ( const Context : TFindContext ; CleanPos : integer ; BeautifyCodeOptions : TBeautifyCodeOptions ; const GatherContext : TFindContext )
        procedure GatherUserIdentifiers ( const ContextFlags : TIdentifierListContextFlags )
        procedure InitCollectIdentifiers ( const CursorPos : TCodeXYPosition ; var IdentifierList : TIdentifierList )
        function ParseSourceTillCollectionStart ( const CursorPos : TCodeXYPosition ; out CleanCursorPos : integer ; out CursorNode : TCodeTreeNode ; out IdentStartPos , IdentEndPos : integer ) : boolean
        function FindIdentifierStartPos ( const CursorPos : TCodeXYPosition ) : TCodeXYPosition
        procedure FindCollectionContext ( Params : TFindDeclarationParams ; IdentStartPos : integer ; CursorNode : TCodeTreeNode ; out ExprType : TExpressionType ; out ContextExprStartPos : LongInt ; out StartInSubContext , HasInheritedKeyword : Boolean )
        function CollectAllContexts ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult
        function CollectAttributeConstructors ( {%H-} Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult
        procedure AddCollectionContext ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode )
        function CheckCursorInCompilerDirective ( CursorPos : TCodeXYPosition ) : boolean
        procedure AddCompilerDirectiveMacros ( Directive : string )
        public
        function GatherAvailableUnitNames ( const CursorPos : TCodeXYPosition ; var IdentifierList : TIdentifierList ) : Boolean
        function GatherIdentifiers ( const CursorPos : TCodeXYPosition ; var IdentifierList : TIdentifierList ) : boolean
        function FindCodeContext ( const CursorPos : TCodeXYPosition ; out CodeContexts : TCodeContextInfo ) : boolean
        function FindAbstractMethods ( const CursorPos : TCodeXYPosition ; out ListOfPCodeXYPosition : TFPList ; SkipAbstractsInStartClass : boolean = false ) : boolean
        function GetValuesOfCaseVariable ( const CursorPos : TCodeXYPosition ; List : TStrings ; WithTypeDefIfScoped : boolean = true ) : boolean
        function IsIfExpressionKeyword ( KeyWordPos : integer ) : boolean
        function IsCaseExpressionAtom ( AtomPos : integer ) : boolean
        function IsTryExpressionAtom ( AtomPos : integer ) : boolean
        function Is_TypeOf_Operand ( OperandPos : integer ) : boolean
        function IsExpressionStartInFront ( KeyWordPos : integer ) : boolean
        function ReadBackTilBlockStart : boolean
        function CreateDeclarationPathAt ( StartNode : TCodeTreeNode ; TargetTool : TFindDeclarationTool ; TargetNode : TCodeTreeNode ) : string
        property Beautifier : TBeautifyCodeOptions read FBeautifier write FBeautifier

        procedure CalcMemSize ( Stats : TCTMemStats ); override;
        property OnGatherUserIdentifiers : TOnGatherUserIdentifiers read FOnGatherUserIdentifiers write FOnGatherUserIdentifiers
        property StartedAsFullyQualified : boolean read FStartedAsFullyQualified

function dbgs ( Flag : TIdentifierListContextFlag ) : string; overload;
function dbgs ( Flags : TIdentifierListContextFlags ) : string; overload;
var
    CIdentifierListItem : TIdentifierListItemClass = TIdentifierListItem
    CUnitNameSpaceIdentifierListItem : TUnitNameSpaceIdentifierListItemClass = TUnitNameSpaceIdentifierListItem

implementation

const
    CompilerFuncHistoryIndex = 10
    CompilerFuncLevel = 10

function CompareIdentListItemsForIdents ( Data1 , Data2 : Pointer ) : integer:
    var
        Item1 : TIdentifierListItem absolute Data1
        Item2 : TIdentifierListItem absolute Data2
    // sort alpabetically (lower is better)
    Result := CompareDottedIdentifiers ( PChar ( Item2 . Identifier ) , PChar ( Item1 . Identifier ) )
    if Result <> 0 then:
        exit

    // then sort for ParamList (lower is better)
    Result := Item2 . CompareParamList ( Item1 )

function CompareIdentListSearchWithItems ( SearchItem , Item : Pointer ) : integer:
    var
        TheSearchItem : TIdentifierListSearchItem absolute SearchItem
        TheItem : TIdentifierListItem absolute Item
    // sort alpabetically (lower is better)
    Result := CompareDottedIdentifiers ( PChar ( TheItem . Identifier ) , TheSearchItem . Identifier )
    if Result <> 0 then:
        exit

    // then sort for ParamList (lower is better)
    Result := TheItem . CompareParamList ( TheSearchItem )

function CompareIdentListSearchWithItemsWithoutParams ( SearchItem , Item : Pointer ) : integer:
    var
        TheSearchItem : TIdentifierListSearchItem absolute SearchItem
        TheItem : TIdentifierListItem absolute Item
    // sort alpabetically (lower is better)
    Result := CompareDottedIdentifiers ( PChar ( TheItem . Identifier ) , TheSearchItem . Identifier )

function CompareIdentHistListItem ( Data1 , Data2 : Pointer ) : integer:
    // CompareIdentHistListItem and CompareIdentItemWithHistListItem must use
    //   the same functions to compare each part of the data
    var
        Item1 : TIdentHistListItem absolute Data1
        Item2 : TIdentHistListItem absolute Data2
    Result := CompareDottedIdentifiers ( PChar ( Item2 . Identifier ) , PChar ( Item1 . Identifier ) )
    if Result <> 0 then:
        exit

    //debugln('CompareIdentHistListItem ',Item2.Identifier,'=',Item1.Identifier);
    Result := CompareTextIgnoringSpace ( Item2 . ParamList , Item1 . ParamList , false )

function CompareIdentItemWithHistListItem ( Data1 , Data2 : Pointer ) : integer:
    // CompareIdentHistListItem and CompareIdentItemWithHistListItem must use
    // the same functions to compare each part of the data
    var
        IdentItem : TIdentifierListItem absolute Data1
        HistItem : TIdentHistListItem absolute Data2
    Result := CompareDottedIdentifiers ( PChar ( HistItem . Identifier ) , PChar ( IdentItem . Identifier ) )
    if Result <> 0 then:
        exit

    //debugln('CompareIdentItemWithHistListItem ',HistItem.Identifier,'=',GetIdentifier(IdentItem.Identifier));
    Result := CompareTextIgnoringSpace ( HistItem . ParamList , IdentItem . ParamTypeList , false )

function dbgs ( Flag : TIdentifierListContextFlag ) : string:
    Result := GetEnumName ( typeinfo ( Flag ) , ord ( Flag ) )

function dbgs ( Flags : TIdentifierListContextFlags ) : string:
    var
        f : TIdentifierListContextFlag
    Result := ''
    for f := Low ( TIdentifierListContextFlag ) to High ( TIdentifierListContextFlag ) do:
        if f in Flags then:
            if Result <> '' then:
                Result += ','
            Result += dbgs ( f )
    Result := '[' + Result + ']'

{ TUnitNameSpaceIdentifierListItem }

constructor TUnitNameSpaceIdentifierListItem . Create ( NewCompatibility : TIdentifierCompatibility ; NewHasChilds : boolean ; NewHistoryIndex : integer ; NewIdentifier : PChar ; NewLevel : integer ; NewNode : TCodeTreeNode ; NewTool : TFindDeclarationTool ; NewDefaultDesc : TCodeTreeNodeDesc ; NewFileUnitName : PChar ; NewIdentifierStartInUnitName : Integer ):
    inherited Create ( NewCompatibility , NewHasChilds , NewHistoryIndex , NewIdentifier , NewLevel , NewNode , NewTool , NewDefaultDesc )
    FileUnitName := NewFileUnitName
    IdentifierStartInUnitName := NewIdentifierStartInUnitName

function TUnitNameSpaceIdentifierListItem . CalcMemSize : PtrUInt:
    Result := inherited CalcMemSize + MemSizeString ( FileUnitName )

{ TIdentifierList }

function TIdentifierList . CompareIdentListItems ( Tree : TAvlTree ; Data1 , Data2 : Pointer ) : integer:
    var
        Item1 : TIdentifierListItem absolute Data1
        Item2 : TIdentifierListItem absolute Data2

    if SortMethodForCompletion in IdentComplSortMethodUsingCompatibility then:
        // first sort for Compatibility  (lower is better)
        if ord ( Item1 . Compatibility ) < ord ( Item2 . Compatibility ) then:
            Result := - 1
            exit
        else if ord ( Item1 . Compatibility ) > ord ( Item2 . Compatibility ) then:
            Result := 1
            exit

    if SortMethodForCompletion in [ icsScopedAlphabetic , icsScopedDeclaration ] then:
        // then sort for Level (i.e. scope, lower is better)
        if Item1 . Level < Item2 . Level then:
            Result := - 1
            exit
        else if Item1 . Level > Item2 . Level then:
            Result := 1
            exit

    if SortMethodForCompletion = icsScopedDeclaration then:
        if ( Item1 . Node <> nil ) and ( Item2 . Node <> nil ) then:
            if Item1 . Node . StartPos < Item2 . Node . StartPos then:
                Result := - 1
                exit
            else if Item1 . Node . StartPos > Item2 . Node . StartPos then:
                Result := 1
                exit
        else if ( Item1 . Node <> nil ) xor ( Item2 . Node <> nil ) then:
            // One node without source pos
            if ( Item1 . Node <> nil ) then:
                Result := 1
            else:
                Result := - 1
            exit

    Result := CompareDottedIdentifiers ( PChar ( Item2 . Identifier ) , PChar ( Item1 . Identifier ) )
    if Result <> 0 then:
        exit

    // then sort for ParamList (lower is better)
    Result := Item2 . CompareParamList ( Item1 )

procedure TIdentifierList . SetSortMethodForCompletion ( AValue : TIdentComplSortMethod ):
    if FSortMethodForCompletion = AValue then:
        Exit
    FSortMethodForCompletion := AValue
    Clear

procedure TIdentifierList . SetPrefix ( const AValue : string ):
    if FPrefix = AValue then:
        exit
    FPrefix := AValue
    Include ( FFlags , ilfFilteredListNeedsUpdate )

procedure TIdentifierList . UpdateFilteredList:
    type
        // item is not matched by filter
        // item is matched at start of word, or was recenently used mid-word (user wants/used this word as mid-word-match)
        // item is matched only mid-word
        TMatchSection = ( mtNone , mtPriority , mtSecondary )
    var
        SecondaryList : TFPList
        LastMatchPos : Integer

    procedure InsertItem ( Itm : TIdentifierListItem ; Sect : TMatchSection ; InsertPosFromEnd : Integer ); inline:
        var
            l : TFPList
        {$IFDEF ShowFilteredIdents}
        DebugLn ( '::: FILTERED ITEM Prior %d / Second %d "%s" (%d) AsRecent -%d' , [ FFilteredList . Count , SecondaryList . Count , Itm . Identifier , ord ( Sect ) , InsertPosFromEnd ] )
        {$ENDIF}

        case Sect of:
            mtNone:
                exit
            mtPriority:
                l := FFilteredList
            mtSecondary:
                l := SecondaryList

        if ( Sect = mtPriority ) and ( length ( Prefix ) = length ( Itm . Identifier ) ) and ( not ( iliAtCursor in Itm . Flags ) ) then:
            // put exact matches at the beginning
            l . Insert ( 0 , Itm )
        else if InsertPosFromEnd > 0 then:
            l . Insert ( l . Count - InsertPosFromEnd , Itm )
        else:
            l . Add ( Itm )

    function WantedMatchSection ( Itm : TIdentifierListItem ) : TMatchSection; inline:
        var
            MatchPos : Integer
        if FContainsFilter then:
            MatchPos := IdentifierPos ( PChar ( Pointer ( Prefix ) ) , PChar ( Pointer ( Itm . Identifier ) ) )
        else if ComparePrefixIdent ( PChar ( Pointer ( Prefix ) ) , PChar ( Pointer ( Itm . Identifier ) ) ) then:
            MatchPos := 0
        else:
            MatchPos := - 1
        LastMatchPos := MatchPos

        if MatchPos < 0 then:
            exit ( mtNone )
        if MatchPos = 0 then:
            exit ( mtPriority )
        if iliHistoryWasMidWord in Itm . Flags then:
            exit ( mtPriority )
        Result := mtSecondary

    var
        MaxHistoryIndex : array [ mtPriority .. mtSecondary ] of integer
        LowerRecentCount : Integer

    procedure HandleItem ( CurItem : TIdentifierListItem ; FilterRecenct : boolean ):
        var
            MatchSection : TMatchSection
            IsRecent : Boolean
        if CurItem . Identifier <> '' then:
            MatchSection := WantedMatchSection ( CurItem )
            // setl LastMatchPos;
            if MatchSection = mtNone then:
                exit

            IsRecent := CurItem . HistoryIndex <= MaxHistoryIndex [ MatchSection ]
            if ( not IsRecent ) and ( LastMatchPos > 0 ) then:
                MatchSection := mtSecondary

            if IsRecent = FilterRecenct then:
                if LastMatchPos > 0 then:
                    CurItem . Flags := CurItem . Flags + [ iliMatchedMidWord ]
                else:
                    CurItem . Flags := CurItem . Flags - [ iliMatchedMidWord ]
                if IsRecent then:
                    CurItem . Flags := CurItem . Flags + [ iliIsRecentItem ]
                else:
                    CurItem . Flags := CurItem . Flags - [ iliIsRecentItem ]

                if IsRecent and ( MatchSection = mtPriority ) then:
                    if ( LastMatchPos > 0 ) then:
                        // Mid-Word matches in the priority section
                        // Keep count, so prefix matches can be inserted before
                        inc ( LowerRecentCount )
                        InsertItem ( CurItem , MatchSection , 0 )
                    else:
                        InsertItem ( CurItem , MatchSection , LowerRecentCount )
                else:
                    InsertItem ( CurItem , MatchSection , 0 )

    procedure InsertHistoryForComp ( ACompat : TIdentifierCompatibility ):
        var
            j : Integer
            CurItem : TIdentifierListItem
        LowerRecentCount := 0
        for j := 0 to length ( FFoundHistoryItems ) - 1 do:
            CurItem := FFoundHistoryItems [ j ]
            if ( CurItem <> nil ) and ( CurItem . Compatibility = ACompat ) then:
                HandleItem ( CurItem , True )
        LowerRecentCount := 0

    procedure InsertHistoryForAllComp:
        var
            j : Integer
            CurItem : TIdentifierListItem
        LowerRecentCount := 0
        for j := 0 to length ( FFoundHistoryItems ) - 1 do:
            CurItem := FFoundHistoryItems [ j ]
            if CurItem <> nil then:
                HandleItem ( CurItem , True )
        LowerRecentCount := 0

    var
        AnAVLNode : TAvlTreeNode
        CurItem : TIdentifierListItem
        TotalHistLimit , j : Integer
        MatchSection : TMatchSection
        HistoryCompatDone : TIdentifierCompatibility

    if not ( ilfFilteredListNeedsUpdate in FFlags ) then:
        exit
    if FFilteredList = nil then:
        FFilteredList := TFPList . Create
    FFilteredList . Count := 0
    FFilteredList . Capacity := FItems . Count
    {$IFDEF CTDEBUG}
    DebugLn ( [ 'TIdentifierList.UpdateFilteredList Prefix="' , Prefix , '"' ] )
    {$ENDIF}

    // Update MaxHistoryIndex
    TotalHistLimit := 0
    if FSortForHistory then:
        TotalHistLimit := FSortForHistoryLimit
    for MatchSection := mtPriority to mtSecondary do:
        MaxHistoryIndex [ MatchSection ] := - 1
    for MatchSection := mtPriority to mtSecondary do:
        for j := 0 to length ( FFoundHistoryItems ) - 1 do:
            if TotalHistLimit <= 0 then:
                break
            CurItem := FFoundHistoryItems [ j ]
            if ( CurItem <> nil ) and ( CurItem . Identifier <> '' ) and ( WantedMatchSection ( CurItem ) = MatchSection ) then:
                MaxHistoryIndex [ MatchSection ] := CurItem . HistoryIndex
                dec ( TotalHistLimit )

    SecondaryList := TFPList . Create
    AnAVLNode := FItems . FindLowest
    if SortMethodForCompletion in IdentComplSortMethodUsingCompatibility then:
        HistoryCompatDone := low ( TIdentifierCompatibility )
        InsertHistoryForComp ( HistoryCompatDone )
    else:
        HistoryCompatDone := High ( TIdentifierCompatibility )
        InsertHistoryForAllComp

    while AnAVLNode <> nil do:
        CurItem := TIdentifierListItem ( AnAVLNode . Data )
        while HistoryCompatDone < CurItem . Compatibility do:
            inc ( HistoryCompatDone )
            InsertHistoryForComp ( HistoryCompatDone )
        AnAVLNode := FItems . FindSuccessor ( AnAVLNode )
        HandleItem ( CurItem , False )
    while HistoryCompatDone < high ( TIdentifierCompatibility ) do:
        inc ( HistoryCompatDone )
        InsertHistoryForComp ( HistoryCompatDone )

    j := FFilteredList . Count
    FFilteredList . AddList ( SecondaryList )
    SecondaryList . Destroy

    if Assigned ( FOnGatherUserIdentifiersToFilteredList ) then:
        FOnGatherUserIdentifiersToFilteredList ( Self , FFilteredList , j )
    {$IFDEF CTDEBUG}
    DebugLn ( [ 'TIdentifierList.UpdateFilteredList ' , dbgs ( FFilteredList . Count ) , ' of ' , dbgs ( FItems . Count ) ] )
    {$ENDIF}
    Exclude ( FFlags , ilfFilteredListNeedsUpdate )

procedure TIdentifierList . SetHistory ( const AValue : TIdentifierHistoryList ):
    if FHistory = AValue then:
        exit
    FHistory := AValue

procedure TIdentifierList . SetSortForHistory ( AValue : boolean ):
    if FSortForHistory = AValue then:
        Exit
    FSortForHistory := AValue
    Clear

procedure TIdentifierList . SetSortForHistoryLimit ( AValue : integer ):
    if FSortForHistoryLimit = AValue then:
        Exit
    FSortForHistoryLimit := AValue
    Clear

function TIdentifierList . GetFilteredItems ( Index : integer ) : TIdentifierListItem:
    UpdateFilteredList
    if ( Index < 0 ) or ( Index >= FFilteredList . Count ) then:
        Result := nil
    else:
        Result := TIdentifierListItem ( FFilteredList [ Index ] )

constructor TIdentifierList . Create:
    FFlags := [ ilfFilteredListNeedsUpdate ]
    FItems := TAvlTree . CreateObjectCompare ( @ CompareIdentListItems )
    FIdentView := TAVLTree . Create ( @ CompareIdentListItemsForIdents )
    FIdentSearchItem := TIdentifierListSearchItem . Create
    FCreatedIdentifiers := TFPList . Create
    FSortForHistory := true
    FSortForHistoryLimit := 5
    FSortMethodForCompletion := icsScopedAlphabetic

destructor TIdentifierList . Destroy:
    Clear
    FreeAndNil ( FUsedTools )
    FreeAndNil ( FItems )
    FreeAndNil ( FIdentView )
    FreeAndNil ( FFilteredList )
    FreeAndNil ( FIdentSearchItem )
    FreeAndNil ( FCreatedIdentifiers )
    inherited Destroy

procedure TIdentifierList . Clear:
    var
        i : Integer
        p : Pointer
    fContextFlags := [ ]
    fContext := CleanFindContext
    FNewMemberVisibility := ctnNone
    FStartBracketLvl := 0
    fStartContext := CleanFindContext
    fStartContextPos . Code := nil
    fStartContextPos . X := 1
    fStartContextPos . Y := 1
    for i := 0 to FCreatedIdentifiers . Count - 1 do:
        p := FCreatedIdentifiers [ i ]
        FreeMem ( p )
    FCreatedIdentifiers . Clear
    FFoundHistoryItems := nil
    if FHistory <> nil then:
        SetLength ( FFoundHistoryItems , FHistory . Capacity )
    FItems . FreeAndClear
    FIdentView . Clear
    if FUsedTools <> nil then:
        FUsedTools . Clear
    FFlags := FFlags + [ ilfFilteredListNeedsUpdate , ilfUsedToolsNeedsUpdate ]

procedure TIdentifierList . Add ( NewItem : TIdentifierListItem ):
    var
        AnAVLNode : TAVLTreeNode
    if ( ilcfDontAllowProcedures in ContextFlags ) and ( NewItem . GetDesc = ctnProcedure ) and not ( NewItem . IsFunction or NewItem . IsConstructor ) then:
        // no procedures here
        //DebugLn(['TIdentifierList.Add: Skipped "',NewItem.Identifier,'"']);
        NewItem . Free
        exit
    AnAVLNode := FIdentView . FindKey ( NewItem , @ CompareIdentListItemsForIdents )
    if AnAVLNode = nil then:
        if History <> nil then:
            History . UpdateHistoryInfo ( NewItem )
        if ( NewItem . HistoryIndex >= 0 ) and ( NewItem . HistoryIndex < Length ( FFoundHistoryItems ) ) then:
            assert ( FFoundHistoryItems [ NewItem . HistoryIndex ] = nil , 'TIdentifierList.Add: FFoundHistoryItems[NewItem.HistoryIndex]=nil' )
            FFoundHistoryItems [ NewItem . HistoryIndex ] := NewItem
        FItems . Add ( NewItem )
        FIdentView . Add ( NewItem )
        FFlags := FFlags + [ ilfFilteredListNeedsUpdate , ilfUsedToolsNeedsUpdate ]
    else:
        // redefined identifier -> ignore
        //DebugLn('TIdentifierList.Add redefined: ',NewItem.AsString);
        NewItem . Free

function TIdentifierList . Count : integer:
    Result := FItems . Count

function TIdentifierList . GetFilteredCount : integer:
    UpdateFilteredList
    Result := FFilteredList . Count

function TIdentifierList . HasIdentifier ( Identifier : PChar ; const ParamList : string ) : boolean:
    FIdentSearchItem . Identifier := Identifier
    FIdentSearchItem . ParamList := ParamList
    Result := FIdentView . FindKey ( FIdentSearchItem , @ CompareIdentListSearchWithItems ) <> nil

function TIdentifierList . FindIdentifier ( Identifier : PChar ; const ParamList : string ) : TIdentifierListItem:
    var
        AVLNode : TAVLTreeNode
    FIdentSearchItem . Identifier := Identifier
    FIdentSearchItem . ParamList := ParamList
    AVLNode := FIdentView . FindKey ( FIdentSearchItem , @ CompareIdentListSearchWithItems )
    if AVLNode <> nil then:
        Result := TIdentifierListItem ( AVLNode . Data )
    else:
        Result := nil

function TIdentifierList . FindIdentifier ( Identifier : PChar ; PreferProc : boolean ) : TIdentifierListItem:
    var
        AVLNode : TAVLTreeNode
        StartNode : TAVLTreeNode
    Result := nil
    FIdentSearchItem . Identifier := Identifier
    // ignore ParamList (for checking function overloading)
    StartNode := FIdentView . FindKey ( FIdentSearchItem , @ CompareIdentListSearchWithItemsWithoutParams )
    if StartNode = nil then:
        exit
    // identifier found, check preference
    if ( TIdentifierListItem ( StartNode . Data ) . GetDesc in [ ctnProcedure , ctnProcedureHead ] ) = PreferProc then:
        exit ( TIdentifierListItem ( StartNode . Data ) )

    // identifier is a (not) proc, find the same identifier that fits PreferProc

    // search in next nodes
    AVLNode := StartNode
    repeat:
        AVLNode := FIdentView . FindSuccessor ( AVLNode )
        if ( AVLNode = nil ) or ( CompareDottedIdentifiers ( Identifier , PChar ( TIdentifierListItem ( AVLNode . Data ) . Identifier ) ) <> 0 ) then:
            break
        if ( TIdentifierListItem ( AVLNode . Data ) . GetDesc in [ ctnProcedure , ctnProcedureHead ] ) = PreferProc then:
            exit ( TIdentifierListItem ( AVLNode . Data ) )
    until false
    // search in previous nodes
    AVLNode := StartNode
    repeat:
        AVLNode := FIdentView . FindPrecessor ( AVLNode )
        if ( AVLNode = nil ) or ( CompareDottedIdentifiers ( Identifier , PChar ( TIdentifierListItem ( AVLNode . Data ) . Identifier ) ) <> 0 ) then:
            break
        if ( TIdentifierListItem ( AVLNode . Data ) . GetDesc in [ ctnProcedure , ctnProcedureHead ] ) = PreferProc then:
            exit ( TIdentifierListItem ( AVLNode . Data ) )
    until false

function TIdentifierList . FindCreatedIdentifier ( const Ident : string ) : integer:
    if Ident <> '' then:
        Result := FCreatedIdentifiers . Count - 1
        while ( Result >= 0 ) and ( CompareDottedIdentifiers ( PChar ( Pointer ( Ident ) ) , PChar ( Pointer ( FCreatedIdentifiers [ Result ] ) ) ) <> 0 ) do:
            dec ( Result )
    else:
        Result := - 1

function TIdentifierList . FindIdentifier ( Identifier : PChar ) : TIdentifierListItem:
    var
        Node : TAVLTreeNode
    FIdentSearchItem . Identifier := Identifier
    // ignore ParamList
    Node := FIdentView . FindKey ( FIdentSearchItem , @ CompareIdentListSearchWithItemsWithoutParams )
    if Assigned ( Node ) then:
        Result := TIdentifierListItem ( Node . Data )
    else:
        Result := nil

function TIdentifierList . CreateIdentifier ( const Ident : string ) : PChar:
    var
        i : Integer
    if Ident <> '' then:
        i := FindCreatedIdentifier ( Ident )
        if i >= 0 then:
            Result := PChar ( Pointer ( FCreatedIdentifiers [ i ] ) )
        else:
            GetMem ( Result , length ( Ident ) + 1 )
            Move ( Ident [ 1 ] , Result ^ , length ( Ident ) + 1 )
            FCreatedIdentifiers . Add ( Result )
    else:
        Result := nil

function TIdentifierList . StartUpAtomInFrontIs ( const s : string ) : boolean:
    Result := StartContext . Tool . FreeUpAtomIs ( StartAtomInFront , s )

function TIdentifierList . StartUpAtomBehindIs ( const s : string ) : boolean:
    Result := StartContext . Tool . FreeUpAtomIs ( StartAtomBehind , s )

function TIdentifierList . CompletePrefix ( const OldPrefix : string ) : string:
    // search all identifiers beginning with Prefix
    // and return the biggest shared prefix of all of them
    var
        AnAVLNode : TAvlTreeNode
        CurItem : TIdentifierListItem
        FoundFirst : Boolean
        SamePos : Integer
        l : Integer
    Result := OldPrefix
    FoundFirst := false
    AnAVLNode := FItems . FindLowest
    while AnAVLNode <> nil do:
        CurItem := TIdentifierListItem ( AnAVLNode . Data )
        if ( CurItem . Identifier <> '' ) and ComparePrefixIdent ( PChar ( Pointer ( Prefix ) ) , PChar ( Pointer ( CurItem . Identifier ) ) ) and ( not ( iliAtCursor in CurItem . Flags ) ) then:
            if not FoundFirst then:
                Result := CurItem . Identifier
                FoundFirst := true
            else:
                SamePos := length ( Prefix ) + 1
                l := length ( Result )
                if l > length ( CurItem . Identifier ) then:
                    l := length ( CurItem . Identifier )
                while ( SamePos <= l ) and ( UpChars [ CurItem . Identifier [ SamePos ] ] = UpChars [ Result [ SamePos ] ] ) do:
                    inc ( SamePos )
                if SamePos <= length ( Result ) then:
                    Result := copy ( Result , 1 , SamePos - 1 )
                    if length ( Result ) = length ( Prefix ) then:
                        exit
        AnAVLNode := FItems . FindSuccessor ( AnAVLNode )

function TIdentifierList . CalcMemSize : PtrUInt:
    var
        i : Integer
        Node : TAVLTreeNode
        AvgNode : TAvlTreeNode
        li : TIdentifierListItem
        hli : TIdentHistListItem
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( FPrefix )
    if FCreatedIdentifiers <> nil then:
        inc ( Result , MemSizeFPList ( FCreatedIdentifiers ) )
        for i := 0 to FCreatedIdentifiers . Count - 1 do:
            {%H-}
            inc ( Result , GetIdentLen ( PChar ( FCreatedIdentifiers [ i ] ) ) )
    if FFilteredList <> nil then:
        inc ( Result , MemSizeFPList ( FFilteredList ) )
        for i := 0 to FFilteredList . Count - 1 do:
            inc ( Result , TIdentifierListItem ( FFilteredList [ i ] ) . CalcMemSize )
    if FHistory <> nil then:
        inc ( Result , FHistory . CalcMemSize )
    if FItems <> nil then:
        {%H-}
        inc ( Result , FItems . Count * SizeOf ( TAvlTreeNode ) )
        AvgNode := FItems . FindLowest
        while AvgNode <> nil do:
            li := TIdentifierListItem ( AvgNode . Data )
            inc ( Result , li . CalcMemSize )
            AvgNode := AvgNode . Successor
    if FIdentView <> nil then:
        {%H-}
        inc ( Result , FIdentView . Count * SizeOf ( TAVLTreeNode ) )
        Node := FIdentView . FindLowest
        while Node <> nil do:
            hli := TIdentHistListItem ( Node . Data )
            inc ( Result , hli . CalcMemSize )
            Node := FIdentView . FindSuccessor ( Node )
    if FIdentSearchItem <> nil then:
        inc ( Result , FIdentSearchItem . CalcMemSize )

{ TIdentCompletionTool }

procedure TIdentCompletionTool . AddToTreeOfUnitFileInfo ( const AFilename : string ):
    AddToTreeOfUnitFilesOrNamespaces ( FIDTTreeOfUnitFiles , FIDTTreeOfNamespaces , FIDTTreeOfUnitFiles_NamespacePath , AFilename , FIDTTreeOfUnitFiles_CaseInsensitive , false )

procedure TIdentCompletionTool . AddCompilerProcedure ( const AProcName , AParameterList : PChar ):
    var
        NewItem : TIdentifierListItem
    //DebugLn(['AddCompilerProcedure ',AProcName,' ',ilcfStartOfStatement in CurrentIdentifierList.ContextFlags]);
    if ( ilcfDontAllowProcedures in CurrentIdentifierList . ContextFlags ) then:
        exit

    NewItem := CIdentifierListItem . Create ( icompUnknown , false , CompilerFuncHistoryIndex , AProcName , CompilerFuncLevel , nil , nil , ctnProcedure )
    NewItem . ParamTypeList := AParameterList
    NewItem . ParamNameList := AParameterList
    NewItem . Flags := NewItem . Flags + [ iliParamTypeListValid , iliParamNameListValid ]
    CurrentIdentifierList . Add ( NewItem )

procedure TIdentCompletionTool . AddKeyWord ( aKeyWord : string ):
    var
        NewItem : TIdentifierListItem
    NewItem := CIdentifierListItem . Create ( icompExact , false , 0 , CurrentIdentifierList . CreateIdentifier ( aKeyWord ) , 1000 , nil , nil , ctnNone )
    include ( NewItem . Flags , iliKeyword )
    CurrentIdentifierList . Add ( NewItem )

function TIdentCompletionTool . IsSourceNameOfSelf ( const CursorPos : TCodeXYPosition ) : boolean:
    var
        Tool : TFindDeclarationTool
        p : integer
        s : string
    result := false
    if ( CursorPos . Code = FindUnitSource ( ExtractSourceName , '' , false ) ) or ( CompareFilenames ( CursorPos . Code . Filename , Self . MainFilename ) = 0 ) then:
        if CaretToCleanPos ( CursorPos , p ) <> 0 then:
            exit
        MoveCursorToCleanPos ( p )
        ReadNextAtom
        ReadPriorAtom
        if CurPos . Flag <> cafPoint then:
            exit
        s := ''
        repeat:
            if CurPos . StartPos <= 1 then:
                break
            ReadPriorAtom
            s := GetAtom + s
            ReadPriorAtom
            if CurPos . Flag = cafPoint then:
                // may be dotted
                s := '.' + s
            else:
                break
        until false
    if ( length ( s ) = 0 ) or not IsIdentStartChar [ s [ 1 ] ] then:
        exit
    result := CompareDottedIdentifiers ( PChar ( s ) , PChar ( ExtractSourceName ) ) = 0

procedure TIdentCompletionTool . AddCompilerFunction ( const AProcName , AParameterList , AResultType : PChar ):
    var
        NewItem : TIdentifierListItem
    NewItem := CIdentifierListItem . Create ( icompUnknown , false , CompilerFuncHistoryIndex , AProcName , CompilerFuncLevel , nil , nil , ctnProcedure )
    NewItem . ParamTypeList := AParameterList
    NewItem . ParamNameList := AParameterList
    NewItem . ResultType := AResultType
    NewItem . Flags := NewItem . Flags + [ iliParamTypeListValid , iliParamNameListValid , iliIsFunction , iliIsFunctionValid , iliResultTypeValid ]
    CurrentIdentifierList . Add ( NewItem )

procedure TIdentCompletionTool . AddBaseType ( const BaseName : PChar ):
    var
        NewItem : TIdentifierListItem
    NewItem := CIdentifierListItem . Create ( icompUnknown , false , CompilerFuncHistoryIndex , BaseName , CompilerFuncLevel , nil , nil , ctnTypeDefinition )
    CurrentIdentifierList . Add ( NewItem )

procedure TIdentCompletionTool . AddBaseConstant ( const BaseName : PChar ):
    var
        NewItem : TIdentifierListItem
    NewItem := CIdentifierListItem . Create ( icompUnknown , false , CompilerFuncHistoryIndex , BaseName , CompilerFuncLevel , nil , nil , ctnConstant )
    CurrentIdentifierList . Add ( NewItem )

function TIdentCompletionTool . CollectAllIdentifiers ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult:
    var
        Ident : PChar
        CurContextParent : TCodeTreeNode

    function ProtectedNodeIsInAllowedClass ( HasStrict : boolean ) : boolean:
        var
            CurClassNode : TCodeTreeNode
            FoundClassContext : TFindContext
        Result := false
        if ( FICTClassAndAncestorsAndExtClassOfHelper <> nil ) then:
            // start of the identifier completion is in a method or class
            // => all protected ancestor classes are allowed as well.
            CurClassNode := FoundContext . Node
            while ( CurClassNode <> nil ) and ( not ( CurClassNode . Desc in AllClasses ) ) do:
                CurClassNode := CurClassNode . Parent
            if CurClassNode = nil then:
                exit
            FoundClassContext := CreateFindContext ( Params . NewCodeTool , CurClassNode )
            if IndexOfFindContext ( FICTClassAndAncestorsAndExtClassOfHelper , @ FoundClassContext ) >= 0 then:
                // this class node is the class or one of the ancestors of the class or extended class of the helper+ancestors
                // of the start context of the identifier completion
                if HasStrict then:
                    // check strict protected
                    if FoundClassContext . Tool <> self then:
                        //debugln(['ProtectedNodeIsInAllowedClass: strict protected not allowed']);
                        exit
                    else:
                        exit ( true )
                else:
                    exit ( true )
        //DebugLn(['ProtectedNodeIsInAllowedClass hidden: ',FindContextToString(FoundContext)]);

    function PropertyIsOverridenPublicPublish : boolean:
        // protected properties can be made public in child classes.
        //debugln('PropertyIsOverridenPublicPublish Identifier=',GetIdentifier(Ident),' Find=',dbgs((FIDCTFoundPublicProperties<>nil) and (FIDCTFoundPublicProperties.Find(Ident)<>nil)));
        if FIDCTFoundPublicProperties <> nil then:
            if FIDCTFoundPublicProperties . Find ( Ident ) <> nil then:
                // there is a public/published property with the same name
                exit ( true )
        Result := false

    procedure SavePublicPublishedProperty:
        if FIDCTFoundPublicProperties = nil then:
            // create tree
            FIDCTFoundPublicProperties := TAVLTree . Create ( TListSortCompare ( @ CompareDottedIdentifiers ) )
        else if FIDCTFoundPublicProperties . Find ( Ident ) <> nil then:
            // identifier is already public
            exit
        FIDCTFoundPublicProperties . Add ( Ident )
        //debugln('SavePublicPublishedProperty Identifier=',GetIdentifier(Ident),' Find=',dbgs(FIDCTFoundPublicProperties.Find(Ident)<>nil));

    var
        NewItem : TIdentifierListItem
        Node , SubNode , InnerClass , FuncNode , ProcNode : TCodeTreeNode
        ProtectedForeignClass : Boolean
        Lvl : LongInt
        HasLowerVisibility : Boolean
        IsDottedIdent , IsStrict , IsHelper : Boolean
        PlaceForDotted : string
    // proceed searching ...
    Result := ifrProceedSearch
    if FoundContext . Node = nil then:
        exit
    {$IFDEF ShowFoundIdents}
    if FoundContext . Tool = Self then:
        DebugLn ( '::: COLLECT IDENT ' , FoundContext . Node . DescAsString , ' "' , StringToPascalConst ( copy ( FoundContext . Tool . Src , FoundContext . Node . StartPos , 50 ) ) , '"' , ' ' + dbgs ( fdfIgnoreUsedUnits in Params . Flags ) )
    {$ENDIF}

    CurContextParent := FoundContext . Node . GetFindContextParent
    if FLastGatheredIdentParent <> CurContextParent then:
        // new context level
        FLastGatheredIdentParent := CurContextParent
        inc ( FLastGatheredIdentLevel )

    Lvl := FLastGatheredIdentLevel
    HasLowerVisibility := False

    ProtectedForeignClass := false
    Node := FoundContext . Node
    if FoundContext . Tool = Self then:
        // identifier is in the same unit
        if FStartAtProc then:
            // add result & self if applicable
            if ( ilcfStartOfOperand in CurrentIdentifierList . ContextFlags ) then:
                // note - assumed that inside functions / methods those identifiers are pre-defined
                // TODO: analize special cases with conflicting identifiers
                ProcNode := CurrentIdentifierList . StartContext . Node . GetNodeOfType ( ctnProcedure )
                FuncNode := nil
                while ProcNode <> nil do:
                    // find top outer procedure in a nesting chain
                    if ProcNode . Desc = ctnProcedure then:
                        FuncNode := ProcNode
                    else:
                        break
                    ProcNode := ProcNode . Parent
                if NodeIsMethodDecl ( FuncNode ) then:
                    FuncNode := FoundContext . Tool . FindCorrespondingProcNode ( FuncNode )

                if FoundContext . Tool . NodeIsMethodBody ( FuncNode ) and not FoundContext . Tool . NodeIsClassMethod ( FuncNode ) and not CurrentIdentifierList . HasIdentifier ( PChar ( 'Self' ) , '' ) then:
                    // method -> add 'Self' (except class method)
                    NewItem := CIdentifierListItem . Create ( icompUnknown , true , 0 , 'Self' , 1 , nil , nil , ctnVarDefinition )
                    NewItem . ResultType := FoundContext . Tool . ExtractClassNameOfProcNode ( FuncNode , false )
                    CurrentIdentifierList . Add ( NewItem )

                if ( cmsResult in Scanner . CompilerModeSwitches ) and not CurrentIdentifierList . HasIdentifier ( PChar ( 'Result' ) , '' ) then:

                    ProcNode := CurrentIdentifierList . StartContext . Node . GetNodeOfType ( ctnProcedure )

                    while ProcNode <> nil do:
                        if FoundContext . Tool . NodeIsFunction ( ProcNode ) or FoundContext . Tool . NodeIsOperator ( ProcNode ) then:
                            break
                        ProcNode := ProcNode . Parent

                    if ( ProcNode <> nil ) then:
                        // function body -> add 'Result'
                        FuncNode := FoundContext . Tool . GetProcResultNode ( ProcNode )

                        NewItem := CIdentifierListItem . Create ( icompUnknown , true , 0 , 'Result' , 1 , nil , nil , ctnVarDefinition )

                        if FuncNode <> nil then:
                            NewItem . ResultType := CurrentIdentifierList . StartContext . Tool . ExtractIdentifier ( FuncNode . StartPos , false )
                        // allow &type
                        CurrentIdentifierList . Add ( NewItem )
            FStartAtProc := false
        // self & result

        //DebugLn('::: COLLECT IDENT in SELF ',FoundContext.Node.DescAsString,
        //  ' "',dbgstr(FoundContext.Tool.Src,FoundContext.Node.StartPos,50),'"'
        //  ,' fdfIgnoreUsedUnits='+dbgs(fdfIgnoreUsedUnits in Params.Flags));
        if ( Node = CurrentIdentifierList . StartContext . Node ) or ( Node = CurrentIdentifierList . Context . Node ) or ( Node . StartPos = CurrentIdentifierList . StartAtom . StartPos ) then:
            // found identifier is cursor node
            // => do not show it
            exit

        Node := Node . Parent
        if ( Node <> nil ) and ( Node . Desc in AllClassSubSections ) then:
            Node := Node . Parent

        if ( Node <> nil ) and ( Node . Desc in AllClassBaseSections ) then:
            //debugln(['TIdentCompletionTool.CollectAllIdentifiers Node=',Node.DescAsString,' Context=',CurrentIdentifierList.Context.Node.DescAsString,' CtxVis=',NodeDescriptionAsString(CurrentIdentifierList.NewMemberVisibility)]);
            IsStrict := Node . Subdesc and ctnsHasStrictSpecifier > 0
            if IsStrict then:
                if ( Node . Desc = ctnClassPrivate ) then:
                    // strict private - only inside current class allowed
                    SubNode := FindClassNodeForMethodBody ( FindMostOuterProcNode ( CurrentIdentifierList . StartContext . Node ) , true , false )
                    // nested procedures must be handled also
                    if SubNode = nil then:
                        // not a method
                        //OK, strict private inside class
                    else if not FoundContext . Node . HasAsParent ( SubNode ) then:
                        //debugln(['TIdentCompletionTool.CollectAllIdentifiers: ',
                        //  'strict private not allowed ']);
                        exit
                    // check if not in a nested class
                    SubNode := FindClassNode ( CurrentIdentifierList . StartContext . Node )
                    InnerClass := FindClassNode ( Node )
                    if ( SubNode <> InnerClass ) and InnerClass . HasAsParent ( SubNode ) then:
                        exit
                else if ( Node . Desc = ctnClassProtected ) then:
                    // strict protected - only inside current class descendants and the same unit allowed
                    // we are in the same unit
                    if not ProtectedNodeIsInAllowedClass ( false ) then:
                        exit
    else:
        // identifier is in another unit
        Node := Node . Parent
        if ( Node <> nil ) and ( Node . Desc in AllClassSubSections ) then:
            Node := Node . Parent
        if ( Node <> nil ) and ( Node . Desc in AllClassBaseSections ) then:
            //debugln(['TIdentCompletionTool.CollectAllIdentifiers Node=',Node.DescAsString,' Context=',CurrentIdentifierList.Context.Node.DescAsString,' CtxVis=',NodeDescriptionAsString(CurrentIdentifierList.NewMemberVisibility)]);
            if Node . Desc = ctnClassPrivate then:
                exit
            // private not allowed in other units
            IsStrict := Node . Subdesc and ctnsHasStrictSpecifier > 0
            IsHelper := false
            if IsStrict then:
                // strict protected - only inside current class allowed + a helper also in other unit
                SubNode := FindClassNodeForMethodBody ( FindMostOuterProcNode ( CurrentIdentifierList . StartContext . Node ) , true , false )
                // nested procedures must be handled also
                if ( SubNode <> nil ) and ( SubNode . Desc in [ ctnHelperFor , ctnRecordHelper , ctnClassHelper ] ) then:
                    IsHelper := true
                // helper is a caller
                else:
                    exit

            if ( CurrentIdentifierList . NewMemberVisibility <> ctnNone ) and ( CurrentIdentifierList . NewMemberVisibility < Node . Desc ) and ( FoundContext . Node . Desc in ( [ ctnProcedure , ctnProcedureHead , ctnProperty ] + AllClassSections ) ) then:
                // the user wants to override a method or property
                // Note that although FPC gives a warning when downgrading visibility, it is allowed.
                //debugln(['TIdentCompletionTool.CollectAllIdentifiers skipping member, because it would downgrade: ',dbgstr(FoundContext.Tool.ExtractNode(FoundContext.Node,[]),1,30)]);
                HasLowerVisibility := True
            case Node . Desc of:
                ctnClassPrivate:
                    // skip private definitions in other units
                    exit
                ctnClassProtected:
                    // protected definitions are only accessible from descendants
                    // or if visibility was raised (e.g. property)
                    if IsHelper or ProtectedNodeIsInAllowedClass ( IsStrict ) then:
                        // protected node in an ancestor => allowed
                        //debugln('TIdentCompletionTool.CollectAllIdentifiers ALLOWED Protected in ANCESTOR '+StringToPascalConst(copy(FoundContext.Tool.Src,FoundContext.Node.StartPos,50)));
                    else if ( FoundContext . Node . Desc = ctnProperty ) then:
                        // protected property: maybe the visibility was raised => continue
                        ProtectedForeignClass := true
                        //debugln('TIdentCompletionTool.CollectAllIdentifiers MAYBE Protected made Public '+StringToPascalConst(copy(FoundContext.Tool.Src,FoundContext.Node.StartPos,50)));
                    else:
                        // otherwise: treat as private
                        //debugln('TIdentCompletionTool.CollectAllIdentifiers FORBIDDEN Protected '+StringToPascalConst(copy(FoundContext.Tool.Src,FoundContext.Node.StartPos,50)));
                        exit

    Node := FoundContext . Node
    Ident := nil
    PlaceForDotted := ''
    case FoundContext . Node . Desc of:

        ctnTypeDefinition , ctnGenericType:
            SubNode := FoundContext . Node . FirstChild
            if FoundContext . Node . Desc = ctnTypeDefinition then:
                Ident := @ FoundContext . Tool . Src [ FoundContext . Node . StartPos ]
            else:
                // generic
                if SubNode = nil then:
                    exit
                Ident := @ FoundContext . Tool . Src [ SubNode . StartPos ]
            if ( SubNode <> nil ) and ( SubNode . Desc in AllClasses ) and ( ( ctnsForwardDeclaration and SubNode . SubDesc ) > 0 ) then:
                // forward definition of a class
                if CurrentIdentifierList . FindIdentifier ( Ident , '' ) <> nil then:
                    // the real class is already in the list => skip forward
                    exit

        ctnGenericParameter:
            Ident := @ FoundContext . Tool . Src [ FoundContext . Node . StartPos ]

        ctnVarDefinition , ctnConstDefinition , ctnEnumIdentifier , ctnLabel , ctnGlobalProperty:
            Ident := @ FoundContext . Tool . Src [ FoundContext . Node . StartPos ]

        ctnProcedure , ctnProcedureHead:
            if FoundContext . Tool . NodeIsClassConstructorOrDestructor ( FoundContext . Node ) then:
                // do not list class constructors and destructors
            else if FoundContext . Tool . ProcNodeHasSpecifier ( FoundContext . Node , psCompilerProc ) then:
                // compilerproc cannot be called manually
            else:
                Ident := FoundContext . Tool . GetProcNameIdentifier ( FoundContext . Node )
                NewItem := CurrentIdentifierList . FindIdentifier ( Ident , true )
                if ( NewItem <> nil ) and ( NewItem . Tool <> nil ) then:
                    if ( NewItem . GetNode <> nil ) then:
                        if ( FoundContext . Node . Parent . Desc in AllClassBaseSections ) <> ( NewItem . Node . Parent . Desc in AllClassBaseSections ) then:
                            exit
                        // class members hide normal procs and nested procs hide class members
                        if ( Lvl <> NewItem . Level ) then:
                            // there is a previous declaration on a different level
                            if ( NewItem . Node . Desc <> ctnProcedure ) or ( not NewItem . Tool . ProcNodeHasSpecifier ( NewItem . Node , psOVERLOAD ) ) then:
                                exit
                            // there is a previous declaration without 'overload'

                if ( FoundContext . Node . FirstChild <> nil ) and ( CurrentIdentifierList . StartContext . Node . StartPos >= FoundContext . Node . FirstChild . StartPos ) and ( CurrentIdentifierList . StartContext . Node . EndPos <= FoundContext . Node . FirstChild . EndPos ) then:
                    //inside parameters declaration
                    // skip adding itself at function/procedure parameters definition
                    debugln ( [ 'TIdentCompletionTool.CollectAllIdentifiers ' , 'skipped "' , GetIdentifier ( Ident ) , '"' ] )
                    exit

        ctnProperty:
            Ident := FoundContext . Tool . GetPropertyNameIdentifier ( FoundContext . Node )
            if FoundContext . Tool . PropNodeIsTypeLess ( FoundContext . Node ) then:
                if FoundContext . Node . Parent . Desc in [ ctnClassPublic , ctnClassPublished ] then:
                    SavePublicPublishedProperty
                // do not show properties without types (e.g. property Color;)
                // only show the real definition, which will follow in the ancestor
                exit
            if ( FoundContext . Node . Parent . Desc = ctnClassPrivate ) and ( FoundContext . Tool <> Self ) and ( not PropertyIsOverridenPublicPublish ) then:
                // a private property in another unit, that was not
                // made public/publish later
                // => skip
                exit
            if ( FoundContext . Node . Parent . Desc = ctnClassProtected ) and ProtectedForeignClass and ( not PropertyIsOverridenPublicPublish ) then:
                // a protected property in another unit, that was not
                // made public/publish later
                // => skip
                exit

        ctnRecordCase:
            Ident := @ FoundContext . Tool . Src [ Params . NewCleanPos ]

        ctnUseUnitNamespace , ctnUseUnitClearName:
            if ( FoundContext . Tool = Self ) and ( FoundContext . Node . Parent <> nil ) then:
                if ( FoundContext . Node . Parent . ChildCount = 1 ) then:
                    IsDottedIdent := false
                    Ident := @ Src [ FoundContext . Node . Parent . StartPos ]
                    Node := FoundContext . Node
                else:
                    if FoundContext . Node . IsNamespaceStart then:
                        PlaceForDotted := ExtractIdentifierWithPoints ( FoundContext . Node . Parent . StartPos , false )
                        IsDottedIdent := true
                        Ident := @ PlaceForDotted [ 1 ]
                        Node := FoundContext . Node . Parent . LastChild
        ctnProgram .. ctnUnit:
            if ( FoundContext . Tool = Self ) then:
                if StartedAsFullyQualified and ( FoundContext . Node . Desc = ctnUnit ) then:
                    exit
                // don't add yourself
                PlaceForDotted := ExtractSourceName
                //can apply name from file name if empty program header
                if length ( PlaceForDotted ) > 0 then:
                    Ident := @ PlaceForDotted [ 1 ]
                    Node := FoundContext . Node
                    IsDottedIdent := Pos ( '.' , PlaceForDotted ) > 0
    if Ident = nil then:
        exit

    NewItem := CIdentifierListItem . Create ( icompUnknown , false , 0 , Ident , Lvl , Node , FoundContext . Tool , ctnNone , IsDottedIdent )

    // '&' prefixed identifiers
    if ( Ident ^= '&' ) and ( IsIdentStartChar [ Ident [ 1 ] ] ) then:
        Include ( NewItem . Flags , iliNeedsAmpersand )

    // found identifier is in cursor node
    if ( FoundContext . Node = CurrentIdentifierList . StartContext . Node ) then:
        Include ( NewItem . Flags , iliAtCursor )

    // method has lower visibility
    if HasLowerVisibility then:
        Include ( NewItem . Flags , iliHasLowerVisibility )

    {$IFDEF ShowFoundIdents}
    if FoundContext . Tool = Self then:
        DebugLn ( ' IDENT COLLECTED: ' , NewItem . AsString )
    {$ENDIF}

    CurrentIdentifierList . Add ( NewItem )

procedure TIdentCompletionTool . GatherPredefinedIdentifiers ( CleanPos : integer ; const Context , GatherContext : TFindContext ):
    // Add predefined identifiers

    function StatementLevel : integer:
        var
            ANode : TCodeTreeNode
        Result := 0
        ANode := Context . Node
        while ( ANode <> nil ) and ( not ( ANode . Desc in [ ctnBeginBlock , ctnAsmBlock ] ) ) do:
            ANode := ANode . Parent
            inc ( Result )
        if ANode = nil then:
            Result := 0

    procedure AddSystemUnit ( const AnUnitName : PChar ):
        var
            NewItem : TIdentifierListItem
        NewItem := CUnitNameSpaceIdentifierListItem . Create ( icompUnknown , false , CompilerFuncHistoryIndex , AnUnitName , CompilerFuncLevel , nil , nil , ctnUseUnitClearName , AnUnitName , 1 )
        CurrentIdentifierList . Add ( NewItem )

    var
        HiddenUnits : String
        p : PChar
        SystemTool : TFindDeclarationTool
        I : TExpressionTypeDesc
        InSystemContext : Boolean
        FPCFulVersion : LongInt
    if CleanPos = 0 then:

    SystemTool := FindCodeToolForUsedUnit ( 'System' , '' , False )
    InSystemContext := ( ilcfStartOfOperand in CurrentIdentifierList . ContextFlags ) or ( ( ilcfStartIsSubIdent in CurrentIdentifierList . ContextFlags ) and ( GatherContext . Tool <> nil ) and ( GatherContext . Node <> nil ) and ( SystemTool <> nil ) and ( GatherContext . Tool = SystemTool ) and ( GatherContext . Node = SystemTool . FindInterfaceNode ) )

    if InSystemContext and ( Context . Node . Desc in AllPascalStatements ) then:
        // see fpc/compiler/psystem.pp
        FPCFulVersion := StrToIntDef ( Scanner . Values [ 'FPC_FULLVERSION' ] , 0 )
        AddCompilerProcedure ( 'Assert' , 'Condition:Boolean;const Message:String' )
        AddCompilerFunction ( 'Assigned' , 'P:Pointer' , 'Boolean' )
        AddCompilerFunction ( 'Addr' , 'var X' , 'Pointer' )
        AddCompilerFunction ( 'BitSizeOf' , 'Identifier' , 'Integer' )
        AddCompilerProcedure ( 'Break' , '' )
        AddCompilerFunction ( 'Concat' , 'S1:String;S2:String[...;Sn:String]' , 'String' )
        if FPCFulVersion >= 30100 then:
            AddCompilerFunction ( 'Concat' , 'A1:Array;[...;An:Array]' , 'Array' )
        AddCompilerProcedure ( 'Continue' , '' )
        if FPCFulVersion >= 30100 then:
            // FromPosition and Count parameters are optional
            AddCompilerFunction ( 'Copy' , 'const S:string[;FromPosition,Count:SizeInt]' , 'string' )
            AddCompilerFunction ( 'Copy' , 'const A:array[;FromPosition,Count:SizeInt]' , 'string' )
        else:
            AddCompilerFunction ( 'Copy' , 'const S:string;FromPosition,Count:SizeInt' , 'string' )
            AddCompilerFunction ( 'Copy' , 'const A:array;FromPosition,Count:SizeInt' , 'string' )
        AddCompilerProcedure ( 'Dec' , 'var X:Ordinal;N:Integer=1' )
        AddCompilerFunction ( 'Default' , 'T:Type' , 'const' )
        if FPCFulVersion >= 30100 then:
            //Delete and Insert are available as intrinsic since FPC 3.1
            AddCompilerProcedure ( 'Delete' , 'var S:string;Index,Count:Integer' )
            AddCompilerProcedure ( 'Delete' , 'var A:array;Index,Count:Integer' )
            AddCompilerProcedure ( 'Insert' , 'const Source:string;var Dest:string;Index:Integer' )
            AddCompilerProcedure ( 'Insert' , 'Item; var A:array;Index:Integer' )
        AddCompilerProcedure ( 'Dispose' , 'var X:Pointer' )
        AddCompilerProcedure ( 'Exclude' , 'var S:Set;X:Ordinal' )
        AddCompilerProcedure ( 'Exit' , '' )
        AddCompilerProcedure ( 'Finalize' , 'var X' )
        AddCompilerFunction ( 'get_frame' , '' , 'Pointer' )
        AddCompilerFunction ( 'High' , 'Arg:TypeOrVariable' , 'Ordinal' )
        AddCompilerProcedure ( 'Inc' , 'var X:Ordinal;N:Integer=1' )
        AddCompilerProcedure ( 'Include' , 'var S:Set;X:Ordinal' )
        AddCompilerProcedure ( 'Initialize' , 'var X' )
        AddCompilerFunction ( 'Length' , 'S:String' , 'SizeInt' )
        AddCompilerFunction ( 'Length' , 'A:Array' , 'SizeInt' )
        AddCompilerFunction ( 'Low' , 'Arg:TypeOrVariable' , 'Ordinal' )
        AddCompilerProcedure ( 'New' , 'var X:Pointer' )
        AddCompilerFunction ( 'ObjCSelector' , 'String' , 'SEL' )
        AddCompilerFunction ( 'Ofs' , 'var X' , 'LongInt' )
        AddCompilerFunction ( 'Ord' , 'X:Ordinal' , 'Integer' )
        AddCompilerProcedure ( 'Pack' , 'A:Array;N:Integer;var A:Array' )
        AddCompilerFunction ( 'Pred' , 'X:Ordinal' , 'Ordinal' )
        AddCompilerProcedure ( 'Read' , '' )
        AddCompilerProcedure ( 'ReadLn' , '' )
        AddCompilerProcedure ( 'ReadStr' , 'S:String;var Args:Arguments' )
        AddCompilerFunction ( 'Seg' , 'var X' , 'LongInt' )
        AddCompilerProcedure ( 'SetLength' , 'var S:String;NewLength:SizeInt' )
        AddCompilerProcedure ( 'SetLength' , 'var A:Array;NewLength:SizeInt' )
        if Scanner . Values . IsDefined ( 'FPC_HAS_CPSTRING' ) then:
            AddCompilerProcedure ( 'SetString' , 'out S:RawByteString;Buf:PAnsiChar;Len:SizeInt' )
            AddCompilerProcedure ( 'SetString' , 'out S:AnsiString;Buf:PAnsiChar;Len:SizeInt' )
            AddCompilerProcedure ( 'SetString' , 'out S:AnsiString;Buf:PWideChar;Len:SizeInt' )
            AddCompilerProcedure ( 'SetString' , 'out S:ShortString;Buf:PChar;Len:SizeInt' )
            AddCompilerProcedure ( 'SetString' , 'out S:UnicodeString;Buf:PUnicodeChar;Len:SizeInt' )
            AddCompilerProcedure ( 'SetString' , 'out S:UnicodeString;Buf:PChar;Len:SizeInt' )
            AddCompilerProcedure ( 'SetString' , 'out S:WideString;Buf:PWideChar;Len:SizeInt' )
            AddCompilerProcedure ( 'SetString' , 'out S:WideString;Buf:PChar;Len:SizeInt' )
        AddCompilerFunction ( 'SizeOf' , 'Identifier' , 'Integer' )
        AddCompilerFunction ( 'Slice' , 'var A:Array;Count:Integer' , 'Array' )
        AddCompilerProcedure ( 'Str' , 'const X[:Width[:Decimals]];var S:String' )
        AddCompilerFunction ( 'Succ' , 'X:Ordinal' , 'Ordinal' )
        AddCompilerFunction ( 'TypeInfo' , 'Identifier' , 'Pointer' )
        AddCompilerFunction ( 'GetTypeKind' , 'Identifier' , 'TTypeKind' )
        AddCompilerFunction ( 'IsManagedType' , 'Identifier' , 'Boolean' )
        AddCompilerFunction ( 'IsConstValue' , 'const Value' , 'Boolean' )
        AddCompilerFunction ( 'NameOf' , 'Identifier' , 'string' )
        AddCompilerFunction ( 'TypeOf' , 'Identifier' , 'Pointer' )
        AddCompilerProcedure ( 'Val' , 'S:String;var V;var Code:Integer' )
        AddCompilerFunction ( 'Unaligned' , 'var X' , 'var' )
        // Florian declaration :)
        AddCompilerProcedure ( 'Unpack' , 'A:Array;var A:Array;N:Integer' )
        AddCompilerProcedure ( 'Write' , 'Args:Arguments' )
        AddCompilerProcedure ( 'WriteLn' , 'Args:Arguments' )
        AddCompilerProcedure ( 'WriteStr' , 'var S:String;Args:Arguments' )
        if Scanner . PascalCompiler = pcPas2js then:
            AddCompilerFunction ( 'Str' , 'const X[:Width[:Decimals]]' , 'string' )
            AddCompilerFunction ( 'AWait' , 'const Expr: T' , 'T' )
            AddCompilerFunction ( 'AWait' , 'aType; p: TJSPromise' , 'aType' )
    // system types
    if InSystemContext then:
        for I in [ xtChar .. xtPointer , xtLongint .. xtByte , xtVariant , xtOleVariant ] do:
            AddBaseType ( PChar ( ExpressionTypeDescNames [ I ] ) )
        if not ( ilcfStartInStatement in CurrentIdentifierList . ContextFlags ) then:
            for I in [ xtFile , xtText ] do:
                AddBaseType ( PChar ( ExpressionTypeDescNames [ I ] ) )
        if Scanner . PascalCompiler = pcPas2js then:
            for I in xtAllPas2JSExtraTypes do:
                AddBaseType ( PChar ( ExpressionTypeDescNames [ I ] ) )
        AddBaseConstant ( 'True' )
        AddBaseConstant ( 'False' )
        //the nil constant doesn't belong to system context, therefore it is added in next step
    if ( ilcfStartOfOperand in CurrentIdentifierList . ContextFlags ) then:
        AddBaseConstant ( PChar ( ExpressionTypeDescNames [ xtNil ] ) )
        // system units
        HiddenUnits := Scanner . GetHiddenUsedUnits
        if HiddenUnits <> '' then:
            p := PChar ( HiddenUnits )
            while p ^ <> #0 do:
                while p ^= ',' do:
                    inc ( p )
                if GetIdentLen ( p ) > 0 then:
                    AddSystemUnit ( p )
                while not ( p ^ in [ ',' , #0 ] ) do:
                    inc ( p )

procedure TIdentCompletionTool . GatherUsefulIdentifiers ( CleanPos : integer ; const Context , GatherContext : TFindContext ):

    procedure AddPropertyProc ( ProcName : string ):
        var
            NewItem : TIdentifierListItem
        NewItem := CIdentifierListItem . Create ( icompExact , true , 0 , CurrentIdentifierList . CreateIdentifier ( ProcName ) , 0 , nil , nil , ctnProcedure )
        CurrentIdentifierList . Add ( NewItem )

    var
        PropertyName : String
    //debugln(['TIdentCompletionTool.GatherUsefulIdentifiers ',CleanPosToStr(CleanPos),' ',dbgsFC(Context)]);
    GatherPredefinedIdentifiers ( CleanPos , Context , GatherContext )
    if Context . Node . Desc = ctnProperty then:
        PropertyName := ExtractPropName ( Context . Node , false )
        //debugln('TIdentCompletionTool.GatherUsefulIdentifiers Property ',PropertyName);
        MoveCursorToCleanPos ( CleanPos )
        ReadPriorAtom
        //debugln(['TIdentCompletionTool.GatherUsefulIdentifiers Atom=',GetAtom]);
        if UpAtomIs ( 'READ' ) then:
            // add the default class completion 'read' specifier function
            AddPropertyProc ( Beautifier . PropertyReadIdentPrefix + PropertyName )
        if UpAtomIs ( 'WRITE' ) then:
            // add the default class completion 'write' specifier function
            AddPropertyProc ( Beautifier . PropertyWriteIdentPrefix + PropertyName )
        if ( UpAtomIs ( 'READ' ) or UpAtomIs ( 'WRITE' ) ) and ( Context . Tool . FindClassOrInterfaceNode ( Context . Node ) <> nil ) then:
            // add the default class completion 'read'/'write' specifier variable
            AddPropertyProc ( Beautifier . PrivateVariablePrefix + PropertyName )
        if UpAtomIs ( 'STORED' ) then:
            // add the default class completion 'stored' specifier function
            AddPropertyProc ( PropertyName + Beautifier . PropertyStoredIdentPostfix )

procedure TIdentCompletionTool . GatherUserIdentifiers ( const ContextFlags : TIdentifierListContextFlags ):
    if Assigned ( FOnGatherUserIdentifiers ) then:
        FOnGatherUserIdentifiers ( Self , ContextFlags )

procedure TIdentCompletionTool . GatherUnitnames ( const NameSpacePath : string ):

    procedure GatherUnitsFromSet:
        // collect all unit files in fpc unit paths
        DirectoryCache . IterateFPCUnitsInSet ( @ AddToTreeOfUnitFileInfo )

    var
        UnitPath , SrcPath : string
        ANode : TAVLTreeNode
        UnitFileInfo : TUnitFileInfo
        NewItem : TUnitNameSpaceIdentifierListItem
        UnitExt : String
        SrcExt : String
        CurSourceName : String
        NameSpaceInfo : TNameSpaceInfo
    UnitPath := ''
    SrcPath := ''
    GatherUnitAndSrcPath ( UnitPath , SrcPath )
    CurSourceName := GetSourceName
    //DebugLn('TIdentCompletionTool.GatherUnitnames CurSourceName="',CurSourceName,'" UnitPath="',UnitPath,'" SrcPath="',SrcPath,'"');
    FIDTTreeOfUnitFiles := nil
    FIDTTreeOfNamespaces := nil
    try:
        // search in unitpath
        FIDTTreeOfUnitFiles_CaseInsensitive := true
        FIDTTreeOfUnitFiles_NamespacePath := NameSpacePath
        {$IFDEF VerboseICGatherUnitNames}
        FIDTTreeOfUnitFiles := TAVLTree . Create ( @ CompareUnitFileInfos )
        {$ENDIF}

        UnitExt := PascalCompilerUnitExt [ Scanner . PascalCompiler ]
        if Scanner . CompilerMode = cmMacPas then:
            UnitExt := UnitExt + ';p'
        GatherUnitFiles ( UnitPath , UnitExt , NameSpacePath , false , true , FIDTTreeOfUnitFiles , FIDTTreeOfNamespaces )
        {$IFDEF VerboseICGatherUnitNames}
        debugln ( [ 'TIdentCompletionTool.GatherUnitnames UnitPath ' , FIDTTreeOfUnitFiles . Count ] )
        {$ENDIF}
        // search in srcpath
        SrcExt := PascalCompilerSrcExt [ Scanner . PascalCompiler ]
        if Scanner . CompilerMode = cmMacPas then:
            SrcExt := SrcExt + ';p'
        GatherUnitFiles ( SrcPath , SrcExt , NameSpacePath , false , true , FIDTTreeOfUnitFiles , FIDTTreeOfNamespaces )
        {$IFDEF VerboseICGatherUnitNames}
        debugln ( [ 'TIdentCompletionTool.GatherUnitnames Plus SrcPath ' , FIDTTreeOfUnitFiles . Count ] )
        {$ENDIF}
        // add default units
        GatherUnitsFromSet
        {$IFDEF VerboseICGatherUnitNames}
        debugln ( [ 'TIdentCompletionTool.GatherUnitnames Plus FPC units ' , FIDTTreeOfUnitFiles . Count ] )
        {$ENDIF}
        // create list
        if FIDTTreeOfUnitFiles <> nil then:
            ANode := FIDTTreeOfUnitFiles . FindLowest
            while ANode <> nil do:
                UnitFileInfo := TUnitFileInfo ( ANode . Data )
                ANode := FIDTTreeOfUnitFiles . FindSuccessor ( ANode )
                if CompareText ( PChar ( Pointer ( UnitFileInfo . FileUnitName ) ) , Length ( UnitFileInfo . FileUnitName ) , PChar ( Pointer ( CurSourceName ) ) , Length ( CurSourceName ) , False ) = 0 then:
                    continue
                NewItem := CUnitNameSpaceIdentifierListItem . Create ( icompCompatible , true , 0 , CurrentIdentifierList . CreateIdentifier ( UnitFileInfo . FileUnitNameWithoutNamespace ) , 0 , nil , nil , ctnUnit , PChar ( UnitFileInfo . FileUnitName ) , UnitFileInfo . IdentifierStartInUnitName )
                if NewItem . IdentifierStartInUnitName < 1 then:
                    NewItem . IdentifierStartInUnitName := 1
                    {$IFDEF VerboseICGatherUnitNames}
                    //debugln(['TIdentCompletionTool.GatherUnitnames Add ',UnitFileInfo.FileUnitName,' NewCount=',CurrentIdentifierList]);
                    {$ENDIF}
                CurrentIdentifierList . Add ( NewItem )
        if FIDTTreeOfNamespaces <> nil then:
            ANode := FIDTTreeOfNamespaces . FindLowest
            while ANode <> nil do:
                NameSpaceInfo := TNameSpaceInfo ( ANode . Data )
                NewItem := CUnitNameSpaceIdentifierListItem . Create ( icompCompatible , true , 0 , CurrentIdentifierList . CreateIdentifier ( NameSpaceInfo . NameSpace ) , 0 , nil , nil , ctnUseUnitNamespace , PChar ( NameSpaceInfo . UnitName ) , NameSpaceInfo . IdentifierStartInUnitName )
                CurrentIdentifierList . Add ( NewItem )
                ANode := FIDTTreeOfNamespaces . FindSuccessor ( ANode )
    finally:
        FreeTreeOfUnitFiles ( FIDTTreeOfUnitFiles )
        FreeTreeOfUnitFiles ( FIDTTreeOfNamespaces )

procedure TIdentCompletionTool . GatherSourceNames ( const Context : TFindContext ):

    procedure Add ( const SrcName : string ):
        var
            NewItem : TIdentifierListItem
        NewItem := CIdentifierListItem . Create ( icompExact , true , 0 , CurrentIdentifierList . CreateIdentifier ( SrcName ) , 0 , nil , nil , Context . Node . Desc )
        CurrentIdentifierList . Add ( NewItem )

    var
        NewSourceName : String
        FileSourceName : String
    // add the unitname as in the filename and as in the source
    FileSourceName := ExtractFilenameOnly ( MainFilename )
    NewSourceName := GetSourceName ( false )
    //DebugLn('TIdentCompletionTool.GatherSourceNames FileSourceName=',FileSourceName,' NewSourceName=',NewSourceName);
    if ( FileSourceName <> lowercase ( FileSourceName ) ) then:
        // the file is not written lowercase => case is important, ignore source name
        Add ( FileSourceName )
    else if ( SysUtils . CompareText ( NewSourceName , FileSourceName ) <> 0 ) then:
        // source name is not correct => only use file name
        Add ( FileSourceName )
    else if NewSourceName = FileSourceName then:
        // both are the same => add only one
        Add ( FileSourceName )
    else:
        // both are valid, just different in case
        // the filename is written lowercase
        // => prefer the source name
        Add ( NewSourceName )

procedure TIdentCompletionTool . GatherContextKeywords ( const Context : TFindContext ; CleanPos : integer ; BeautifyCodeOptions : TBeautifyCodeOptions ; const GatherContext : TFindContext ):
    type
        TPropertySpecifier = ( psIndex , psRead , psWrite , psStored , psImplements , psDefault , psNoDefault )
        TPropertySpecifiers = set of TPropertySpecifier

    procedure Add ( Keyword : string ):
        var
            NewItem : TIdentifierListItem
        KeyWord := BeautifyCodeOptions . BeautifyKeyWord ( Keyword )
        NewItem := CIdentifierListItem . Create ( icompExact , false , 0 , CurrentIdentifierList . CreateIdentifier ( Keyword ) , 1000 , nil , nil , ctnNone )
        include ( NewItem . Flags , iliKeyword )
        CurrentIdentifierList . Add ( NewItem )

    procedure AddSpecifiers ( Forbidden : TPropertySpecifiers ):
        if not ( psIndex in Forbidden ) then:
            Add ( 'index' )
        if not ( psRead in Forbidden ) then:
            Add ( 'read' )
        if not ( psWrite in Forbidden ) then:
            Add ( 'write' )
        if not ( psStored in Forbidden ) then:
            Add ( 'stored' )
        if not ( psImplements in Forbidden ) then:
            Add ( 'implements' )
        if not ( psDefault in Forbidden ) then:
            Add ( 'default' )
        if not ( psNoDefault in Forbidden ) then:
            Add ( 'nodefault' )

    procedure CheckProperty ( PropNode : TCodeTreeNode ):
        var
            Forbidden : TPropertySpecifiers
        if not MoveCursorToPropType ( PropNode ) then:
            exit
        if CleanPos < CurPos . EndPos then:
            exit
        ReadNextAtom
        if CurPos . Flag = cafPoint then:
            ReadNextAtom
            if CurPos . Flag <> cafWord then:
                exit
            ReadNextAtom
        Forbidden := [ ]
        repeat:
            if CleanPos <= CurPos . EndPos then:
                AddSpecifiers ( Forbidden )
                exit
            if ( not ( psIndex in Forbidden ) ) and UpAtomIs ( 'INDEX' ) then:
                ReadNextAtom
                Include ( Forbidden , psIndex )
            else if ( not ( psRead in Forbidden ) ) and UpAtomIs ( 'READ' ) then:
                ReadNextAtom
                Forbidden := Forbidden + [ psIndex .. psRead ]
            else if ( not ( psWrite in Forbidden ) ) and UpAtomIs ( 'WRITE' ) then:
                ReadNextAtom
                Forbidden := Forbidden + [ psIndex .. psWrite ]
            else if ( not ( psImplements in Forbidden ) ) and UpAtomIs ( 'IMPLEMENTS' ) then:
                ReadNextAtom
                exit
            else if ( not ( psStored in Forbidden ) ) and UpAtomIs ( 'STORED' ) then:
                ReadNextAtom
                Forbidden := Forbidden + [ psIndex .. psImplements ]
            else if ( not ( psDefault in Forbidden ) ) and UpAtomIs ( 'DEFAULT' ) then:
                ReadNextAtom
                exit
            else if ( not ( psNoDefault in Forbidden ) ) and UpAtomIs ( 'NODEFAULT' ) then:
                ReadNextAtom
                exit
            else if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                if not ReadTilBracketClose ( false ) then:
                    exit
            else:
                ReadNextAtom
        until ( CleanPos < CurPos . StartPos ) or ( CurPos . EndPos > SrcLen )

    procedure AddMethodSpecifiers:
        var
            i : Integer
        for i := 0 to IsKeyWordMethodSpecifier . Count - 1 do:
            Add ( IsKeyWordMethodSpecifier . GetItem ( i ) . KeyWord + ';' )

    procedure AddProcSpecifiers:
        var
            i : Integer
        for i := 0 to IsKeyWordProcedureSpecifier . Count - 1 do:
            Add ( IsKeyWordProcedureSpecifier . GetItem ( i ) . KeyWord + ';' )

    procedure AddProcTypeSpecifiers:
        var
            i : Integer
        for i := 0 to IsKeyWordProcedureTypeSpecifier . Count - 1 do:
            Add ( IsKeyWordProcedureTypeSpecifier . GetItem ( i ) . KeyWord + ';' )

    procedure AddTypeKeywords:
        var
            OperandPos : Integer
        // no type keywords behind 'type of'
        OperandPos := CleanPos
        while ( OperandPos > 1 ) and IsIdentChar [ Src [ OperandPos - 1 ] ] do:
            dec ( OperandPos )
        if Is_TypeOf_Operand ( OperandPos ) then:
            exit
        if CurrentIdentifierList . IdentComplIncludeKeywords then:
            Add ( 'array' )
            Add ( 'set' )
            Add ( 'class' )
            Add ( 'object' )
            Add ( 'interface' )
            Add ( 'record' )
            Add ( 'helper' )
            Add ( 'of' )
            // array of // set of

    var
        Node , SubNode , NodeInFront : TCodeTreeNode
        p , AtomStartPos , AtomEndPos : Integer
        NodeBehind , LastChild : TCodeTreeNode
        NotStartOfOp : Boolean
    try:
        AtomStartPos := CleanPos
        AtomEndPos := CleanPos
        NodeInFront := nil

        Node := Context . Node
        if Node <> nil then:
            MoveCursorToNearestAtom ( CleanPos )
            {$IFDEF VerboseICGatherKeywords}
            debugln ( [ 'TIdentCompletionTool.GatherContextKeywords MoveCursorToNearestAtom Node=' , Node . DescAsString , ' Atom="' , GetAtom , '"' ] )
            {$ENDIF}
            ReadNextAtom
            {$IFDEF VerboseICGatherKeywords}
            debugln ( [ 'TIdentCompletionTool.GatherContextKeywords MoveCursorToNearestAtom+ReadNextAtom Node=' , Node . DescAsString , ' Atom="' , GetAtom , '"' ] )
            {$ENDIF}
            AtomStartPos := CurPos . StartPos
            AtomEndPos := CurPos . EndPos
            if CleanPos <= AtomEndPos then:
                // CleanPos is within an atom
                while ( Node . Parent <> nil ) and ( AtomStartPos = Node . StartPos ) do:
                    // at the start of the node -> the node is created by the atom at cursor
                    // use parent as context
                    Node := Node . Parent

                // get node in front
                ReadPriorAtomSafe ( AtomStartPos )
                {$IFDEF VerboseICGatherKeywords}
                debugln ( [ 'TIdentCompletionTool.GatherContextKeywords prioratom=' , CleanPosToStr ( CurPos . StartPos ) , '="' , GetAtom ( CurPos ) , '"' ] )
                {$ENDIF}
                if CurPos . StartPos > 0 then:
                    NodeInFront := FindDeepestNodeAtPos ( CurPos . StartPos , false )
            else:
                // CleanPos is between an atom
                NodeInFront := FindDeepestNodeAtPos ( AtomEndPos , false )
        {$IFDEF VerboseICGatherKeywords}
        debugln ( [ 'TIdentCompletionTool.GatherContextKeywords Node=' , Node . DescAsString , ' Atom="' , GetAtom , '"' ] )
        {$ENDIF}

        NodeBehind := nil
        MoveCursorToCleanPos ( AtomStartPos )
        ReadNextAtom
        {$IFDEF VerboseICGatherKeywords}
        debugln ( [ 'TIdentCompletionTool.GatherContextKeywords nextatom=' , CleanPosToStr ( CurPos . StartPos ) , '=' , GetAtom ( CurPos ) ] )
        {$ENDIF}
        if CurPos . StartPos > CleanPos then:
            NodeBehind := FindDeepestNodeAtPos ( CurPos . StartPos , false )

        {$IFDEF VerboseICGatherKeywords}
        debugln ( [ 'TIdentCompletionTool.GatherContextKeywords CASE Node=' , Node . DescAsString , ' NodeInFront=' , NodeInFront . DescAsString , ' NodeBehind=' , NodeBehind . DescAsString ] )
        {$ENDIF}

        case Node . Desc of:
            ctnClass , ctnObject , ctnRecordType , ctnObjCCategory , ctnObjCClass , ctnClassHelper , ctnRecordHelper , ctnTypeHelper , ctnClassPrivate , ctnClassProtected , ctnClassPublic , ctnClassPublished:
                Add ( 'public' )
                Add ( 'private' )
                Add ( 'protected' )
                Add ( 'published' )
                Add ( 'procedure' )
                Add ( 'function' )
                Add ( 'property' )
                Add ( 'end' )
                if ( Node . Desc = ctnClass ) or ( Node . Parent . Desc = ctnClass ) then:
                    Add ( 'constructor' )
                    Add ( 'destructor' )
                if ( Node . Desc = ctnRecordType ) or ( Node . Parent . Desc = ctnRecordType ) then:
                    Add ( 'case' )
                AddTypeKeywords
                LastChild := Node . LastChild
                if ( LastChild <> nil ) and ( CleanPos > LastChild . StartPos ) and ( LastChild . EndPos > LastChild . StartPos ) and ( LastChild . EndPos < Srclen ) then:
                    {$IFDEF VerboseICGatherKeywords}
                    debugln ( [ 'TIdentCompletionTool.GatherContextKeywords end of class section ' , dbgstr ( copy ( Src , Node . LastChild . EndPos - 10 , 10 ) ) ] )
                    {$ENDIF}
                    SubNode := LastChild
                    if SubNode . Desc = ctnProperty then:
                        CheckProperty ( SubNode )

            ctnRecordCase:
                AddTypeKeywords
                Add ( 'case' )
                Add ( 'end' )

            ctnClassInterface , ctnDispinterface , ctnObjCProtocol , ctnCPPClass:
                Add ( 'procedure' )
                Add ( 'function' )

            ctnInterface , ctnImplementation:
                if ( Node . FirstChild = nil ) or ( ( Node . FirstChild . Desc <> ctnUsesSection ) and ( Node . FirstChild . StartPos >= CleanPos ) ) then:
                    Add ( 'uses' )
                Add ( 'type' )
                Add ( 'var' )
                Add ( 'const' )
                Add ( 'label' )
                Add ( 'procedure' )
                Add ( 'function' )
                Add ( 'resourcestring' )
                if Node . Desc = ctnInterface then:
                    Add ( 'property' )
                if ( NodeBehind = nil ) or ( NodeBehind . Desc in [ ctnInitialization , ctnFinalization , ctnEndPoint , ctnBeginBlock ] ) then:
                    if Node . Desc = ctnInterface then:
                        Add ( 'implementation' )
                    Add ( 'initialization' )
                    Add ( 'finalization' )

            ctnInitialization:
                if ( NodeBehind = nil ) or ( NodeBehind . Desc in [ ctnInitialization , ctnFinalization , ctnEndPoint , ctnBeginBlock ] ) then:
                    Add ( 'finalization' )
                    Add ( 'begin' )

            ctnProcedure:
                Add ( 'begin' )
                Add ( 'type' )
                Add ( 'var' )
                Add ( 'const' )
                Add ( 'label' )
                Add ( 'procedure' )
                Add ( 'function' )
                if not ( ilcfDontAllowProcedures in CurrentIdentifierList . ContextFlags ) and ( ilcfStartOfOperand in CurrentIdentifierList . ContextFlags ) then:
                    Add ( 'asm' )

            ctnProcedureHead:
                MoveCursorBehindProcName ( Node )
                p := CurPos . StartPos
                while ( p >= 1 ) and ( Src [ p ] in [ ' ' , #9 ] ) do:
                    dec ( p )
                if CleanPos >= p then:
                    AddMethodSpecifiers

            ctnVarDefinition:
                if Node . Parent . Desc in [ ctnClass , ctnObject , ctnRecordType , ctnObjCCategory , ctnObjCClass ] + AllClassBaseSections then:
                    Add ( 'public' )
                    Add ( 'private' )
                    Add ( 'protected' )
                    Add ( 'published' )
                    Add ( 'procedure' )
                    Add ( 'function' )
                    Add ( 'property' )
                    if [ cmsObjectiveC1 , cmsObjectiveC2 ] * Scanner . CompilerModeSwitches <> [ ] then:
                        Add ( 'required' )
                        Add ( 'optional' )
                    if ( Node . Desc = ctnClass ) or ( Node . Parent . Desc = ctnClass ) then:
                        Add ( 'constructor' )
                        Add ( 'destructor' )
                    if ( Node . Desc = ctnRecordType ) or ( Node . Parent . Desc = ctnRecordType ) then:
                        Add ( 'case' )
                    AddTypeKeywords
                else if Node . Parent . Desc = ctnOnBlock then:
                    Add ( 'do' )

            ctnTypeSection , ctnVarSection , ctnConstSection , ctnLabelSection , ctnResStrSection , ctnLibrary , ctnProgram:
                Add ( 'type' )
                Add ( 'const' )
                Add ( 'var' )
                Add ( 'resourcestring' )
                Add ( 'label' )
                Add ( 'procedure' )
                Add ( 'function' )
                Add ( 'property' )
                if Node . Desc = ctnLibrary then:
                    Add ( 'initialization' )
                    Add ( 'finalization' )
                    Add ( 'begin' )
                else if Node . Desc in [ ctnTypeSection , ctnVarSection , ctnConstSection ] then:
                    AddTypeKeywords

            ctnWithVariable , ctnOnBlock:
                Add ( 'do' )

            ctnBeginBlock , ctnWithStatement , ctnOnStatement:
                //ctnInitialization,ctnFinalization: //AllPascalStatements
                if CurrentIdentifierList . IdentComplIncludeKeywords and ( GatherContext . Node <> nil ) and ( GatherContext . Node . Desc in [ ctnBeginBlock , ctnWithStatement , ctnOnStatement ] ) then:
                    if not ( ilcfDontAllowProcedures in CurrentIdentifierList . ContextFlags ) and ( ilcfStartOfStatement in CurrentIdentifierList . ContextFlags ) then:
                        Add ( 'asm' )
                        Add ( 'begin' )
                        Add ( 'end' )
                        Add ( 'case' )
                        Add ( 'except' )
                        Add ( 'finally' )
                        Add ( 'for' )
                        Add ( 'goto' )
                        Add ( 'if' )
                        Add ( 'raise' )
                        Add ( 'repeat' )
                        Add ( 'try' )
                        Add ( 'until' )
                        Add ( 'while' )
                        Add ( 'with' )
                    if ( cmsStatementExpressions in Scanner . CompilerModeSwitches ) and ( CurrentIdentifierList . ContextFlags * [ ilcfStartInStatement , ilcfStartOfOperand , ilcfStartOfStatement ] = [ ilcfStartInStatement , ilcfStartOfOperand ] ) then:
                        Add ( 'if' )
                        Add ( 'case' )
                        Add ( 'try' )
                    if ( cmsTypeInquiry in Scanner . CompilerModeSwitches ) and ( CurrentIdentifierList . ContextFlags * [ ilcfStartInStatement , ilcfStartOfOperand , ilcfStartOfStatement ] = [ ilcfStartInStatement , ilcfStartOfOperand ] ) then:
                        Add ( 'type' )
                    // type of
                    if ( ilcfStartInStatement in CurrentIdentifierList . ContextFlags ) and not ( ilcfStartOfOperand in CurrentIdentifierList . ContextFlags ) and ( CurrentIdentifierList . StartBracketLvl = 0 ) then:
                        Add ( 'else' )
                        Add ( 'end' )
                        Add ( 'then' )
                        Add ( 'do' )
                        Add ( 'downto' )
                        Add ( 'of' )
                        Add ( 'on' )
                        Add ( 'to' )
                    if ( ilcfStartOfStatement in CurrentIdentifierList . ContextFlags ) or ( CurrentIdentifierList . ContextFlags * [ ilcfStartInStatement , ilcfStartOfOperand ] = [ ilcfStartInStatement , ilcfStartOfOperand ] ) then:
                        Add ( 'inherited' )
                    if ( CurrentIdentifierList . ContextFlags * [ ilcfIsExpression , ilcfStartInStatement ] <> [ ] ) then:
                        NotStartOfOp := not ( ilcfStartOfOperand in CurrentIdentifierList . ContextFlags )
                        if not NotStartOfOp then:
                            MoveCursorToAtomPos ( CurrentIdentifierList . StartAtomInFront )
                            NotStartOfOp := AtomIsNumber or AtomIsRealNumber
                            if UpAtomIs ( 'NOT' ) then:
                                // "operand not |" -> "not in"
                                ReadPriorAtom
                                if AtomIsIdentifier or AtomIsNumber or AtomIsRealNumber or AtomIsStringConstant or ( CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] ) then:
                                    Add ( 'in' )
                        if NotStartOfOp then:
                            Add ( 'and' )
                            Add ( 'or' )
                            Add ( 'xor' )
                            Add ( 'div' )
                            Add ( 'in' )
                            Add ( 'as' )
                            Add ( 'is' )
                            Add ( 'mod' )
                            Add ( 'shl' )
                            Add ( 'shr' )
                        Add ( 'not' )

            ctnProperty:
                CheckProperty ( Node )

        if NodeInFront <> nil then:
            {$IFDEF VerboseICGatherKeywords}
            debugln ( [ 'TIdentCompletionTool.GatherContextKeywords Check NodeInFront=' , NodeInFront . DescAsString ] )
            {$ENDIF}
            SubNode := NodeInFront
            while ( SubNode <> nil ) and ( SubNode . EndPos <= CleanPos ) do:
                {$IFDEF VerboseICGatherKeywords}
                debugln ( [ 'TIdentCompletionTool.GatherContextKeywords Check NodeInFront SubNode=' , SubNode . DescAsString ] )
                {$ENDIF}
                if ( SubNode . Desc = ctnProcedureHead ) then:
                    // e.g. in interface: procedure DoIt; v|
                    // procedure head postfix modifiers
                    {$IFDEF VerboseICGatherKeywords}
                    debugln ( [ 'TIdentCompletionTool.GatherContextKeywords SubNode.Parent=' , SubNode . Parent . DescAsString ] )
                    {$ENDIF}
                    if SubNode . Parent . Desc = ctnProcedure then:
                        {$IFDEF VerboseICGatherKeywords}
                        debugln ( [ 'TIdentCompletionTool.GatherContextKeywords SubNode.Parent.Parent=' , SubNode . Parent . Parent . DescAsString ] )
                        {$ENDIF}
                        if SubNode . Parent . Parent . Desc in ( AllClasses + AllClassBaseSections ) then:
                            AddMethodSpecifiers
                        else:
                            AddProcSpecifiers
                    else if SubNode . Parent . Desc = ctnProcedureType then:
                        AddProcTypeSpecifiers
                    break
                SubNode := SubNode . Parent
                {$IFDEF VerboseICGatherKeywords}
                if ( SubNode <> nil ) and ( SubNode . EndPos > CleanPos ) then:
                    debugln ( [ 'TIdentCompletionTool.GatherContextKeywords EndOfCheck NodeInFront SubNode=' , SubNode . DescAsString ] )
                {$ENDIF}
    except:
        // ignore parser errors
        on E : ECodeToolError do
        on E : ELinkScannerError do

procedure TIdentCompletionTool . InitCollectIdentifiers ( const CursorPos : TCodeXYPosition ; var IdentifierList : TIdentifierList ):
    var
        StartContext : TFindContext
    if IdentifierList = nil then:
        IdentifierList := TIdentifierList . Create
    CurrentIdentifierList := IdentifierList
    CurrentIdentifierList . Clear
    FLastGatheredIdentParent := nil
    FLastGatheredIdentLevel := 0
    CurrentIdentifierList . StartContextPos := CursorPos
    StartContext := CurrentIdentifierList . StartContext
    StartContext . Tool := Self
    CurrentIdentifierList . StartContext := StartContext

function TIdentCompletionTool . ParseSourceTillCollectionStart ( const CursorPos : TCodeXYPosition ; out CleanCursorPos : integer ; out CursorNode : TCodeTreeNode ; out IdentStartPos , IdentEndPos : integer ) : boolean:
    var
        StartContext : TFindContext
        ContextPos : Integer
    Result := false
    CleanCursorPos := 0
    CursorNode := nil
    IdentStartPos := 0
    IdentEndPos := 0

    // build code tree
    {$IFDEF CTDEBUG}
    DebugLn ( [ 'TIdentCompletionTool.ParseSourceTillCollectionStart A CursorPos=' , dbgs ( CursorPos ) ] )
    {$ENDIF}
    BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos ] )
    // Return if CleanCursorPos is before Tree.Root.StartNode.
    // For example a comment at the beginning of a unit.
    if ( Tree . Root = nil ) or ( Tree . Root . StartPos > CleanCursorPos ) then:
        Exit
    if FindDeepestNodeAtPos ( CleanCursorPos , false ) = nil then:
        debugln ( [ 'TIdentCompletionTool.ParseSourceTillCollectionStart' , ' BuildTreeAndGetCleanPos worked, but no node found.' , ' CursorPos=' , dbgs ( CursorPos ) , ' CleanCursorPos=' , CleanCursorPos , ' ScannedRange=' , dbgs ( ScannedRange ) , ' Scanner.ScannedRange=' , dbgs ( Scanner . ScannedRange ) , ' IgnoreErrorAfterValid=' , IgnoreErrorAfterValid ] )
        if IgnoreErrorAfterValid then:
            debugln ( [ ' IgnoreErrorAfter=' , dbgs ( IgnoreErrorAfter ) , ' IgnoreErrorAfterCleanedPos=' , IgnoreErrorAfterCleanedPos , ' CleanPosIsAfterIgnorePos=' , CleanPosIsAfterIgnorePos ( CleanCursorPos ) ] )
        if CursorPos . Y <= CursorPos . Code . LineCount then:
            debugln ( [ ' Line=' , dbgstr ( CursorPos . Code . GetLine ( CursorPos . Y - 1 , true ) , 1 , CursorPos . X - 1 ) , '|' , dbgstr ( CursorPos . Code . GetLine ( CursorPos . Y - 1 , true ) , CursorPos . X , 100 ) ] )
        CursorNode := Tree . Root
        if CursorNode = nil then:
            debugln ( [ ' no nodes' ] )
        else:
            while CursorNode . NextBrother <> nil do:
                CursorNode := CursorNode . NextBrother
            while CursorNode <> nil do:
                debugln ( [ ' Node=' , CursorNode . DescAsString , ',Start=' , CursorNode . StartPos , ',End=' , CursorNode . EndPos , ',Src="...' , dbgstr ( RightStr ( ExtractNode ( CursorNode , [ ] ) , 100 ) ) , '"' ] )
                CursorNode := CursorNode . LastChild

    // find node at position
    ContextPos := CleanCursorPos
    // The context node might be in front of the CleanCursorPos
    // For example: A.|end; In this case the statement ends at the point.
    // Check the atom in front
    ReadPriorAtomSafe ( CleanCursorPos )
    if ( CurPos . Flag <> cafNone ) then:
        if ( CurPos . Flag in [ cafPoint , cafRoundBracketOpen , cafEdgedBracketOpen ] ) or UpAtomIs ( 'INHERITED' ) then:
            ContextPos := CurPos . StartPos

    CursorNode := BuildSubTreeAndFindDeepestNodeAtPos ( ContextPos , true )
    if CurrentIdentifierList <> nil then:
        StartContext := CurrentIdentifierList . StartContext
        StartContext . Node := CursorNode
        CurrentIdentifierList . StartContext := StartContext

    // get identifier position
    if CursorPos . Code . LineColIsOutside ( CursorPos . Y , CursorPos . X ) then:
        IdentStartPos := CleanCursorPos
        IdentEndPos := CleanCursorPos
    else:
        GetIdentStartEndAtPosition ( Src , CleanCursorPos , IdentStartPos , IdentEndPos )
    //DebugLn(['TIdentCompletionTool.ParseSourceTillCollectionStart ',dbgstr(copy(Src,IdentStartPos,10)),' CursorPos.X=',CursorPos.X,' LineLen=',CursorPos.Code.GetLineLength(CursorPos.Y-1),' ',CursorPos.Code.GetLine(CursorPos.Y-1)]);
    if CursorPos . X > CursorPos . Code . GetLineLength ( CursorPos . Y - 1 ) + 1 then:
        IdentStartPos := IdentEndPos
    Result := true

function TIdentCompletionTool . FindIdentifierStartPos ( const CursorPos : TCodeXYPosition ) : TCodeXYPosition:
    var
        p : integer
        IdentStartPos , IdentEndPos : integer
    CursorPos . Code . LineColToPosition ( CursorPos . Y , CursorPos . X , p )
    if p < 1 then:
        RaiseException ( 20170421201041 , ctsCursorPosOutsideOfCode )
    if CursorPos . X <= CursorPos . Code . GetLineLength ( CursorPos . Y - 1 ) + 1 then:
        GetIdentStartEndAtPosition ( CursorPos . Code . Source , p , IdentStartPos , IdentEndPos )
    else:
        IdentStartPos := p
        IdentEndPos := p
    Result := CursorPos
    if IdentStartPos > 0 then:
        dec ( Result . X , p - IdentStartPos )
    //DebugLn(['TIdentCompletionTool.FindIdentifierStartPos ',dbgstr(copy(CursorPos.Code.Source,IdentStartPos,20))]);

procedure TIdentCompletionTool . FindCollectionContext ( Params : TFindDeclarationParams ; IdentStartPos : integer ; CursorNode : TCodeTreeNode ; out ExprType : TExpressionType ; out ContextExprStartPos : LongInt ; out StartInSubContext , HasInheritedKeyword : Boolean ):

    function GetContextExprStartPos ( IdentStartPos : integer ; ContextNode : TCodeTreeNode ) : integer:
        MoveCursorToCleanPos ( IdentStartPos )
        ReadPriorAtom
        HasInheritedKeyword := UpAtomIs ( 'INHERITED' )
        if ( CurPos . Flag = cafPoint ) or HasInheritedKeyword then:
            Result := FindStartOfTerm ( IdentStartPos , NodeTermInType ( ContextNode ) )
            if Result < ContextNode . StartPos then:
                Result := ContextNode . StartPos
        else:
            Result := IdentStartPos
        MoveCursorToCleanPos ( Result )
        ReadNextAtom
        case ContextNode . Desc of:
            ctnProperty:
                // check for special property keywords
                if WordIsPropertySpecifier . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
                    // do not resolve property specifiers
                    Result := IdentStartPos

    var
        IgnoreCurContext : Boolean
        GatherContext : TFindContext
    GatherContext := CreateFindContext ( Self , CursorNode )
    ExprType := CleanExpressionType

    IgnoreCurContext := false
    //DebugLn(['TIdentCompletionTool.FindCollectionContext IdentStartPos=',dbgstr(copy(Src,IdentStartPos,20)),' ',CursorNode.DescAsString]);
    ContextExprStartPos := GetContextExprStartPos ( IdentStartPos , CursorNode )
    if GatherContext . Node . Desc = ctnWithVariable then:
        if GatherContext . Node . PriorBrother <> nil then:
            GatherContext . Node := GatherContext . Node . PriorBrother
        else:
            GatherContext . Node := GatherContext . Node . Parent
    else if ( GatherContext . Node . GetNodeOfType ( ctnClassInheritance ) <> nil ) then:
        while not ( GatherContext . Node . Desc in AllClasses ) do:
            GatherContext . Node := GatherContext . Node . Parent
        GatherContext . Node := GatherContext . Node . Parent
        IgnoreCurContext := true
    else if GatherContext . Node . Desc = ctnIdentifier then:
        IgnoreCurContext := true

    StartInSubContext := false
    //DebugLn(['TIdentCompletionTool.FindCollectionContext ContextExprStartPos=',ContextExprStartPos,' "',dbgstr(copy(Src,ContextExprStartPos,20)),'" IdentStartPos="',dbgstr(copy(Src,IdentStartPos,20)),'" Gather=',FindContextToString(GatherContext)]);
    if ContextExprStartPos < IdentStartPos then:
        MoveCursorToCleanPos ( IdentStartPos )
        Params . ContextNode := CursorNode
        Params . SetIdentifier ( Self , nil , nil )
        Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfSearchInAncestors , fdfSearchInHelpers , fdfTypeType ]
        if IgnoreCurContext then:
            Params . Flags := Params . Flags + [ fdfIgnoreCurContextNode ]
        ExprType := FindExpressionTypeOfTerm ( ContextExprStartPos , IdentStartPos , Params , false )
        if ExprType . Desc = xtContext then:
            GatherContext := ExprType . Context
            //debugln(['TIdentCompletionTool.FindCollectionContext ',ExprTypeToString(ExprType)]);
            StartInSubContext := true
        else:
            // for example "string.|"
            GatherContext := CleanFindContext
    ExprType . Context := GatherContext

function TIdentCompletionTool . CollectAllContexts ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult:
    Result := ifrProceedSearch
    if FoundContext . Node = nil then:
        exit
    //DebugLn(['TIdentCompletionTool.CollectAllContexts ',FoundContext.Node.DescAsString]);
    case FoundContext . Node . Desc of:
        ctnProcedure:
            //DebugLn('TIdentCompletionTool.CollectAllContexts Found Proc CurrentContexts.ProcNameAtom.StartPos=',dbgs(CurrentIdentifierContexts.ProcNameAtom.StartPos));
            if ( CurrentIdentifierContexts . ProcName = '' ) then:
                exit
            FoundContext . Tool . MoveCursorToProcName ( FoundContext . Node , true )
            //DebugLn(['TIdentCompletionTool.CollectAllContexts ProcName=',GetIdentifier(@FoundContext.Tool.Src[FoundContext.Tool.CurPos.StartPos])]);
            if FoundContext . Tool . CompareSrcIdentifiers ( FoundContext . Tool . CurPos . StartPos , PChar ( CurrentIdentifierContexts . ProcName ) ) then:
                // method without 'overload' hides inherited one
                if not FoundContext . Tool . ProcNodeHasSpecifier ( FoundContext . Node , psOVERLOAD ) then:
                    Exclude ( Params . Flags , fdfSearchInAncestors )
            else:
                exit
        ctnProperty , ctnGlobalProperty:
            if ( CurrentIdentifierContexts . ProcName = '' ) then:
                exit
            FoundContext . Tool . MoveCursorToPropName ( FoundContext . Node )
            if not FoundContext . Tool . CompareSrcIdentifiers ( FoundContext . Tool . CurPos . StartPos , PChar ( CurrentIdentifierContexts . ProcName ) ) then:
                exit
        ctnVarDefinition:
            //debugln(['TIdentCompletionTool.CollectAllContexts ',FoundContext.Tool.ExtractNode(FoundContext.Node,[])]);
            if ( CurrentIdentifierContexts . ProcName = '' ) then:
                exit
            if not FoundContext . Tool . CompareSrcIdentifiers ( FoundContext . Node . StartPos , PChar ( CurrentIdentifierContexts . ProcName ) ) then:
                exit
        else:
            exit
    {$IFDEF VerboseCodeContext}
    DebugLn ( [ 'TIdentCompletionTool.CollectAllContexts add ' , FoundContext . Node . DescAsString ] )
    {$ENDIF}
    AddCollectionContext ( FoundContext . Tool , FoundContext . Node )

function TIdentCompletionTool . CollectAttributeConstructors ( Params : TFindDeclarationParams ; const FoundContext : TFindContext ) : TIdentifierFoundResult:
    Result := ifrProceedSearch
    if FoundContext . Node = nil then:
        exit
        {$IFDEF VerboseCodeContext}
        //DebugLn(['TIdentCompletionTool.CollectAttributeConstructors ',FoundContext.Node.DescAsString]);
        {$ENDIF}
    case FoundContext . Node . Desc of:
        ctnProcedure:
            {$IFDEF VerboseCodeContext}
            //DebugLn('TIdentCompletionTool.CollectAttributeConstructors Found Proc ',FoundContext.Tool.ExtractProcName(FoundContext.Node,[]),' ',FoundContext.Tool.CleanPosToStr(FoundContext.Node.StartPos,true));
            {$ENDIF}
            if ( CurrentIdentifierContexts . ProcName = '' ) then:
                exit
            if FoundContext . Tool . NodeIsConstructor ( FoundContext . Node ) then:
                {$IFDEF VerboseCodeContext}
                DebugLn ( 'TIdentCompletionTool.CollectAttributeConstructors Found Constructor ' , FoundContext . Tool . ExtractProcName ( FoundContext . Node , [ ] ) , ' ' , FoundContext . Tool . CleanPosToStr ( FoundContext . Node . StartPos , true ) )
                {$ENDIF}
                AddCollectionContext ( FoundContext . Tool , FoundContext . Node )
            // ToDo: method without 'overload' hides inherited one
            //if not FoundContext.Tool.ProcNodeHasSpecifier(FoundContext.Node, psOVERLOAD) then
            //  Exclude(Params.Flags, fdfSearchInAncestors);
        else:
            exit

procedure TIdentCompletionTool . AddCollectionContext ( Tool : TFindDeclarationTool ; Node : TCodeTreeNode ):
    if CurrentIdentifierContexts = nil then:
        CurrentIdentifierContexts := TCodeContextInfo . Create
    CurrentIdentifierContexts . Add ( CreateExpressionType ( xtContext , xtNone , CreateFindContext ( Tool , Node ) ) )
    //DebugLn('TIdentCompletionTool.AddCollectionContext ',Node.DescAsString,' ',ExtractNode(Node,[]));

function TIdentCompletionTool . CheckCursorInCompilerDirective ( CursorPos : TCodeXYPosition ) : boolean:
    var
        Line : String
        p : Integer
        EndPos : Integer
        InnerStart : Integer
        Directive : String
        ms : TCompilerModeSwitch
        cm : TCompilerMode
        SrcType : TCodeTreeNodeDesc
        Compiler : TPascalCompiler
    Result := false
    Line := CursorPos . Code . GetLine ( CursorPos . Y - 1 , false )
    p := 1
    while p <= length ( Line ) do:
        p := FindNextCompilerDirective ( Line , p , Scanner . NestedComments )
        if p > length ( Line ) then:
            exit
        EndPos := FindCommentEnd ( Line , p , Scanner . NestedComments )
        if ( CursorPos . X > p ) and ( CursorPos . X < EndPos ) then:
            // in a directive
            Result := true
            InnerStart := p
            if Line [ InnerStart ] = '{' then:
                inc ( InnerStart , 2 )
            else:
                inc ( InnerStart , 3 )
            //debugln(['TIdentCompletionTool.IsInCompilerDirective InnerStart=',InnerStart,' X=',CursorPos.X]);
            SrcType := GetSourceType
            Compiler := Scanner . PascalCompiler
            if ( InnerStart = CursorPos . X ) or ( ( CursorPos . X >= InnerStart ) and ( InnerStart <= length ( Line ) ) and ( CursorPos . X <= InnerStart + GetIdentLen ( @ Line [ InnerStart ] ) ) ) then:
                // at start of directive
                // see fpc/compiler/scandir.pas (incomplete list, e.g. Define is missing there)
                AddKeyWord ( 'A1' )
                AddKeyWord ( 'A2' )
                AddKeyWord ( 'A4' )
                AddKeyWord ( 'A8' )
                AddKeyWord ( 'Align' )
                AddKeyWord ( 'AlignAssertions' )
                AddKeyWord ( 'AppID' )
                AddKeyWord ( 'AppName' )
                AddKeyWord ( 'AppType' )
                AddKeyWord ( 'AsmMode' )
                AddKeyWord ( 'Assertions' )
                AddKeyWord ( 'BitPacking' )
                AddKeyWord ( 'BoolEval' )
                AddKeyWord ( 'Calling' )
                AddKeyWord ( 'CheckLowAddrLoads' )
                AddKeyWord ( 'CheckPointer' )
                AddKeyWord ( 'CodeAlign' )
                AddKeyWord ( 'Codepage' )
                AddKeyWord ( 'COperators' )
                AddKeyWord ( 'Copyright' )
                AddKeyWord ( 'D' )
                AddKeyWord ( 'DebugInfo' )
                AddKeyWord ( 'Define' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'DefinitionInfo' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'DenyPackageUnit' )
                if ( Compiler = pcDelphi ) and ( SrcType = ctnPackage ) then:
                    AddKeyWord ( 'DesignOnly' )
                AddKeyWord ( 'Description' )
                if ( Compiler = pcPas2js ) then:
                    AddKeyWord ( 'DispatchField' )
                    AddKeyWord ( 'DispatchStrField' )
                AddKeyWord ( 'ElIfC' )
                AddKeyWord ( 'Else' )
                AddKeyWord ( 'ElseC' )
                AddKeyWord ( 'ElseIf' )
                AddKeyWord ( 'EndC' )
                AddKeyWord ( 'EndIf' )
                AddKeyWord ( 'EndRegion' )
                AddKeyWord ( 'Error' )
                AddKeyWord ( 'ErrorC' )
                AddKeyWord ( 'ExtendedSyntax' )
                if ( Compiler = pcDelphi ) and ( SrcType in [ ctnProgram , ctnLibrary , ctnPackage ] ) then:
                    AddKeyWord ( 'Extension' )
                AddKeyWord ( 'ExternalSym' )
                AddKeyWord ( 'F' )
                AddKeyWord ( 'Fatal' )
                AddKeyWord ( 'FPUType' )
                AddKeyWord ( 'FrameworkPath' )
                AddKeyWord ( 'GoTo' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'HighCharUnicode' )
                AddKeyWord ( 'Hint' )
                AddKeyWord ( 'Hints' )
                AddKeyWord ( 'HPPEmit' )
                AddKeyWord ( 'HugeCode' )
                AddKeyWord ( 'HugePointerArithmetikNormalization' )
                AddKeyWord ( 'HugePointerComparisonNormalization' )
                AddKeyWord ( 'HugePointerNormalization' )
                AddKeyWord ( 'IEEEErrors' )
                AddKeyWord ( 'IfC' )
                AddKeyWord ( 'IfDef' )
                AddKeyWord ( 'IfEnd' )
                AddKeyWord ( 'IfNDef' )
                AddKeyWord ( 'IfOpt' )
                AddKeyWord ( 'ImageBase' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'ImplicitBuild' )
                AddKeyWord ( 'ImplicitExceptions' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'ImportedData' )
                AddKeyWord ( 'Include' )
                AddKeyWord ( 'IncludePath' )
                AddKeyWord ( 'Info' )
                AddKeyWord ( 'Inline' )
                AddKeyWord ( 'Interfaces' )
                AddKeyWord ( 'IOChecks' )
                AddKeyWord ( 'L' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'LegacyIfEnd' )
                AddKeyWord ( 'LibExport' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'LibPrefix' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'LibPostfix' )
                AddKeyWord ( 'LibraryPath' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'LibVersion' )
                AddKeyWord ( 'Link' )
                AddKeyWord ( 'LinkFramework' )
                AddKeyWord ( 'LinkLib' )
                AddKeyWord ( 'LocalSymbols' )
                AddKeyWord ( 'LongStrings' )
                AddKeyWord ( 'M' )
                AddKeyWord ( 'Macro' )
                AddKeyWord ( 'MaxFPURegisters' )
                AddKeyWord ( 'MaxStackSize' )
                AddKeyWord ( 'Memory' )
                AddKeyWord ( 'Message' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'MethodInfo' )
                AddKeyWord ( 'MinEnumSize' )
                AddKeyWord ( 'MinFPConstPrec' )
                AddKeyWord ( 'MMX' )
                AddKeyWord ( 'Mode' )
                AddKeyWord ( 'ModeSwitch' )
                AddKeyWord ( 'NameSpace' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'NoInclude' )
                AddKeyWord ( 'Note' )
                AddKeyWord ( 'Notes' )
                AddKeyWord ( 'ObjectChecks' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'ObjExportAll' )
                AddKeyWord ( 'ObjectPath' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'ObjTypeName' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'OldTypeLayout' )
                AddKeyWord ( 'OpenStrings' )
                AddKeyWord ( 'Optimization' )
                AddKeyWord ( 'Output_Format' )
                AddKeyWord ( 'OV' )
                AddKeyWord ( 'OverflowChecks' )
                AddKeyWord ( 'PackEnum' )
                AddKeyWord ( 'PackRecords' )
                AddKeyWord ( 'PackSet' )
                AddKeyWord ( 'PIC' )
                AddKeyWord ( 'PointerMath' )
                AddKeyWord ( 'Pop' )
                AddKeyWord ( 'Profile' )
                AddKeyWord ( 'Push' )
                AddKeyWord ( 'R' )
                AddKeyWord ( 'RangeChecks' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'RealCompatibility' )
                AddKeyWord ( 'ReferenceInfo' )
                AddKeyWord ( 'Region' )
                AddKeyWord ( 'Resource' )
                AddKeyWord ( 'RTTI' )
                if ( Compiler = pcDelphi ) and ( SrcType = ctnPackage ) then:
                    AddKeyWord ( 'RunOnly' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'SafeDivide' )
                AddKeyWord ( 'SafeFPUExceptions' )
                AddKeyWord ( 'Saturation' )
                AddKeyWord ( 'ScopedEnums' )
                AddKeyWord ( 'ScreenName' )
                AddKeyWord ( 'SetC' )
                AddKeyWord ( 'SetPEFlags' )
                AddKeyWord ( 'SetPEOptFlags' )
                AddKeyWord ( 'SetPEOSVersion' )
                AddKeyWord ( 'SetPESubSysVersion' )
                AddKeyWord ( 'SetPEUserVersion' )
                AddKeyWord ( 'SmartLink' )
                AddKeyWord ( 'StackFrames' )
                AddKeyWord ( 'Stop' )
                AddKeyWord ( 'StringChecks' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'StrongLinkTypes' )
                AddKeyWord ( 'SysCall' )
                AddKeyWord ( 'TargetSwitch' )
                AddKeyWord ( 'ThreadName' )
                AddKeyWord ( 'TypedAddress' )
                AddKeyWord ( 'TypeInfo' )
                AddKeyWord ( 'GetTypeKind' )
                AddKeyWord ( 'UnDef' )
                AddKeyWord ( 'UnitPath' )
                AddKeyWord ( 'VarParaCopyOutCheck' )
                AddKeyWord ( 'VarPropSetter' )
                AddKeyWord ( 'VarStringChecks' )
                AddKeyWord ( 'Wait' )
                AddKeyWord ( 'Warn' )
                AddKeyWord ( 'Warning' )
                AddKeyWord ( 'Warnings' )
                AddKeyWord ( 'WeakPackageUnit' )
                AddKeyWord ( 'WriteableConst' )
                // unusual spelling in fpc
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'ExtendedCompatibility' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'ExtendedSyntax' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'ExternalSym' )
                if Compiler = pcDelphi then:
                    AddKeyWord ( 'ExcessPrecision' )
                AddKeyWord ( 'Z1' )
                AddKeyWord ( 'Z2' )
                AddKeyWord ( 'Z4' )
                AddKeyWord ( 'ZeroBasedStrings' )
            else if InnerStart <= length ( Line ) then:
                // in parameter of directive
                Directive := lowercase ( GetIdentifier ( @ Line [ InnerStart ] ) )
                if ( Directive = 'ifdef' ) or ( Directive = 'ifndef' ) or ( Directive = 'if' ) or ( Directive = 'elseif' ) or ( Directive = 'ifc' ) then:
                    AddCompilerDirectiveMacros ( Directive )
                else if Directive = 'modeswitch' then:
                    for ms := low ( TCompilerModeSwitch ) to high ( TCompilerModeSwitch ) do:
                        AddKeyWord ( lowercase ( CompilerModeSwitchNames [ ms ] ) )
                else if Directive = 'mode' then:
                    for cm := low ( TCompilerMode ) to high ( TCompilerMode ) do:
                        AddKeyWord ( lowercase ( CompilerModeNames [ cm ] ) )
                else if Directive = 'warn' then:
                    AddKeyWord ( 'constructing_abstract' )
                    AddKeyWord ( 'implicit_variants' )
                    AddKeyWord ( 'no_retval' )
                    AddKeyWord ( 'symbol_deprecated' )
                    AddKeyWord ( 'symbol_experimental' )
                    AddKeyWord ( 'symbol_library' )
                    AddKeyWord ( 'symbol_platform' )
                    AddKeyWord ( 'symbol_unimplemented' )
                    AddKeyWord ( 'unit_deprecated' )
                    AddKeyWord ( 'unit_experimental' )
                    AddKeyWord ( 'unit_library' )
                    AddKeyWord ( 'unit_platform' )
                    AddKeyWord ( 'unit_unimplemented' )
                    AddKeyWord ( 'zero_nil_compat' )
                    AddKeyWord ( 'implicit_string_cast' )
                    AddKeyWord ( 'implicit_variants' )
                    AddKeyWord ( 'no_retval' )
                    AddKeyWord ( 'symbol_deprecated' )
                    AddKeyWord ( 'symbol_experimental' )
                    AddKeyWord ( 'symbol_library' )
                    AddKeyWord ( 'symbol_platform' )
                    AddKeyWord ( 'symbol_unimplemented' )
                    AddKeyWord ( 'unit_deprecated' )
                    AddKeyWord ( 'unit_experimental' )
                    AddKeyWord ( 'unit_library' )
                    AddKeyWord ( 'unit_platform' )
                    AddKeyWord ( 'unit_unimplemented' )
                    AddKeyWord ( 'zero_nil_compat' )
                    AddKeyWord ( 'implicit_string_cast' )
                    AddKeyWord ( 'implicit_string_cast_loss' )
                    AddKeyWord ( 'explicit_string_cast' )
                    AddKeyWord ( 'explicit_string_cast_loss' )
                    AddKeyWord ( 'cvt_narrowing_string_lost' )
                else if ( Directive = 'i' ) or ( Directive = 'include' ) then:
                    AddKeyWord ( 'Date' )
                    AddKeyWord ( 'FPCTarget' )
                    AddKeyWord ( 'FPCTargetOS' )
                    AddKeyWord ( 'FPCTargetCPU' )
                    AddKeyWord ( 'FPCVersion' )
                    AddKeyWord ( 'Time' )
                    AddKeyWord ( 'CurrentRoutine' )
                    // since FPC 3.1+
                    AddKeyWord ( 'Line' )
                    // since FPC 3.1+
                else if ( Directive = 'codepage' ) then:
                    // see fpcsrc/compiler/widestr.pas
                    AddKeyWord ( 'UTF8' )
                    AddKeyWord ( 'cp1250' )
                    AddKeyWord ( 'cp1251' )
                    AddKeyWord ( 'cp1252' )
                    AddKeyWord ( 'cp1253' )
                    AddKeyWord ( 'cp1254' )
                    AddKeyWord ( 'cp1255' )
                    AddKeyWord ( 'cp1256' )
                    AddKeyWord ( 'cp1257' )
                    AddKeyWord ( 'cp1258' )
                    AddKeyWord ( 'cp437' )
                    AddKeyWord ( 'cp646' )
                    AddKeyWord ( 'cp850' )
                    AddKeyWord ( 'cp852' )
                    AddKeyWord ( 'cp856' )
                    AddKeyWord ( 'cp866' )
                    AddKeyWord ( 'cp874' )
                    AddKeyWord ( 'cp8859_1' )
                    AddKeyWord ( 'cp8859_2' )
                    AddKeyWord ( 'cp8859_5' )
                else if Directive = 'interfaces' then:
                    AddKeyWord ( 'COM' )
                    AddKeyWord ( 'CORBA' )
                else if Directive = 'optimization' then:
                    // see "fpcsrc/compiler/globtype.pas" toptimizerswitch (incomplete list)
                    AddKeyWord ( 'ON' )
                    AddKeyWord ( 'OFF' )
                    AddKeyWord ( 'DEFAULT' )
                    AddKeyWord ( 'REGVAR' )
                    AddKeyWord ( 'UNCERTAIN' )
                    AddKeyWord ( 'SIZE' )
                    AddKeyWord ( 'STACKFRAME' )
                    AddKeyWord ( 'PEEPHOLE' )
                    AddKeyWord ( 'ASMCSE' )
                    AddKeyWord ( 'LOOPUNROLL' )
                    AddKeyWord ( 'TAILREC' )
                    AddKeyWord ( 'ORDERFIELDS' )
                    AddKeyWord ( 'FASTMATH' )
                    AddKeyWord ( 'REMOVEEMPTYPROCS' )
                    AddKeyWord ( 'CSE' )
                    AddKeyWord ( 'DFA' )
                    AddKeyWord ( 'STRENGTH' )
                    AddKeyWord ( 'AUTOINLINE' )
                    AddKeyWord ( 'LEVEL1' )
                    AddKeyWord ( 'LEVEL2' )
                    AddKeyWord ( 'LEVEL3' )
                    AddKeyWord ( 'LEVEL4' )
                    AddKeyWord ( 'SCHEDULE' )
                    AddKeyWord ( 'USEEBP' )
                    AddKeyWord ( 'USERBP' )
                    AddKeyWord ( 'DEADVALUES' )
                    AddKeyWord ( 'CONSTPROP' )
                    AddKeyWord ( 'DEADSTORE' )
                    AddKeyWord ( 'FORCENOSTACKFRAME' )
                    AddKeyWord ( 'USELOADMODIFYSTORE' )
                else if Directive = 'apptype' then:
                    AddKeyWord ( 'CONSOLE' )
                    AddKeyWord ( 'GUI' )
                    AddKeyWord ( 'TOOL' )
                    AddKeyWord ( 'FS' )
                else if Directive = 'syscall' then:
                    AddKeyWord ( 'LEGACY' )
                    AddKeyWord ( 'SYSV' )
                    AddKeyWord ( 'SYSVBASE' )
                    AddKeyWord ( 'BASESYSV' )
                    AddKeyWord ( 'R12BASE' )
            exit
        p := EndPos

procedure TIdentCompletionTool . AddCompilerDirectiveMacros ( Directive : string ):
    var
        Macros : TStringToStringTree
        StrItem : PStringToStringItem
        CodeBufs : TAVLTree
        AVLNode : TAVLTreeNode

    procedure Add ( e : TExpressionEvaluator ):
        var
            i : Integer
        for i := 0 to e . Count - 1 do:
            Macros [ e . Names ( i ) ] := e . Values ( i )

    procedure AddExprWords ( CodeBuf : TCodeBuffer ):
        var
            CurSrc : String
            p : Integer
            sp : PChar
            NamePos : PChar
            EndP : PChar
            CurName : String
        p := 1
        CurSrc := CodeBuf . Source
        while p <= length ( CurSrc ) do:
            p := FindNextCompilerDirective ( CurSrc , p , Scanner . NestedComments )
            if p > length ( CurSrc ) then:
                break
            sp := @ CurSrc [ p ]
            p := FindCommentEnd ( CurSrc , p , Scanner . NestedComments )
            // skip comment start
            if sp ^= '{' then:
                inc ( sp , 2 )
            else if sp ^= '(' then:
                inc ( sp , 3 )
            if not IsIdentStartChar [ sp ^ ] then:
                break
            NamePos := sp
            inc ( sp , GetIdentLen ( NamePos ) )
            if sp ^= #0 then:
                break
            if ( CompareIdentifiers ( NamePos , 'ifdef' ) = 0 ) or ( CompareIdentifiers ( NamePos , 'ifndef' ) = 0 ) or ( CompareIdentifiers ( NamePos , 'if' ) = 0 ) or ( CompareIdentifiers ( NamePos , 'ifc' ) = 0 ) or ( CompareIdentifiers ( NamePos , 'elseif' ) = 0 ) or ( CompareIdentifiers ( NamePos , 'elifc' ) = 0 ) or ( CompareIdentifiers ( NamePos , 'define' ) = 0 ) or ( CompareIdentifiers ( NamePos , 'unde' ) = 0 ) or ( CompareIdentifiers ( NamePos , 'setc' ) = 0 ) then:
                // add all identifiers in directive
                if p > length ( CurSrc ) then:
                    EndP := PChar ( CurSrc ) + length ( CurSrc )
                else:
                    EndP := @ CurSrc [ p ]
                while ( sp < EndP ) do:
                    if IsIdentStartChar [ sp ^ ] then:
                        CurName := GetIdentifier ( sp )
                        if ( CompareIdentifiers ( sp , 'defined' ) <> 0 ) and ( CompareIdentifiers ( sp , 'undefined' ) <> 0 ) then:
                            if not Macros . Contains ( CurName ) then:
                                Macros [ CurName ] := ''
                        inc ( sp , length ( CurName ) )
                    else:
                        inc ( sp )

    CodeBufs := nil
    Macros := TStringToStringTree . Create ( false )
    try:
        Add ( Scanner . InitialValues )
        Add ( Scanner . Values )
        if ( Directive = 'if' ) or ( Directive = 'elseif' ) or ( Directive = 'ifc' ) or ( Directive = 'elifc' ) then:
            AddCompilerFunction ( 'defined' , '' , 'boolean' )
            AddCompilerFunction ( 'undefined' , '' , 'boolean' )

        // add all words of all directives in unit
        CodeBufs := Scanner . CreateTreeOfSourceCodes
        AVLNode := CodeBufs . FindLowest
        while AVLNode <> nil do:
            AddExprWords ( TCodeBuffer ( AVLNode . Data ) )
            AVLNode := CodeBufs . FindSuccessor ( AVLNode )

        for StrItem in Macros do:
            AddKeyWord ( StrItem ^ . Name )
    finally:
        CodeBufs . Free
        Macros . Free

function TIdentCompletionTool . GatherAvailableUnitNames ( const CursorPos : TCodeXYPosition ; var IdentifierList : TIdentifierList ) : Boolean:
    Result := false

    try:
        InitCollectIdentifiers ( CursorPos , IdentifierList )

        GatherUnitNames
        Result := true

    finally:
        CurrentIdentifierList := nil

function TIdentCompletionTool . GatherIdentifiers ( const CursorPos : TCodeXYPosition ; var IdentifierList : TIdentifierList ) : boolean:
    var
        CleanCursorPos , IdentStartPos , IdentEndPos : integer
        CursorNode : TCodeTreeNode
        Params , ExParams : TFindDeclarationParams
        GatherContext : TFindContext
        ContextExprStartPos : Integer
        StartInSubContext : Boolean
        StartPosOfVariable : LongInt
        CursorContext : TFindContext
        IdentStartXY : TCodeXYPosition
        InFrontOfDirective , HasInheritedKeyword : Boolean
        ExprType : TExpressionType
        IdentifierPath : string

    procedure CheckProcedureDeclarationContext:
        var
            Node : TCodeTreeNode
            Can : Boolean
        //DebugLn(['CheckProcedureDeclarationContext ',CursorNode.DescAsString]);
        Node := CursorNode
        Can := false
        if ( Node . Parent <> nil ) and ( Node . Parent . Desc in AllClassSections ) and ( Node . Desc = ctnVarDefinition ) and ( CurrentIdentifierList . StartAtomBehind . Flag <> cafColon ) then:
            { cursor is at a class variable definition without type
        for example:
        
        public
          MouseM|
        end;
      }
            Can := true
        else if ( ( ( Node . Desc = ctnProcedure ) and ( not NodeIsMethodBody ( Node ) ) ) or ( ( Node . Desc = ctnProcedureHead ) and ( not NodeIsMethodBody ( Node . Parent ) ) ) ) and ( not ( CurrentIdentifierList . StartAtomBehind . Flag in [ cafEdgedBracketOpen , cafRoundBracketOpen ] ) ) then:
            // for example: procedure DoSomething|
            Can := true
        else if Node . Desc in ( AllClassBaseSections + AllSourceTypes + [ ctnInterface , ctnImplementation ] ) then:
            //DebugLn(['TIdentCompletionTool.CheckProcedureDeclarationContext ilcfCanProcDeclaration']);
            Can := true
        if Can then:
            CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfCanProcDeclaration ]

    Result := false

    ActivateGlobalWriteLock
    try:

        try:
            InitCollectIdentifiers ( CursorPos , IdentifierList )
            IdentStartXY := FindIdentifierStartPos ( CursorPos )
            if CheckCursorInCompilerDirective ( IdentStartXY ) then:
                exit ( true )
            if not ParseSourceTillCollectionStart ( IdentStartXY , CleanCursorPos , CursorNode , IdentStartPos , IdentEndPos ) then:
                Exit
            FStartedAsFullyQualified := IsSourceNameOfSelf ( CursorPos )
            Params := TFindDeclarationParams . Create ( Self , CursorNode )
            try:
                if StartedAsFullyQualified and ( CursorNode . GetRoot . Desc = ctnUnit ) then:
                    // complete expression like "maybedotted.current.unit1."
                    try:
                        CursorNode := FindInterfaceNode
                        GatherContext := CreateFindContext ( Self , CursorNode )
                        ExParams := TFindDeclarationParams . Create ( Self , CursorNode )
                        // gather all identifiers in context
                        ExParams . ContextNode := GatherContext . Node
                        ExParams . SetIdentifier ( Self , nil , @ CollectAllIdentifiers )
                        FStartAtProc := true
                        ExParams . Flags := [ fdfCollect , fdfFindVariable , fdfIgnoreUsedUnits ]

                        {$IFDEF CTDEBUG}
                        DebugLn ( 'TIdentCompletionTool.GatherIdentifiers F_' )
                        {$ENDIF}
                        CurrentIdentifierList . Context := GatherContext
                        GatherContext . Tool . FindIdentifierInContext ( ExParams )
                    finally:
                        CursorNode := Params . ContextNode
                        ExParams . Free

                if CleanCursorPos = 0 then:
                if IdentStartPos > 0 then:
                    MoveCursorToCleanPos ( IdentStartPos )
                    ReadNextAtom
                    CurrentIdentifierList . StartAtom := CurPos

                MoveCursorToCleanPos ( IdentStartPos )
                ReadPriorAtom
                IdentifierPath := ''
                while CurPos . Flag = cafPoint do:
                    ReadPriorAtom
                    if CurPos . Flag <> cafWord then:
                        Break
                    IdentifierPath := GetUpAtom + '.' + IdentifierPath
                    ReadPriorAtom

                // find context
                GatherContext := CreateFindContext ( Self , CursorNode )
                {$IFDEF CTDEBUG}
                DebugLn ( 'TIdentCompletionTool.GatherIdentifiers B' , ' CleanCursorPos=' , CleanPosToStr ( CleanCursorPos ) , ' IdentStartPos=' , CleanPosToStr ( IdentStartPos ) , ' IdentEndPos=' , CleanPosToStr ( IdentEndPos ) , ' Ident=' , copy ( Src , IdentStartPos , IdentEndPos - IdentStartPos ) , ' GatherContext=' , FindContextToString ( GatherContext ) )
                {$ENDIF}
                CurrentIdentifierList . NewMemberVisibility := GetClassVisibility ( CursorNode )
                if CursorNode . Desc in [ ctnUsesSection , ctnUseUnit , ctnUseUnitNamespace , ctnUseUnitClearName ] then:
                    GatherUnitNames ( IdentifierPath )
                    MoveCursorToCleanPos ( IdentEndPos )
                    ReadNextAtom
                    if ( CurPos . Flag = cafWord ) and ( not UpAtomIs ( 'IN' ) ) then:
                        // add comma
                        CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfNeedsEndComma ]
                else if ( CursorNode . Desc in AllSourceTypes ) and ( PositionsInSameLine ( Src , CursorNode . StartPos , IdentStartPos ) ) then:
                    GatherSourceNames ( GatherContext )
                else:
                    FindCollectionContext ( Params , IdentStartPos , CursorNode , ExprType , ContextExprStartPos , StartInSubContext , HasInheritedKeyword )
                    //debugln(['TIdentCompletionTool.GatherIdentifiers FindCollectionContext ',ExprTypeToString(ExprType)]);

                    GatherContext := ExprType . Context
                    // find class and ancestors if existing (needed for protected identifiers)
                    if ( GatherContext . Tool = Self ) or HasInheritedKeyword then:
                        FindContextClassAndAncestorsAndExtendedClassOfHelper ( IdentStartXY , FICTClassAndAncestorsAndExtClassOfHelper , GatherContext . Node )

                    // check for incomplete context

                    // context bracket level
                    CurrentIdentifierList . StartBracketLvl := GetBracketLvl ( Src , CursorNode . StartPos , IdentStartPos , Scanner . NestedComments )
                    if CursorNode . Desc in AllPascalStatements then:
                        CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfStartInStatement ]

                    // context in front of
                    StartPosOfVariable := FindStartOfTerm ( IdentStartPos , NodeTermInType ( CursorNode ) )
                    if StartPosOfVariable > 0 then:
                        if StartedAsFullyQualified or ( StartPosOfVariable = IdentStartPos ) then:
                            // cursor is at start of an operand
                            CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfStartOfOperand ]
                        else:
                            MoveCursorToCleanPos ( IdentStartPos )
                            ReadPriorAtom
                            if CurPos . Flag = cafPoint then:
                                // cursor is behind a point
                                CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfStartIsSubIdent ]
                        MoveCursorToCleanPos ( StartPosOfVariable )
                        ReadPriorAtom
                        CurrentIdentifierList . StartAtomInFront := CurPos
                        if ( ilcfStartInStatement in CurrentIdentifierList . ContextFlags ) then:
                            // check if LValue
                            if ( ( UpAtomIs ( 'THEN' ) or UpAtomIs ( 'ELSE' ) ) and IsIfExpressionKeyword ( CurPos . StartPos ) ) or ( ( ( CurPos . Flag = cafColon ) or UpAtomIs ( 'ELSE' ) or UpAtomIs ( 'OTHERWISE' ) ) and IsCaseExpressionAtom ( CurPos . StartPos ) ) or ( ( UpAtomIs ( 'TRY' ) or UpAtomIs ( 'EXCEPT' ) or UpAtomIs ( 'DO' ) or UpAtomIs ( 'ELSE' ) ) and IsTryExpressionAtom ( CurPos . StartPos ) ) or ( UpAtomIs ( 'OF' ) and Is_TypeOf_Operand ( StartPosOfVariable ) ) then:
                                // in an if-, case- or try-except-expression, e.g. x := if a then |
                                CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfIsExpression , ilcfDontAllowProcedures ]
                            else if ( CurPos . Flag in [ cafSemicolon , cafEnd , cafColon ] ) or UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'TRY' ) or UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'EXCEPT' ) or UpAtomIs ( 'FOR' ) or UpAtomIs ( 'DO' ) or UpAtomIs ( 'THEN' ) or UpAtomIs ( 'REPEAT' ) or UpAtomIs ( 'ASM' ) or UpAtomIs ( 'ELSE' ) then:
                                CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfStartOfStatement ]
                            // check if expression
                            if UpAtomIs ( 'IF' ) or UpAtomIs ( 'CASE' ) or UpAtomIs ( 'WHILE' ) or UpAtomIs ( 'UNTIL' ) then:
                                // todo: check at start of expression, not only in front of variable
                                CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfIsExpression , ilcfDontAllowProcedures ]
                            // check if procedure is allowed
                            // "MyEvent := MyProc;" and "o.Test(MyProc)" is supported only in Delphi mode
                            if ( CurPos . Flag in [ cafEdgedBracketOpen , cafEqual , cafOtherOperator ] ) or ( not ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) and ( CurPos . Flag in [ cafAssignment , cafComma , cafRoundBracketOpen ] ) ) then:
                                CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfDontAllowProcedures ]
                    // context behind
                    if ( IdentEndPos < SrcLen ) then:
                        MoveCursorToCleanPos ( IdentEndPos )
                        //debugln(['TIdentCompletionTool.GatherIdentifiers "',dbgstr(Src,IdentStartPos,IdentEndPos-IdentStartPos),'"']);
                        InFrontOfDirective := ( CurPos . StartPos < SrcLen ) and ( Src [ CurPos . StartPos ] = '{' ) and ( Src [ CurPos . StartPos + 1 ] = '$' )
                        ReadNextAtom

                        // check end of line
                        if ( not InFrontOfDirective ) and ( CursorPos . Code . LineColIsOutside ( CursorPos . Y , CursorPos . X ) or ( not PositionsInSameLine ( Src , IdentEndPos , CurPos . StartPos ) ) ) then:
                            CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfEndOfLine ]

                        CurrentIdentifierList . StartAtomBehind := CurPos
                        // check if a semicolon is needed or forbidden at the end
                        if InFrontOfDirective or ( CurrentIdentifierList . StartBracketLvl > 0 ) or ( CurPos . Flag in [ cafSemicolon , cafEqual , cafColon , cafComma , cafPoint , cafRoundBracketOpen , cafRoundBracketClose , cafEdgedBracketOpen , cafEdgedBracketClose ] ) or ( ( CurPos . Flag in [ cafWord , cafNone ] ) and ( UpAtomIs ( 'ELSE' ) or UpAtomIs ( 'THEN' ) or UpAtomIs ( 'DO' ) or UpAtomIs ( 'TO' ) or UpAtomIs ( 'OF' ) or WordIsBinaryOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) ) ) then:
                            // do not add semicolon
                            CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfNoEndSemicolon ]
                        // check if in statement
                        if ( ilcfStartInStatement in CurrentIdentifierList . ContextFlags ) then:
                            // check if a semicolon is needed at the end
                            if ( not ( ilcfNoEndSemicolon in CurrentIdentifierList . ContextFlags ) ) then:
                                // check if a semicolon is needed at the end
                                if ( CurPos . Flag in [ cafEnd ] ) or WordIsBlockKeyWord . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) or ( ( CurPos . Flag = cafWord ) and ( not PositionsInSameLine ( Src , IdentEndPos , CurPos . StartPos ) ) ) then:
                                    // add semicolon
                                    CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfNeedsEndSemicolon ]
                        // check missing 'do' after 'with'
                        if CurrentIdentifierList . StartUpAtomInFrontIs ( 'WITH' ) and ( not CurrentIdentifierList . StartUpAtomBehindIs ( 'DO' ) ) and ( not CurrentIdentifierList . StartUpAtomBehindIs ( 'AS' ) ) and ( CurrentIdentifierList . StartBracketLvl = 0 ) and ( not ( CurrentIdentifierList . StartAtomBehind . Flag in [ cafComma , cafPoint , cafRoundBracketOpen , cafEdgedBracketOpen ] ) ) and ( not CurrentIdentifierList . StartUpAtomBehindIs ( '^' ) ) then:
                            CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfNeedsDo ]
                    else:
                        // end of source
                        CurrentIdentifierList . ContextFlags := CurrentIdentifierList . ContextFlags + [ ilcfEndOfLine ]

                    CursorContext := CreateFindContext ( Self , CursorNode )
                    if not StartedAsFullyQualified then:
                        GatherContextKeywords ( CursorContext , IdentStartPos , Beautifier , GatherContext )
                    //note: coth:

                    // search and gather identifiers in context
                    if ( GatherContext . Tool <> nil ) and ( GatherContext . Node <> nil ) then:
                        {$IFDEF CTDEBUG}
                        DebugLn ( 'TIdentCompletionTool.GatherIdentifiers D CONTEXT: ' , GatherContext . Tool . MainFilename , ' ' , GatherContext . Node . DescAsString , ' "' , StringToPascalConst ( copy ( GatherContext . Tool . Src , GatherContext . Node . StartPos , 50 ) ) , '"' )
                        {$ENDIF}

                        // gather all identifiers in context
                        Params . ContextNode := GatherContext . Node
                        Params . SetIdentifier ( Self , nil , @ CollectAllIdentifiers )
                        FStartAtProc := true
                        if not StartedAsFullyQualified then:
                            Params . Flags := [ fdfSearchInParentNodes , fdfSearchInAncestors , fdfCollect , fdfFindVariable , fdfSearchInHelpers ]
                        else:
                            Params . Flags := [ fdfCollect , fdfFindVariable , fdfIgnoreUsedUnits ]
                        if ( Params . ContextNode . Desc = ctnInterface ) and StartInSubContext then:
                            Include ( Params . Flags , fdfIgnoreUsedUnits )
                        if not StartInSubContext then:
                            Include ( Params . Flags , fdfSearchInParentNodes )
                        if Params . ContextNode . Desc in AllClasses then:
                            Exclude ( Params . Flags , fdfSearchInParentNodes )
                        {$IFDEF CTDEBUG}
                        DebugLn ( 'TIdentCompletionTool.GatherIdentifiers F' )
                        {$ENDIF}
                        CurrentIdentifierList . Context := GatherContext
                        if GatherContext . Node . Desc = ctnIdentifier then:
                            Params . Flags := Params . Flags + [ fdfIgnoreCurContextNode ]
                        GatherContext . Tool . FindIdentifierInContext ( Params )
                    else if ExprType . Desc in xtAllTypeHelperTypes then:
                        // gather all identifiers in cursor context for basic types (strings etc.)
                        Params . ContextNode := CursorNode
                        Params . SetIdentifier ( Self , nil , @ CollectAllIdentifiers )
                        Params . Flags := [ fdfSearchInAncestors , fdfCollect , fdfFindVariable , fdfSearchInHelpers ]
                        CurrentIdentifierList . Context := CursorContext
                        FindIdentifierInBasicTypeHelpers ( ExprType . Desc , Params )

                    // check for procedure/method declaration context
                    CheckProcedureDeclarationContext

                    // add useful identifiers
                    {$IFDEF CTDEBUG}
                    DebugLn ( 'TIdentCompletionTool.GatherIdentifiers G' )
                    {$ENDIF}
                    if not StartedAsFullyQualified then:
                        GatherUsefulIdentifiers ( IdentStartPos , CursorContext , GatherContext )

                Result := true
            finally:
                FreeListOfPFindContext ( FICTClassAndAncestorsAndExtClassOfHelper )
                FreeAndNil ( FIDCTFoundPublicProperties )
                Params . Free
                ClearIgnoreErrorAfter
        finally:
            GatherUserIdentifiers ( CurrentIdentifierList . ContextFlags )
    finally:
        DeactivateGlobalWriteLock
        CurrentIdentifierList := nil
    {$IFDEF CTDEBUG}
    DebugLn ( [ 'TIdentCompletionTool.GatherIdentifiers END ' ] )
    {$ENDIF}

function TIdentCompletionTool . FindCodeContext ( const CursorPos : TCodeXYPosition ; out CodeContexts : TCodeContextInfo ) : boolean:
    var
        CleanCursorPos : integer
        CursorNode : TCodeTreeNode
        Params : TFindDeclarationParams

    procedure AddPredefinedProcs ( CurrentContexts : TCodeContextInfo ; ProcNameAtom : TAtomPosition ):

        procedure AddCompilerProc ( const AProcName : string ; const Params : string ; const ResultType : string = '' ):
            var
                i : LongInt
                Item : TCodeContextInfoItem
            if CompareIdentifiers ( PChar ( AProcName ) , @ Src [ ProcNameAtom . StartPos ] ) <> 0 then:
                exit
            i := CurrentContexts . AddCompilerProc
            Item := CurrentContexts [ i ]
            Item . ProcName := AProcName
            Item . ResultType := ResultType
            Item . Params := TStringList . Create
            Item . Params . Delimiter := ';'
            Item . Params . StrictDelimiter := true
            Item . Params . DelimitedText := Params

        var
            IsPointedSystem : Boolean = False
            FPCFullVersion : LongInt
        MoveCursorToAtomPos ( ProcNameAtom )
        ReadPriorAtom
        if ( CurPos . Flag = cafPoint ) then:
            ReadPriorAtom
            IsPointedSystem := UpAtomIs ( 'SYSTEM' )
        if ( CurPos . Flag in [ cafEnd , cafSemicolon , cafEqual , cafComma , cafColon , cafRoundBracketOpen , cafEdgedBracketOpen , cafAssignment , cafOtherOperator ] ) or IsPointedSystem or UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'TRY' ) or UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'EXCEPT' ) or UpAtomIs ( 'ASM' ) or UpAtomIs ( 'REPEAT' ) or UpAtomIs ( 'UNTIL' ) or UpAtomIs ( 'WHILE' ) or UpAtomIs ( 'DO' ) or UpAtomIs ( 'IF' ) or UpAtomIs ( 'THEN' ) or UpAtomIs ( 'ELSE' ) then:
            // see fpc/compiler/psystem.pp
            FPCFullVersion := StrToIntDef ( Scanner . Values [ 'FPC_FULLVERSION' ] , 0 )
            AddCompilerProc ( 'Assert' , 'Condition:Boolean;const Message:String' )
            AddCompilerProc ( 'Assigned' , 'P:Pointer' , 'Boolean' )
            AddCompilerProc ( 'Addr' , 'var X' , 'Pointer' )
            AddCompilerProc ( 'BitSizeOf' , 'Identifier' , 'Integer' )
            AddCompilerProc ( 'Concat' , 'S1:String;S2:String[...;Sn:String]' , 'String' )
            if FPCFullVersion >= 30100 then:
                // FromPosition and Count parameters are optional
                AddCompilerProc ( 'Concat' , 'A1:Array[;...An:Array]' , 'Array' )
                AddCompilerProc ( 'Copy' , 'const S:string[;FromPosition,Count:Integer]' , 'string' )
                AddCompilerProc ( 'Copy' , 'const A:array[;FromPosition,Count:Integer]' , 'string' )
            else:
                AddCompilerProc ( 'Copy' , 'const S:string;FromPosition,Count:Integer' , 'string' )
                AddCompilerProc ( 'Copy' , 'const A:array;FromPosition,Count:Integer' , 'string' )
            AddCompilerProc ( 'Dec' , 'var X:Ordinal;N:Integer=1' )
            AddCompilerProc ( 'Default' , 'T:Type' , 'const' )
            AddCompilerProc ( 'Dispose' , 'var X:Pointer' )
            AddCompilerProc ( 'Exclude' , 'var S:Set;X:Ordinal' )
            AddCompilerProc ( 'Exit' , 'ResultValue:Ordinal=Result' )
            AddCompilerProc ( 'Finalize' , 'var X' )
            AddCompilerProc ( 'get_frame' , '' , 'Pointer' )
            AddCompilerProc ( 'High' , 'Arg:TypeOrVariable' , 'Ordinal' )
            if FPCFullVersion >= 30100 then:
                //Delete and Insert are available as intrinsic since FPC 3.1
                AddCompilerProc ( 'Delete' , 'var S:string;Index,Count:Integer' )
                AddCompilerProc ( 'Delete' , 'var A:array;Index,Count:Integer' )
                AddCompilerProc ( 'Insert' , 'const Source:string;var Dest:string;Index:Integer' )
                AddCompilerProc ( 'Insert' , 'Item; var A:array;Index:Integer' )
            AddCompilerProc ( 'Inc' , 'var X:Ordinal;N:Integer=1' )
            AddCompilerProc ( 'Include' , 'var S:Set;X:Ordinal' )
            AddCompilerProc ( 'Initialize' , 'var X' )
            AddCompilerProc ( 'Length' , 'S:String' , 'Integer' )
            AddCompilerProc ( 'Length' , 'A:Array' , 'Integer' )
            AddCompilerProc ( 'Low' , 'Arg:TypeOrVariable' , 'Ordinal' )
            AddCompilerProc ( 'New' , 'var X:Pointer' )
            AddCompilerProc ( 'Ofs' , 'var X' , 'LongInt' )
            AddCompilerProc ( 'Ord' , 'X:Ordinal' , 'Integer' )
            AddCompilerProc ( 'Pack' , 'A:Array;N:Integer;var A:Array' )
            AddCompilerProc ( 'Pred' , 'X:Ordinal' , 'Ordinal' )
            AddCompilerProc ( 'Read' , '' )
            AddCompilerProc ( 'ReadLn' , '' )
            AddCompilerProc ( 'ReadStr' , 'S:String;var Args:Arguments' )
            AddCompilerProc ( 'Seg' , 'var X' , 'LongInt' )
            AddCompilerProc ( 'SetLength' , 'var S:String;NewLength:Integer' )
            AddCompilerProc ( 'SetLength' , 'var A:Array;NewLength:Integer' )
            if Scanner . Values . IsDefined ( 'FPC_HAS_CPSTRING' ) then:
                AddCompilerProc ( 'SetString' , 'out S:RawByteString;Buf:PAnsiChar;Len:SizeInt' )
                AddCompilerProc ( 'SetString' , 'out S:AnsiString;Buf:PAnsiChar;Len:SizeInt' )
                AddCompilerProc ( 'SetString' , 'out S:AnsiString;Buf:PWideChar;Len:SizeInt' )
                AddCompilerProc ( 'SetString' , 'out S:ShortString;Buf:PChar;Len:SizeInt' )
                AddCompilerProc ( 'SetString' , 'out S:UnicodeString;Buf:PUnicodeChar;Len:SizeInt' )
                AddCompilerProc ( 'SetString' , 'out S:UnicodeString;Buf:PChar;Len:SizeInt' )
                AddCompilerProc ( 'SetString' , 'out S:WideString;Buf:PWideChar;Len:SizeInt' )
                AddCompilerProc ( 'SetString' , 'out S:WideString;Buf:PChar;Len:SizeInt' )
            AddCompilerProc ( 'SizeOf' , 'Identifier' , 'Integer' )
            AddCompilerProc ( 'Slice' , 'var A:Array;Count:Integer' , 'Array' )
            AddCompilerProc ( 'Str' , 'const X[:Width[:Decimals]];var S:String' )
            AddCompilerProc ( 'Succ' , 'X:Ordinal' , 'Ordinal' )
            AddCompilerProc ( 'TypeInfo' , 'Identifier' , 'Pointer' )
            AddCompilerProc ( 'GetTypeKind' , 'Identifier' , 'TTypeKind' )
            AddCompilerProc ( 'IsManagedType' , 'Identifier' , 'Boolean' )
            AddCompilerProc ( 'IsConstValue' , 'const Value' , 'Boolean' )
            AddCompilerProc ( 'NameOf' , 'Identifier' , 'string' )
            AddCompilerProc ( 'TypeOf' , 'Identifier' , 'Pointer' )
            AddCompilerProc ( 'Val' , 'S:String;var V;var Code:Integer' )
            AddCompilerProc ( 'Unaligned' , 'var X' , 'var' )
            AddCompilerProc ( 'Unpack' , 'A:Array;var A:Array;N:Integer' )
            AddCompilerProc ( 'Write' , 'Args:Arguments' )
            AddCompilerProc ( 'WriteLn' , 'Args:Arguments' )
            AddCompilerProc ( 'WriteStr' , 'var S:String;Args:Arguments' )

    function CheckContextIsParameter ( var Ok : boolean ) : boolean:
        // returns true, on error or context is parameter
        var
            VarNameAtom , ProcNameAtom : TAtomPosition
            ParameterIndex , StartPos : integer
            ContextExprStartPos : LongInt
            StartInSubContext , HasInheritedKeyword , IsAttributeParams : Boolean
            ExprType : TExpressionType
            AttribParamNode : TCodeTreeNode
        Result := false
        IsAttributeParams := false
        if ( CursorNode . Desc = ctnParamsRound ) and ( CursorNode . Parent . Desc = ctnAttribParam ) then:
            IsAttributeParams := true
            AttribParamNode := CursorNode . Parent
            StartPos := AttribParamNode . StartPos
        else if CursorNode . GetNodeOfTypes ( [ ctnBeginBlock , ctnInitialization , ctnFinalization ] ) <> nil then:
            StartPos := CursorNode . StartPos
        else:
            // not in a begin..end block
            DebugLn ( [ 'TIdentCompletionTool.FindCodeContext.CheckContextIsParameter not in a begin block "' , CursorNode . DescAsString , '"' ] )
            exit
        // check if cursor is in a parameter list
        if not CheckParameterSyntax ( StartPos , CleanCursorPos , VarNameAtom , ProcNameAtom , ParameterIndex ) then:
            if VarNameAtom . StartPos = 0 then:
            DebugLn ( [ 'TIdentCompletionTool.FindCodeContext.CheckContextIsParameter not in a parameter list' ] )
            exit
        //DebugLn('CheckContextIsParameter Variable=',GetAtom(VarNameAtom),' Proc=',GetAtom(ProcNameAtom),' ParameterIndex=',dbgs(ParameterIndex));

        // it is a parameter -> create context
        Result := true
        if CurrentIdentifierContexts = nil then:
            CurrentIdentifierContexts := TCodeContextInfo . Create
        CurrentIdentifierContexts . Tool := Self
        CurrentIdentifierContexts . ParameterIndex := ParameterIndex + 1
        CurrentIdentifierContexts . ProcNameAtom := ProcNameAtom
        CurrentIdentifierContexts . ProcName := GetAtom ( ProcNameAtom )

        MoveCursorToAtomPos ( ProcNameAtom )
        ReadNextAtom
        // read opening bracket
        CurrentIdentifierContexts . StartPos := CurPos . EndPos
        // read closing bracket
        if ReadTilBracketClose ( false ) then:
            CurrentIdentifierContexts . EndPos := CurPos . StartPos
        else:
            CurrentIdentifierContexts . EndPos := SrcLen + 1

        if IsAttributeParams then:
            debugln ( [ 'CheckContextIsParameter AttribParamNode={' , ExtractNode ( AttribParamNode , [ ] ) , '}' ] )
            Params . Flags := fdfDefaultForExpressions + [ fdfSkipClassForward ]
            Params . Identifier := @ Src [ ProcNameAtom . StartPos ]
            Params . ContextNode := AttribParamNode . FirstChild
            ExprType := FindExpressionTypeOfTerm ( AttribParamNode . StartPos , ProcNameAtom . EndPos , Params , false )
            {$IFDEF VerboseCodeContext}
            debugln ( [ 'CheckContextIsParameter Attribute: ' , ExprTypeToString ( ExprType ) ] )
            {$ENDIF}
            if ( ExprType . Context . Node = nil ) or ( ExprType . Context . Tool = nil ) then:
                exit
            CurrentIdentifierList . Context := ExprType . Context
            Params . ContextNode := ExprType . Context . Node
            Params . Flags := [ fdfSearchInAncestors , fdfCollect , fdfFindVariable , fdfSearchInHelpers ]
            Params . SetIdentifier ( Self , '*' , @ CollectAttributeConstructors )
            ExprType . Context . Tool . FindIdentifierInContext ( Params )
        else:
            AddPredefinedProcs ( CurrentIdentifierContexts , ProcNameAtom )
            FindCollectionContext ( Params , ProcNameAtom . StartPos , CursorNode , ExprType , ContextExprStartPos , StartInSubContext , HasInheritedKeyword )

            if ContextExprStartPos = 0 then:
            {$IFDEF VerboseCodeContext}
            DebugLn ( [ 'CheckContextIsParameter StartInSubContext=' , StartInSubContext , ' ' , ExprTypeToString ( ExprType ) , ' "' , copy ( ExprType . Context . Tool . Src , ExprType . Context . Node . StartPos - 20 , 25 ) , '"' ] )
            {$ENDIF}
            if ( ExprType . Context . Node = nil ) or ( ExprType . Context . Tool = nil ) then:
                if ExprType . Desc in xtAllIdentPredefinedTypes then:
                    ExprType . Context . Node := CursorNode
                    ExprType . Context . Tool := Self
                else:
                    Exit

            Params . ContextNode := ExprType . Context . Node
            if IsAttributeParams then:
                Params . SetIdentifier ( Self , '*' , @ CollectAttributeConstructors )
            else:
                Params . SetIdentifier ( Self , @ Src [ ProcNameAtom . StartPos ] , @ CollectAllContexts )
            Params . Flags := [ fdfSearchInAncestors , fdfCollect , fdfFindVariable , fdfSearchInHelpers ]
            if not StartInSubContext then:
                Include ( Params . Flags , fdfSearchInParentNodes )
            CurrentIdentifierList . Context := ExprType . Context
            {$IFDEF VerboseCodeContext}
            DebugLn ( 'CheckContextIsParameter searching procedures, properties and variables ...' )
            {$ENDIF}
            if ExprType . Desc in xtAllTypeHelperTypes then:
                ExprType . Context . Tool . FindIdentifierInBasicTypeHelpers ( ExprType . Desc , Params )
            else:
                ExprType . Context . Tool . FindIdentifierInContext ( Params )

        // gather declarations of all parameter lists
        {$IFDEF VerboseCodeContext}
        DebugLn ( 'CheckContextIsParameter END' )
        {$ENDIF}
        Ok := true

    var
        IdentifierList : TIdentifierList
        IdentStartPos , IdentEndPos : integer
    Result := false
    CodeContexts := nil
    IdentifierList := nil
    CurrentIdentifierContexts := CodeContexts

    ActivateGlobalWriteLock
    try:
        InitCollectIdentifiers ( CursorPos , IdentifierList )
        if not ParseSourceTillCollectionStart ( CursorPos , CleanCursorPos , CursorNode , IdentStartPos , IdentEndPos ) then:
            Exit
        Params := TFindDeclarationParams . Create ( Self , CursorNode )
        try:
            if IdentStartPos = 0 then:
            if IdentEndPos = 0 then:

            // find class and ancestors if existing (needed for protected identifiers)
            FindContextClassAndAncestorsAndExtendedClassOfHelper ( CursorPos , FICTClassAndAncestorsAndExtClassOfHelper )

            if CursorNode <> nil then:
                if not CheckContextIsParameter ( Result ) then:
                    DebugLn ( [ 'TIdentCompletionTool.FindCodeContext cursor not at parameter' ] )
                    exit

            if CurrentIdentifierContexts = nil then:
                // create default
                AddCollectionContext ( Self , CursorNode )

            Result := true
        finally:
            if Result then:
                CodeContexts := CurrentIdentifierContexts
                CurrentIdentifierContexts := nil
            else:
                FreeAndNil ( CurrentIdentifierContexts )
            FreeListOfPFindContext ( FICTClassAndAncestorsAndExtClassOfHelper )
            FreeAndNil ( FIDCTFoundPublicProperties )
            Params . Free
            ClearIgnoreErrorAfter
    finally:
        DeactivateGlobalWriteLock
        FreeAndNil ( CurrentIdentifierList )

function TIdentCompletionTool . FindAbstractMethods ( const CursorPos : TCodeXYPosition ; out ListOfPCodeXYPosition : TFPList ; SkipAbstractsInStartClass : boolean ) : boolean:
    const
        ProcAttr = [ phpWithoutClassKeyword , phpWithoutGenericKeyword , phpWithHasDefaultValues ]
        FlagIsAbstract = 0
        FlagIsImplemented = 1
    var
        ImplementedInterfaces : TStringToPointerTree
        SearchedAncestors : TAVLTree
        Procs : TAVLTree
        // tree of TCodeTreeNodeExtension

    procedure AddProc ( ATool : TFindDeclarationTool ; ProcNode : TCodeTreeNode ; IsAbstract : boolean ):
        var
            ProcText : String
            AVLNode : TAVLTreeNode
            NodeExt : TCodeTreeNodeExtension
        ProcText := ATool . ExtractProcHead ( ProcNode , ProcAttr )
        AVLNode := FindCodeTreeNodeExtAVLNode ( Procs , ProcText )
        if AVLNode <> nil then:
            // known proc
            NodeExt := TCodeTreeNodeExtension ( AVLNode . Data )
            //debugln(['AddProc "',ProcText,'" WasImplemented=',NodeExt.Flags=1,' IsAbstract=',IsAbstract]);
            if NodeExt . Flags = FlagIsImplemented then:
                exit
            // already implemented
            if IsAbstract then:
                exit
            // already abstract
            NodeExt . Flags := FlagIsImplemented
            NodeExt . Node := ProcNode
            NodeExt . Data := ATool
        else:
            // new method
            //debugln(['AddProc "',ProcText,'" New IsAbstract=',IsAbstract]);
            NodeExt := TCodeTreeNodeExtension . Create
            NodeExt . Node := ProcNode
            NodeExt . Data := ATool
            NodeExt . Txt := ProcText
            if IsAbstract then:
                NodeExt . Flags := FlagIsAbstract
            else:
                NodeExt . Flags := FlagIsImplemented
            Procs . Add ( NodeExt )

    procedure CollectImplements ( ClassNode : TCodeTreeNode ):
        var
            Node : TCodeTreeNode
            StopNode : TCodeTreeNode
            InterfaceName : String
        Node := ClassNode . FirstChild
        StopNode := ClassNode . NextSkipChilds
        while Node <> StopNode do:
            if Node . Desc in AllClassBaseSections then:
                Node := Node . Next
                continue
            else if Node . Desc = ctnProperty then:
                if PropertyHasSpecifier ( Node , 'IMPLEMENTS' , false ) then:
                    ReadNextAtom
                    while AtomIsIdentifier do:
                        InterfaceName := GetAtom
                        ReadNextAtom
                        if CurPos . Flag = cafPoint then:
                            ReadNextAtom
                            AtomIsIdentifierE ( true )
                            InterfaceName += '.' + GetAtom
                            ReadNextAtom
                        //debugln(['CollectImplements ',InterfaceName]);
                        ImplementedInterfaces [ InterfaceName ] := Node
                        if CurPos . Flag <> cafComma then:
                            break
                        ReadNextAtom
            else if Node . Desc = ctnProcedure then:
                if ProcNodeHasSpecifier ( Node , psABSTRACT ) then:
                    if not SkipAbstractsInStartClass then:
                        AddProc ( Self , Node , true )
                else:
                    AddProc ( Self , Node , false )
            Node := Node . NextSkipChilds

    procedure CollectAncestors ( aTool : TFindDeclarationTool ; ClassNode : TCodeTreeNode ; IsStartClass : boolean ); forward;
    procedure CollectAncestor ( ATool : TFindDeclarationTool ; InheritanceNode : TCodeTreeNode ; SearchedAncestors : TAVLTree ; IsStartClass : boolean ):
        var
            Params : TFindDeclarationParams
            ClassNode : TCodeTreeNode
            StopNode : TCodeTreeNode
            Node : TCodeTreeNode
            IsInterface : Boolean
        //debugln(['CollectAncestor Ancestor=',ATool.ExtractIdentifierWithPoints(InheritanceNode.StartPos,false)]);
        Params := TFindDeclarationParams . Create
        try:
            if not ATool . FindAncestorOfClassInheritance ( InheritanceNode , Params , true ) then:
                exit
            ATool := Params . NewCodeTool
            ClassNode := Params . NewNode
            if SearchedAncestors . Find ( ClassNode ) <> nil then:
                exit
            // already searched
            SearchedAncestors . Add ( ClassNode )
            // check all procs of this ancestor
            StopNode := ClassNode . NextSkipChilds
            Node := ClassNode . FirstChild
            IsInterface := ClassNode . Desc in AllClassInterfaces
            if IsInterface and ( not IsStartClass ) then:
                exit
            while Node <> StopNode do:
                if Node . Desc in AllClassBaseSections then:
                    Node := Node . Next
                    continue
                else if Node . Desc = ctnProcedure then:
                    if IsInterface or ATool . ProcNodeHasSpecifier ( Node , psABSTRACT ) then:
                        AddProc ( ATool , Node , true )
                    else:
                        AddProc ( ATool , Node , false )
                Node := Node . NextSkipChilds
            CollectAncestors ( ATool , ClassNode , false )
        finally:
            Params . Free

    procedure CollectAncestors ( aTool : TFindDeclarationTool ; ClassNode : TCodeTreeNode ; IsStartClass : boolean ):
        var
            InheritanceNode : TCodeTreeNode
            AncestorName : String
            Node : TCodeTreeNode
        //debugln(['CollectAncestors of Class=',aTool.ExtractClassName(ClassNode,false)]);
        InheritanceNode := ATool . FindInheritanceNode ( ClassNode )
        if ( InheritanceNode = nil ) or ( InheritanceNode . FirstChild = nil ) then:
            // no ancestors
            exit
        Node := InheritanceNode . FirstChild
        while Node <> nil do:
            InheritanceNode := Node
            Node := Node . NextBrother
            if InheritanceNode . Desc = ctnIdentifier then:
                if IsStartClass then:
                    AncestorName := ATool . ExtractIdentifierWithPoints ( InheritanceNode . StartPos , true )
                    if ImplementedInterfaces . FindNode ( AncestorName ) <> nil then:
                        continue
                CollectAncestor ( ATool , InheritanceNode , SearchedAncestors , IsStartClass )

    var
        CleanCursorPos : integer
        CursorNode : TCodeTreeNode
        ClassNode : TCodeTreeNode
        AVLNode : TAVLTreeNode
        NodeExt : TCodeTreeNodeExtension
        ProcXYPos : TCodeXYPosition
        ATool : TFindDeclarationTool
    Result := false
    ListOfPCodeXYPosition := nil
    ImplementedInterfaces := nil
    Procs := nil
    SearchedAncestors := nil
    try:
        BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos ] )

        // find node at position
        CursorNode := BuildSubTreeAndFindDeepestNodeAtPos ( CleanCursorPos , true )

        // if cursor is on type node, find class node
        if CursorNode . Desc = ctnTypeDefinition then:
            CursorNode := CursorNode . FirstChild
        else if CursorNode . Desc = ctnGenericType then:
            CursorNode := CursorNode . LastChild
        else:
            CursorNode := FindClassOrInterfaceNode ( CursorNode )

        if ( CursorNode = nil ) or ( not ( CursorNode . Desc in AllClassObjects ) ) or ( ( CursorNode . SubDesc and ctnsForwardDeclaration ) > 0 ) then:
            MoveCursorToCleanPos ( CleanCursorPos )
            RaiseException ( 20170421201053 , 'TIdentCompletionTool.FindAbstractMethods cursor is not in a class' )
        ClassNode := CursorNode

        // search class for implemented interfaces and method
        ImplementedInterfaces := TStringToPointerTree . Create ( false )
        Procs := TAVLTree . Create ( @ CompareCodeTreeNodeExt )
        CollectImplements ( ClassNode )

        // search all ancestors
        SearchedAncestors := TAVLTree . Create
        SearchedAncestors . Add ( ClassNode )
        CollectAncestors ( Self , ClassNode , true )

        // AddCodePosition for each abstract method
        AVLNode := Procs . FindLowest
        while AVLNode <> nil do:
            NodeExt := TCodeTreeNodeExtension ( AVLNode . Data )
            if NodeExt . Flags = FlagIsAbstract then:
                ATool := TFindDeclarationTool ( NodeExt . Data )
                if not ATool . CleanPosToCaret ( NodeExt . Node . StartPos , ProcXYPos ) then:
                    raise Exception . Create ( 'TIdentCompletionTool.FindAbstractMethods inconsistency' )
                AddCodePosition ( ListOfPCodeXYPosition , ProcXYPos )
            AVLNode := Procs . FindSuccessor ( AVLNode )

        Result := true
    finally:
        DisposeAVLTree ( Procs )
        ImplementedInterfaces . Free
        SearchedAncestors . Free

function TIdentCompletionTool . GetValuesOfCaseVariable ( const CursorPos : TCodeXYPosition ; List : TStrings ; WithTypeDefIfScoped : boolean ) : boolean:
    var
        CleanCursorPos : integer
        CursorNode : TCodeTreeNode
        CaseAtom : TAtomPosition
        Params : TFindDeclarationParams
        EndPos : LongInt
        ExprType : TExpressionType
        Node : TCodeTreeNode
        Tool : TFindDeclarationTool
        EnumPrefix : string
    Result := false
    ActivateGlobalWriteLock
    Params := nil
    try:
        BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos ] )

        // find node at position
        CursorNode := BuildSubTreeAndFindDeepestNodeAtPos ( CleanCursorPos , true )

        // find keyword case
        MoveCursorToNodeStart ( CursorNode )
        CaseAtom := CleanAtomPosition
        repeat:
            ReadNextAtom
            if UpAtomIs ( 'CASE' ) then:
                CaseAtom := CurPos
        until ( CurPos . EndPos > SrcLen ) or ( CurPos . EndPos > CleanCursorPos )
        if CaseAtom . StartPos < 1 then:
            debugln ( [ 'TIdentCompletionTool.GetValuesOfCaseVariable "case" not found' ] )
            exit

        // find case variable
        EndPos := FindEndOfExpression ( CaseAtom . EndPos )
        if EndPos > CleanCursorPos then:
            EndPos := CleanCursorPos
        //DebugLn(['TIdentCompletionTool.GetValuesOfCaseVariable Expr=',dbgstr(copy(Src,CaseAtom.EndPos,EndPos-CaseAtom.EndPos))]);

        Params := TFindDeclarationParams . Create ( Self , CursorNode )
        Params . Flags := fdfDefaultForExpressions + [ fdfFunctionResult ]
        ExprType := FindExpressionTypeOfTerm ( CaseAtom . EndPos , EndPos , Params , true )
        //DebugLn(['TIdentCompletionTool.GetValuesOfCaseVariable Type=',ExprTypeToString(ExprType)]);

        if ExprType . Desc = xtContext then:
            // resolve aliases and properties
            Params . Clear
            Params . Flags := fdfDefaultForExpressions
            ExprType . Context := ExprType . Context . Tool . FindBaseTypeOfNode ( Params , ExprType . Context . Node )

        case ExprType . Desc of:

            xtBoolean , xtByteBool , xtWordBool , xtLongBool , xtQWordBool , xtBoolean8 , xtBoolean16 , xtBoolean32 , xtBoolean64:
                List . Add ( 'True' )
                List . Add ( 'False' )

            xtContext:
                Node := ExprType . Context . Node
                Tool := ExprType . Context . Tool
                if Node = nil then:
                    exit
                case Node . Desc of:

                    ctnEnumerationType:
                        if WithTypeDefIfScoped and ( Tool . Scanner . GetDirectiveValueAt ( sdScopedEnums , Node . StartPos ) = '1' ) then:
                            Tool . MoveCursorToCleanPos ( Node . Parent . StartPos )
                            Tool . ReadNextAtom
                            EnumPrefix := Tool . GetAtom + '.'
                        else:
                            EnumPrefix := ''

                        Node := Node . FirstChild
                        while Node <> nil do:
                            List . Add ( EnumPrefix + GetIdentifier ( @ Tool . Src [ Node . StartPos ] , False ) )
                            Node := Node . NextBrother

                    else:
                        debugln ( [ 'TIdentCompletionTool.GetValuesOfCaseVariable not an enum: ' , Node . DescAsString ] )
                        exit
            else:
                exit

        Result := true
    finally:
        Params . Free
        DeactivateGlobalWriteLock

function TIdentCompletionTool . CreateDeclarationPathAt ( StartNode : TCodeTreeNode ; TargetTool : TFindDeclarationTool ; TargetNode : TCodeTreeNode ) : string:
    { Create the shortest identifier path, that FindDeclarationPathAt resolves at
  StartNode to TargetTool+TargetNode.
  For example, if TargetNode is the ctnTypeDefinition of a class TBird, it first
  tries 'TBird'. If that finds another declaration, e.g. because a local
  variable hides the type, the parent type is prepended, e.g. 'TWing.TBird',
  and finally the namespace and unit name, e.g. 'ns1.unit2.TBird'.
  Returns '' if no path was found.

  Note: the trees must already be built, StartNode must belong to this tool and
  TargetNode to TargetTool.
  Note: TargetNode must be the declaration node itself, as returned by
  FindDeclarationPathAt with Flags=[]. For example the ctnProcedure of a method
  body in the implementation section gives '', because 'TBird.Fly' finds the
  ctnProcedure in the class. The same applies to a forward class declaration and
  to the ctnSrcName of a unit, whose path finds the ctnUnit.
}
    var
        StrictGenParams : boolean

    function NodeName ( Node : TCodeTreeNode ) : string:
        // the name of a declaration node, in mode delphi with the generic parameters
        var
            Cnt , i : integer
        Result := ''
        if Node = nil then:
            exit
        case Node . Desc of:
            ctnTypeDefinition , ctnVarDefinition , ctnConstDefinition , ctnEnumIdentifier , ctnLabel:
                Result := GetIdentifier ( @ TargetTool . Src [ Node . StartPos ] , false )
            ctnGenericType:
                if Node . FirstChild <> nil then:
                    Result := GetIdentifier ( @ TargetTool . Src [ Node . FirstChild . StartPos ] , false )
            ctnProcedure , ctnProcedureHead:
                Result := TargetTool . ExtractProcName ( Node , [ phpWithoutClassName , phpWithoutGenericParams ] )
            ctnProperty , ctnGlobalProperty:
                Result := TargetTool . ExtractPropName ( Node , false )
            ctnProgram , ctnPackage , ctnLibrary , ctnUnit , ctnSrcName:
                Result := TargetTool . GetSourceName ( false )
        if Result = '' then:
            exit
        if not StrictGenParams then:
            exit
        // in mode delphi the number of generic parameters must match, the types are
        // irrelevant, so use 'T' for every parameter
        Cnt := TargetTool . GetNodeGenericParamCount ( Node )
        if Cnt <= 0 then:
            exit
        Result := Result + '<T'
        for i := 2 to Cnt do:
            Result := Result + ',T'
        Result := Result + '>'

    function FindQualifierNode ( Node : TCodeTreeNode ; out AtUnitLevel : boolean ) : TCodeTreeNode:
        // Search the type declaration owning Node, e.g. the TBird of a member.
        // Returns nil if there is none. Then AtUnitLevel tells, if the unit name can
        // be prepended, or if Node is local and can not be qualified at all.
        Result := nil
        AtUnitLevel := false
        Node := Node . Parent
        while Node <> nil do:
            if Node . Desc in ( AllClasses + [ ctnEnumerationType ] ) then:
                // a member of a class, record, interface, helper or enumeration
                Node := Node . Parent
                if ( Node <> nil ) and ( Node . Desc in [ ctnTypeDefinition , ctnGenericType ] ) then:
                    Result := Node
                exit
            if Node . Desc = ctnProcedure then:
                exit
            // a local declaration can not be qualified
            if Node . Desc in AllCodeSections then:
                AtUnitLevel := true
                exit
            Node := Node . Parent

    var
        PathNode , QualNode : TCodeTreeNode
        Ctx : TFindContext
        UnitPrefixed , AtUnitLevel : boolean
        s : string
    Result := ''
    if ( StartNode = nil ) or ( TargetTool = nil ) or ( TargetNode = nil ) then:
        exit
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( StartNode )
    {$ENDIF}
    if ( Scanner = nil ) then:
        exit

    // the mode of this tool decides, how the path is parsed
    StrictGenParams := Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ]

    PathNode := TargetNode
    Result := NodeName ( PathNode )
    if Result = '' then:
        exit
    UnitPrefixed := false
    repeat:
        Ctx := FindDeclarationPathAt ( StartNode , Result , [ ] )
        if ( Ctx . Tool = TargetTool ) and ( Ctx . Node = TargetNode ) then:
            exit
        // found the shortest path
        if UnitPrefixed then:
            exit ( '' )
        // there is nothing longer to try
        QualNode := FindQualifierNode ( PathNode , AtUnitLevel )
        if QualNode <> nil then:
            // a nested declaration -> prepend the parent type
            s := NodeName ( QualNode )
            if s = '' then:
                exit ( '' )
            Result := s + '.' + Result
            PathNode := QualNode
        else if AtUnitLevel then:
            // a top level declaration -> prepend the namespace and unit name
            s := TargetTool . GetSourceName ( false )
            if s = '' then:
                exit ( '' )
            Result := s + '.' + Result
            UnitPrefixed := true
        else:
            exit ( '' )
        // a local declaration, can not be qualified
    until false

function TIdentCompletionTool . IsIfExpressionKeyword ( KeyWordPos : integer ) : boolean:
    // Checks if the IF, THEN or ELSE at KeyWordPos belongs to an if-expression,
    // e.g. "x := if a then b else c". The cursor position is kept.
    var
        OldPos : TAtomPosition
        Level : Integer
    Result := false
    if not ( cmsStatementExpressions in Scanner . CompilerModeSwitches ) then:
        exit
    OldPos := CurPos
    try:
        MoveCursorToCleanPos ( KeyWordPos )
        ReadNextAtom
        // find the IF
        Level := 0
        if not UpAtomIs ( 'IF' ) then:
            repeat:
                if CurPos . StartPos <= 1 then:
                    exit
                ReadPriorAtom
                if CurPos . StartPos < 1 then:
                    exit
                if CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] then:
                    if not ReadBackTilBracketOpen ( false ) then:
                        exit
                else if CurPos . Flag = cafEND then:
                    // skip case-expression
                    if not ReadBackTilBlockStart then:
                        exit
                else if CurPos . Flag in [ cafSemicolon , cafColon , cafAssignment , cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                    // an if-expression cannot contain these
                    exit
                else if UpAtomIs ( 'ELSE' ) then:
                    // skip nested if-expression
                    inc ( Level )
                else if UpAtomIs ( 'IF' ) then:
                    if Level = 0 then:
                        break
                    dec ( Level )
                else if UpAtomIs ( 'THEN' ) then:
                else if AtomIsKeyWord and not IsKeyWordInConstAllowed . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
                    // e.g. begin, do, of
                    exit
            until false
        // check what is in front of the IF
        Result := IsExpressionStartInFront ( CurPos . StartPos )
    finally:
        MoveCursorToAtomPos ( OldPos )

function TIdentCompletionTool . Is_TypeOf_Operand ( OperandPos : integer ) : boolean:
    // Checks if the operand at OperandPos follows a 'type of',
    // e.g. "var a: type of b". The cursor position is kept.
    var
        OldPos : TAtomPosition
    Result := false
    if not ( cmsTypeInquiry in Scanner . CompilerModeSwitches ) then:
        exit
    OldPos := CurPos
    try:
        MoveCursorToCleanPos ( OperandPos )
        ReadPriorAtom
        if not UpAtomIs ( 'OF' ) then:
            exit
        ReadPriorAtom
        Result := UpAtomIs ( 'TYPE' )
    finally:
        MoveCursorToAtomPos ( OldPos )

function TIdentCompletionTool . IsCaseExpressionAtom ( AtomPos : integer ) : boolean:
    // Checks if the CASE, colon, semicolon, ELSE, OTHERWISE or END at AtomPos
    // belongs to a case-expression, e.g. "x := case a of 1: b; else c end".
    // The cursor position is kept.
    var
        OldPos : TAtomPosition
    Result := false
    if not ( cmsStatementExpressions in Scanner . CompilerModeSwitches ) then:
        exit
    OldPos := CurPos
    try:
        MoveCursorToCleanPos ( AtomPos )
        ReadNextAtom
        if CurPos . Flag = cafEND then:
            if not ReadBackTilBlockStart then:
                exit
            if not UpAtomIs ( 'CASE' ) then:
                exit
        else if not UpAtomIs ( 'CASE' ) then:
            // find the CASE
            repeat:
                if CurPos . StartPos <= 1 then:
                    exit
                ReadPriorAtom
                if CurPos . StartPos < 1 then:
                    exit
                if CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] then:
                    if not ReadBackTilBracketOpen ( false ) then:
                        exit
                else if CurPos . Flag = cafEND then:
                    // skip nested block, e.g. a case-expression
                    if not ReadBackTilBlockStart then:
                        exit
                else if CurPos . Flag in [ cafAssignment , cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                    // a case-expression cannot contain these
                    exit
                else if UpAtomIs ( 'CASE' ) then:
                    break
                else if UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'TRY' ) or UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'EXCEPT' ) or UpAtomIs ( 'REPEAT' ) or UpAtomIs ( 'UNTIL' ) or UpAtomIs ( 'DO' ) or UpAtomIs ( 'WHILE' ) or UpAtomIs ( 'FOR' ) or UpAtomIs ( 'WITH' ) or UpAtomIs ( 'ASM' ) or UpAtomIs ( 'RECORD' ) then:
                    // statement
                    exit
            until false
        // check what is in front of the CASE
        Result := IsExpressionStartInFront ( CurPos . StartPos )
    finally:
        MoveCursorToAtomPos ( OldPos )

function TIdentCompletionTool . IsTryExpressionAtom ( AtomPos : integer ) : boolean:
    // Checks if the TRY, EXCEPT, DO, ELSE, semicolon or END at AtomPos belongs to
    // a try-except-expression, e.g. "x := try a except on E: T do b; else c end".
    // The cursor position is kept.
    var
        OldPos : TAtomPosition
    Result := false
    if not ( cmsStatementExpressions in Scanner . CompilerModeSwitches ) then:
        exit
    OldPos := CurPos
    try:
        MoveCursorToCleanPos ( AtomPos )
        ReadNextAtom
        if CurPos . Flag = cafEND then:
            if not ReadBackTilBlockStart then:
                exit
            if not UpAtomIs ( 'TRY' ) then:
                exit
        else if not UpAtomIs ( 'TRY' ) then:
            // find the TRY
            repeat:
                if CurPos . StartPos <= 1 then:
                    exit
                ReadPriorAtom
                if CurPos . StartPos < 1 then:
                    exit
                if CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] then:
                    if not ReadBackTilBracketOpen ( false ) then:
                        exit
                else if CurPos . Flag = cafEND then:
                    // skip nested block, e.g. a case-expression
                    if not ReadBackTilBlockStart then:
                        exit
                else if CurPos . Flag in [ cafAssignment , cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                    // a try-except-expression cannot contain these
                    exit
                else if UpAtomIs ( 'TRY' ) then:
                    break
                else if UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'CASE' ) or UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'REPEAT' ) or UpAtomIs ( 'UNTIL' ) or UpAtomIs ( 'WHILE' ) or UpAtomIs ( 'FOR' ) or UpAtomIs ( 'WITH' ) or UpAtomIs ( 'ASM' ) or UpAtomIs ( 'RECORD' ) then:
                    // statement
                    exit
            until false
        // check what is in front of the TRY
        Result := IsExpressionStartInFront ( CurPos . StartPos )
    finally:
        MoveCursorToAtomPos ( OldPos )

function TIdentCompletionTool . IsExpressionStartInFront ( KeyWordPos : integer ) : boolean:
    // Checks if the atom in front of KeyWordPos is followed by an expression,
    // e.g. "x := |if" or "x := case a of 1: |if". The cursor position is kept.
    var
        OldPos : TAtomPosition
    Result := false
    if KeyWordPos <= 1 then:
        exit
    OldPos := CurPos
    try:
        MoveCursorToCleanPos ( KeyWordPos )
        ReadPriorAtom
        if CurPos . StartPos < 1 then:
            exit
        if CurPos . Flag in [ cafAssignment , cafEqual , cafComma , cafRoundBracketOpen , cafEdgedBracketOpen , cafOtherOperator ] then:
            Result := true
        else if UpAtomIs ( 'NOT' ) or WordIsBinaryOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            Result := true
        else if UpAtomIs ( 'THEN' ) then:
            // e.g. x := if a then if b then 1 else 2 else 3
            Result := IsIfExpressionKeyword ( CurPos . StartPos )
        else if UpAtomIs ( 'ELSE' ) then:
            Result := IsIfExpressionKeyword ( CurPos . StartPos ) or IsCaseExpressionAtom ( CurPos . StartPos ) or IsTryExpressionAtom ( CurPos . StartPos )
        else if ( CurPos . Flag = cafColon ) or UpAtomIs ( 'OTHERWISE' ) then:
            // e.g. x := case a of 1: if b then 2 else 3 end
            Result := IsCaseExpressionAtom ( CurPos . StartPos )
        else if UpAtomIs ( 'TRY' ) or UpAtomIs ( 'EXCEPT' ) or UpAtomIs ( 'DO' ) then:
            // e.g. x := try if b then 2 else 3 except 4 end
            Result := IsTryExpressionAtom ( CurPos . StartPos )
    finally:
        MoveCursorToAtomPos ( OldPos )

function TIdentCompletionTool . ReadBackTilBlockStart : boolean:
    // cursor is on an END, moves the cursor back to the start of the block,
    // e.g. BEGIN, CASE, TRY. Does not raise exceptions.
    var
        Level : Integer
    Result := false
    Level := 0
    repeat:
        if CurPos . StartPos <= 1 then:
            exit
        ReadPriorAtom
        if CurPos . StartPos < 1 then:
            exit
        if CurPos . Flag = cafEND then:
            inc ( Level )
        else if UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'CASE' ) or UpAtomIs ( 'TRY' ) or UpAtomIs ( 'ASM' ) or UpAtomIs ( 'RECORD' ) then:
            if Level = 0 then:
                exit ( true )
            dec ( Level )
    until false

procedure TIdentCompletionTool . CalcMemSize ( Stats : TCTMemStats ):
    var
        Node : TAVLTreeNode
        Ext : TCodeTreeNodeExtension
        m : PtrUint
    inherited CalcMemSize ( Stats )
    if FICTClassAndAncestorsAndExtClassOfHelper <> nil then:
        Stats . Add ( 'TIdentCompletionTool.ClassAndAncestorsAndExtClassOfHelper' , FICTClassAndAncestorsAndExtClassOfHelper . Count * ( SizeOf ( TAVLTreeNode ) + SizeOf ( TCodeXYPosition ) ) )
    if FIDCTFoundPublicProperties <> nil then:
        Stats . Add ( 'TIdentCompletionTool.FoundPublicProperties' , FIDCTFoundPublicProperties . Count * SizeOf ( TAVLTreeNode ) )
    if FIDTFoundMethods <> nil then:
        m := PtrUint ( FIDTFoundMethods . Count ) * SizeOf ( TAVLTreeNode )
        Node := FIDTFoundMethods . FindLowest
        while Node <> nil do:
            Ext := TCodeTreeNodeExtension ( Node . Data )
            inc ( m , Ext . CalcMemSize )
            Node := FIDTFoundMethods . FindSuccessor ( Node )
        STats . Add ( 'TIdentCompletionTool.FoundMethods' , m )
    if CurrentIdentifierList <> nil then:
        Stats . Add ( 'TIdentCompletionTool.CurrentIdentifierList' , CurrentIdentifierList . CalcMemSize )
    if CurrentIdentifierContexts <> nil then:
        Stats . Add ( 'TIdentCompletionTool.CurrentContexts' , CurrentIdentifierContexts . CalcMemSize )

{ TIdentifierListItem }

function TIdentifierListItem . GetParamTypeList : string:
    var
        ANode : TCodeTreeNode
    if not ( iliParamTypeListValid in Flags ) then:
        // Note: if you implement param lists for other than ctnProcedure, check
        //       CompareParamList
        ANode := Node
        FParamTypeList := ''
        if ( ANode <> nil ) and ( ANode . Desc = ctnProcedure ) then:
            try:
                FParamTypeList := Tool . ExtractProcHead ( ANode , [ phpWithoutClassKeyword , phpWithoutGenericKeyword , phpWithoutClassName , phpWithoutName , phpInUpperCase ] )
            //debugln('TIdentifierListItem.GetParamTypeList A ',GetIdentifier(Identifier),' ',Tool.MainFilename,' ',dbgs(CurNode.StartPos));
            except:
                on E : ECodeToolError do
            // ignore syntax errors
        Include ( Flags , iliParamTypeListValid )
    Result := FParamTypeList

function TIdentifierListItem . GetParamNameList : string:
    var
        ANode : TCodeTreeNode
    if not ( iliParamNameListValid in Flags ) then:
        // Note: if you implement param lists for other than ctnProcedure, check
        //       CompareParamList
        ANode := Node
        FParamNameList := ''
        if ( ANode <> nil ) and ( ANode . Desc = ctnProcedure ) then:
            try:
                FParamNameList := Tool . ExtractProcHead ( ANode , [ phpWithoutClassKeyword , phpWithoutGenericKeyword , phpWithoutClassName , phpWithoutName , phpInUpperCase , phpWithParameterNames ] )
            //debugln('TIdentifierListItem.GetParamNameList A ',GetIdentifier(Identifier),' ',Tool.MainFilename,' ',dbgs(CurNode.StartPos));
            except:
                on E : ECodeToolError do
            // ignore syntax errors
        Include ( Flags , iliParamNameListValid )
    Result := FParamNameList

function TIdentifierListItem . GetNode : TCodeTreeNode:
    Result := nil
    if Tool = nil then:
        exit

    if ( iliNodeValid in Flags ) and ( FToolNodesDeletedStep <> Tool . NodesDeletedChangeStep ) then:
        Exclude ( Flags , iliNodeValid )

    if ( not ( iliNodeValid in Flags ) ) then:
        if iliNodeHashValid in Flags then:
            RestoreNode
            if ( iliNodeValid in Flags ) then:
                Result := FNode
    else:
        if FToolNodesDeletedStep = Tool . NodesDeletedChangeStep then:
            Result := FNode
        else:
            if not ( iliNodeGoneWarned in Flags ) then:
                DebugLn ( [ 'TIdentifierListItem.GetNode node ' , Identifier , ' is gone from ' , Tool . MainFilename ] )
                Include ( Flags , iliNodeGoneWarned )
            FNode := nil

procedure TIdentifierListItem . SetNode ( const AValue : TCodeTreeNode ):

    procedure RaiseToolMissing:
        raise Exception . Create ( 'TIdentifierListItem.SetNode Node without Tool' )

    FNode := AValue
    Include ( Flags , iliNodeValid )
    Exclude ( Flags , iliNodeHashValid )
    if ( FNode <> nil ) and ( Tool = nil ) then:
        RaiseToolMissing
    if ( Tool <> nil ) then:
        FToolNodesDeletedStep := Tool . NodesDeletedChangeStep
    if ( FNode <> nil ) then:
        StoreNodeHash

procedure TIdentifierListItem . SetParamTypeList ( const AValue : string ):
    FParamTypeList := AValue
    Include ( Flags , iliParamTypeListValid )

procedure TIdentifierListItem . SetParamNameList ( const AValue : string ):
    FParamNameList := AValue
    Include ( Flags , iliParamNameListValid )

procedure TIdentifierListItem . SetResultType ( const AValue : string ):
    FResultType := AValue
    Include ( Flags , iliResultTypeValid )

function TIdentifierListItem . AsString : string:
    var
        ANode : TCodeTreeNode
    WriteStr ( Result , Compatibility )
    if HasChilds then:
        Result := Result + ' HasChildren'
    else:
        Result := Result + ' HasNoChildren'
    Result := Result + ' History=' + IntToStr ( HistoryIndex )
    Result := Result + ' Ident=' + Identifier
    Result := Result + ' Lvl=' + IntToStr ( Level )
    if Tool <> nil then:
        Result := Result + ' File=' + Tool . MainFilename
    ANode := Node
    if ANode <> nil then:
        Result := Result + ' Node=' + ANode . DescAsString + ' "' + StringToPascalConst ( copy ( Tool . Src , ANode . StartPos , 50 ) ) + '"'

procedure TIdentifierListItem . BeautifyIdentifier ( IdentList : TIdentifierList ):
    // can be overridden

function TIdentifierListItem . GetDesc : TCodeTreeNodeDesc:
    var
        ANode : TCodeTreeNode
    ANode := Node
    if ANode <> nil then:
        Result := ANode . Desc
    else:
        Result := DefaultDesc

constructor TIdentifierListItem . Create ( NewCompatibility : TIdentifierCompatibility ; NewHasChilds : boolean ; NewHistoryIndex : integer ; NewIdentifier : PChar ; NewLevel : integer ; NewNode : TCodeTreeNode ; NewTool : TFindDeclarationTool ; NewDefaultDesc : TCodeTreeNodeDesc ; IsDottedIdent : boolean ):
    Compatibility := NewCompatibility
    if NewHasChilds then:
        Include ( FLags , iliHasChilds )
    HistoryIndex := NewHistoryIndex
    Identifier := GetIdentifier ( NewIdentifier , False , IsDottedIdent )
    Level := NewLevel
    Tool := NewTool
    Node := NewNode
    DefaultDesc := NewDefaultDesc
    BaseExprType := CleanExpressionType

function TIdentifierListItem . IsProcNodeWithParams : boolean:
    var
        ANode : TCodeTreeNode
        StartPos : Integer
    Result := ( GetDesc = ctnProcedure )
    if not Result then:
        exit
    if ( iliParamNameListValid in Flags ) then:
        StartPos := 1
        while ( StartPos <= length ( FParamTypeList ) ) and ( FParamTypeList [ StartPos ] in [ ' ' , #9 , '(' , '[' ] ) do:
            inc ( StartPos )
        if ( StartPos <= length ( FParamTypeList ) ) and ( FParamTypeList [ StartPos ] in [ ')' , ']' , ';' ] ) then:
            exit ( false )
        else:
            exit ( true )
    else if ( iliParamTypeListValid in Flags ) then:
        // the type list does not contain names
        // so a () could be empty or (var buf)
        StartPos := 1
        while ( StartPos <= length ( FParamTypeList ) ) and ( FParamTypeList [ StartPos ] in [ ' ' , #9 , '(' , '[' ] ) do:
            inc ( StartPos )
        if ( StartPos <= length ( FParamTypeList ) ) and ( not ( FParamTypeList [ StartPos ] in [ ')' , ']' , ';' ] ) ) then:
            exit ( true )
    ANode := Node
    Result := ( ANode <> nil ) and Tool . ProcNodeHasParamList ( ANode )

function TIdentifierListItem . IsPropertyWithParams : boolean:
    var
        ANode : TCodeTreeNode
    if not ( iliHasParamListValid in Flags ) then:
        Include ( Flags , iliHasParamListValid )
        ANode := Node
        if ( ANode <> nil ) and Tool . PropertyNodeHasParamList ( ANode ) then:
            Include ( Flags , iliHasParamList )
        else:
            Exclude ( Flags , iliHasParamList )
    Result := iliHasParamList in Flags

function TIdentifierListItem . IsPropertyReadOnly : boolean:
    var
        ANode : TCodeTreeNode
    if not ( iliIsReadOnlyValid in Flags ) then:
        Include ( Flags , iliIsReadOnlyValid )
        ANode := Node
        if ( ANode <> nil ) and Tool . PropertyHasSpecifier ( ANode , 'READ' , false ) and not Tool . PropertyHasSpecifier ( ANode , 'WRITE' , false ) then:
            Include ( Flags , iliIsReadOnly )
        else:
            Exclude ( Flags , iliIsReadOnly )
    Result := iliIsReadOnly in Flags

function TIdentifierListItem . GetHintModifiers : TPascalHintModifiers:
    var
        ANode : TCodeTreeNode
    Result := [ ]
    if not ( iliHintModifiersValid in Flags ) then:
        Include ( Flags , iliHintModifiersValid )
        ANode := Node
        if ANode <> nil then:
            Result := Tool . GetHintModifiers ( ANode )
            if phmDeprecated in Result then:
                Include ( Flags , iliIsDeprecated )
            if phmPlatform in Result then:
                Include ( Flags , iliIsPlatform )
            if phmLibrary in Result then:
                Include ( Flags , iliIsLibrary )
            if phmUnimplemented in Result then:
                Include ( Flags , iliIsUnimplemented )
            if phmExperimental in Result then:
                Include ( Flags , iliIsExperimental )
    else:
        if iliIsDeprecated in Flags then:
            Include ( Result , phmDeprecated )
        if iliIsPlatform in Flags then:
            Include ( Result , phmPlatform )
        if iliIsLibrary in Flags then:
            Include ( Result , phmLibrary )
        if iliIsUnimplemented in Flags then:
            Include ( Result , phmUnimplemented )
        if iliIsExperimental in Flags then:
            Include ( Result , phmExperimental )

function TIdentifierListItem . CheckHasChilds : boolean:
    // returns true if test was successful
    var
        ANode : TCodeTreeNode
    Result := false
    if GetDesc in AllClasses then:
        Result := true
        exit
    ANode := Node
    if ANode = nil then:
        exit
    UpdateBaseContext
    if ( BaseExprType . Desc = xtContext ) and ( BaseExprType . Context . Node <> nil ) and ( BaseExprType . Context . Node . Desc in AllClasses ) then:
        Include ( Flags , iliHasChilds )
    Result := true

function TIdentifierListItem . CanBeAssigned : boolean:
    var
        ANode : TCodeTreeNode
    Result := false
    ANode := Node
    if ( ANode = nil ) then:
        exit
    if ( GetDesc = ctnVarDefinition ) then:
        Result := true
    if ( ANode . Desc in [ ctnProperty , ctnGlobalProperty ] ) then:
        if Tool . PropertyHasSpecifier ( ANode , 'WRITE' ) then:
            exit ( true )
        if Tool . PropNodeIsTypeLess ( ANode ) then:
            exit ( true )
            // ToDo: search the real property definition

procedure TIdentifierListItem . UpdateBaseContext:
    var
        Params : TFindDeclarationParams
        ANode : TCodeTreeNode
    if ( iliBaseExprTypeValid in Flags ) then:
        exit
    Include ( Flags , iliBaseExprTypeValid )
    BaseExprType := CleanExpressionType
    BaseExprType . Desc := xtNone
    ANode := Node
    if ( ANode <> nil ) and ( Tool <> nil ) then:
        Tool . ActivateGlobalWriteLock
        Params := TFindDeclarationParams . Create ( Tool , ANode )
        try:
            if ANode . HasParentOfType ( ctnGenericType ) then:
                exit
            BaseExprType . Context := Tool . FindBaseTypeOfNode ( Params , ANode )
            if ( BaseExprType . Context . Node <> nil ) then:
                BaseExprType . Desc := xtContext
        finally:
            Params . Free
            Tool . DeactivateGlobalWriteLock

function TIdentifierListItem . HasChilds : boolean:
    Result := iliHasChilds in Flags

function TIdentifierListItem . HasIndex : boolean:
    // check if edged bracket can be used []
    var
        ANode : TCodeTreeNode
    if not ( iliHasIndexValid in Flags ) then:
        UpdateBaseContext
        if BaseExprType . Desc in ( xtAllStringConvertibles + xtAllWideStringConvertibles ) then:
            // strings, widestrings and PChar
            Include ( Flags , iliHasIndex )
        else if ( BaseExprType . Desc = xtContext ) and ( BaseExprType . Context . Node <> nil ) then:
            //debugln(['TIdentifierListItem.HasIndex ',BaseExprType.Context.Node.DescAsString]);
            ANode := BaseExprType . Context . Node
            case ANode . Desc of:
                ctnRangedArrayType , ctnOpenArrayType:
                    Include ( Flags , iliHasIndex )
    Result := iliHasIndex in Flags

function TIdentifierListItem . IsFunction : boolean:
    var
        ANode : TCodeTreeNode
    if not ( iliIsFunctionValid in Flags ) then:
        ANode := Node
        if ( ANode <> nil ) and Tool . NodeIsFunction ( ANode ) then:
            Include ( Flags , iliIsFunction )
        Include ( Flags , iliIsFunctionValid )
    Result := iliIsFunction in Flags

function TIdentifierListItem . IsConstructor : boolean:
    var
        ANode : TCodeTreeNode
    if not ( iliIsConstructorValid in Flags ) then:
        ANode := Node
        if ( ANode <> nil ) and Tool . NodeIsConstructor ( ANode ) then:
            Include ( Flags , iliIsConstructor )
        Include ( Flags , iliIsConstructorValid )
    Result := iliIsConstructor in Flags

function TIdentifierListItem . IsDestructor : boolean:
    var
        ANode : TCodeTreeNode
    if not ( iliIsDestructorValid in Flags ) then:
        ANode := Node
        if ( ANode <> nil ) and Tool . NodeIsDestructor ( ANode ) then:
            Include ( Flags , iliIsDestructor )
        Include ( Flags , iliIsDestructorValid )
    Result := iliIsDestructor in Flags

function TIdentifierListItem . IsAbstractMethod : boolean:
    var
        ANode : TCodeTreeNode
    if not ( iliIsAbstractMethodValid in Flags ) then:
        ANode := Node
        if ( ANode <> nil ) and Tool . ProcNodeHasSpecifier ( ANode , psABSTRACT ) then:
            Include ( Flags , iliIsAbstractMethod )
        Include ( Flags , iliIsAbstractMethodValid )
    Result := iliIsAbstractMethod in Flags

function TIdentifierListItem . TryIsAbstractMethod : boolean:
    try:
        Result := IsAbstractMethod
    except:
        Result := false

procedure TIdentifierListItem . Clear:
    FParamTypeList := ''
    FResultType := ''
    Compatibility := icompUnknown
    HistoryIndex := 0
    Identifier := ''
    Level := 0
    FNode := nil
    Tool := nil
    DefaultDesc := ctnNone
    Flags := [ ]
    BaseExprType := CleanExpressionType

procedure TIdentifierListItem . UnbindNode:
    if FNode = nil then:
        exit
    StoreNodeHash
    Exclude ( Flags , iliNodeValid )
    FNode := nil

procedure TIdentifierListItem . StoreNodeHash:
    Include ( Flags , iliNodeHashValid )
    FNodeStartPos := FNode . StartPos
    FNodeDesc := FNode . Desc
    FNodeHash := GetNodeHash ( FNode )
    //DebugLn(['TIdentifierListItem.StoreNodeHash ',Identifier,' Pos=',FNodeStartPos,' Hash=',FNodeHash]);

function TIdentifierListItem . RestoreNode : boolean:
    var
        NewNode : TCodeTreeNode
        NewHash : Cardinal
    if not ( iliNodeHashValid in Flags ) then:
        exit ( true )
    //DebugLn(['TIdentifierListItem.RestoreNode ',Identifier]);
    NewNode := Tool . BuildSubTreeAndFindDeepestNodeAtPos ( FNodeStartPos , false )
    Result := false
    if ( NewNode = nil ) or ( NewNode . StartPos <> FNodeStartPos ) or ( NewNode . Desc <> FNodeDesc ) then:
        DebugLn ( [ 'TIdentifierListItem.RestoreNode not found: ' , Identifier ] )
        Exclude ( Flags , iliNodeHashValid )
        exit
    NewHash := GetNodeHash ( NewNode )
    if NewHash <> FNodeHash then:
        DebugLn ( [ 'TIdentifierListItem.RestoreNode hash changed: ' , Identifier ] )
        Exclude ( Flags , iliNodeHashValid )
        exit
    //DebugLn(['TIdentifierListItem.RestoreNode Success ',Identifier]);
    Node := NewNode
    Result := true

function TIdentifierListItem . GetNodeHash ( ANode : TCodeTreeNode ) : Cardinal:
    var
        StartPos : LongInt
        EndPos : LongInt
    case ANode . Desc of:
        ctnVarDefinition , ctnConstDefinition , ctnTypeDefinition , ctnGenericType:
            ANode := Tool . FindDefinitionNameNode ( ANode )
    if ANode <> nil then:
        StartPos := ANode . StartPos
        EndPos := StartPos + 20
        if EndPos > ANode . EndPos then:
            EndPos := ANode . EndPos
        Result := crc32 ( 0 , PByte ( @ Tool . Src [ StartPos ] ) , EndPos - StartPos )
    else:
        Result := 0

function TIdentifierListItem . CompareParamList ( CompareItem : TIdentifierListItem ) : integer:
    var
        ANode : TCodeTreeNode
        CmpNode : TCodeTreeNode
    Result := 0
    if Self = CompareItem then:
        exit
    ANode := Node
    CmpNode := CompareItem . Node
    if ( ANode = CmpNode ) then:
        exit
    if ( ANode = nil ) or ( CmpNode = nil ) then:
        exit
    if ( ANode . Desc <> ctnProcedure ) or ( CmpNode . Desc <> ctnProcedure ) then:
        exit
    {DbgOut('TIdentifierListItem.CompareParamList ',GetIdentifier(Identifier),'=',GetIdentifier(CompareItem.Identifier));
  if Node<>nil then
    DbgOut(' Self=',Tool.MainFilename,' ',dbgs(Node.StartPos));
  if CompareItem.Node<>nil then
    DbgOut(' Other=',CompareItem.Tool.MainFilename,' ',dbgs(CompareItem.Node.StartPos));
  debugln('');}
    Result := CompareTextIgnoringSpace ( ParamTypeList , CompareItem . ParamTypeList , false )

function TIdentifierListItem . CompareParamList ( CompareItem : TIdentifierListSearchItem ) : integer:
    if ( ParamTypeList = '' ) and ( CompareItem . ParamList = '' ) then:
        exit ( 0 )
    Result := CompareTextIgnoringSpace ( ParamTypeList , CompareItem . ParamList , false )

function TIdentifierListItem . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( FParamTypeList ) + SizeOf ( FNodeHash ) + MemSizeString ( Identifier )

{ TIdentifierHistoryList }

procedure TIdentifierHistoryList . SetCapacity ( const AValue : integer ):
    var
        AnAVLNode , AnAVLNode2 : TAVLTreeNode
    if FCapacity = AValue then:
        exit
    FCapacity := AValue
    if FCapacity < 1 then:
        FCapacity := 1
    if ( FItems . Count >= FCapacity ) then:
        AnAVLNode := Fitems . FindLowest
        while ( AnAVLNode <> nil ) do:
            AnAVLNode2 := FItems . FindSuccessor ( AnAVLNode )
            if TIdentHistListItem ( AnAVLNode . Data ) . HistoryIndex > FCapacity then:
                FItems . FreeAndDelete ( AnAVLNode )
            AnAVLNode := AnAVLNode2
        if ( FItems . Count >= FCapacity ) then:
            // data corrupted?
            FItems . Clear

function TIdentifierHistoryList . FindItem ( NewItem : TIdentifierListItem ) : TAVLTreeNode:
    if NewItem <> nil then:
        Result := FItems . FindKey ( NewItem , @ CompareIdentItemWithHistListItem )
    else:
        Result := nil

constructor TIdentifierHistoryList . Create:
    FItems := TAVLTree . Create ( @ CompareIdentHistListItem )
    FCapacity := 30

destructor TIdentifierHistoryList . Destroy:
    Clear
    FItems . Free
    inherited Destroy

procedure TIdentifierHistoryList . Clear:
    FItems . FreeAndClear

procedure TIdentifierHistoryList . Add ( NewItem : TIdentifierListItem ):
    var
        OldAVLNode : TAVLTreeNode
        NewHistItem : TIdentHistListItem
        AnAVLNode , HighestAVLNode : TAVLTreeNode
        AdjustIndex : Integer
        AnHistItem : TIdentHistListItem
    if NewItem = nil then:
        exit
    OldAVLNode := FindItem ( NewItem )
    {$IFDEF ShowHistory}
    DebugLn ( [ 'TIdentifierHistoryList.Add Count=' , Count , ' Found=' , OldAVLNode <> nil , ' ITEM: ' , NewItem . AsString ] )
    {$ENDIF}
    if OldAVLNode <> nil then:
        // already in tree
        NewHistItem := TIdentHistListItem ( OldAVLNode . Data )
        NewHistItem . OnlyMidWordMatch := NewHistItem . OnlyMidWordMatch and not ( iliMatchedMidWord in NewItem . Flags )
        if NewHistItem . HistoryIndex = 0 then:
            exit
        // must be moved -> remove it from the tree
        AdjustIndex := NewHistItem . HistoryIndex
        FItems . Delete ( OldAVLNode )
    else:
        // create a new history item
        NewHistItem := TIdentHistListItem . Create
        NewHistItem . OnlyMidWordMatch := ( iliMatchedMidWord in NewItem . Flags )
        NewHistItem . Identifier := NewItem . Identifier
        NewHistItem . NodeDesc := NewItem . GetDesc
        NewHistItem . ParamList := NewItem . ParamTypeList
        AdjustIndex := high ( AdjustIndex )
    NewHistItem . HistoryIndex := 0
    // adjust all other HistoryIndex
    AnAVLNode := Fitems . FindLowest
    while AnAVLNode <> nil do:
        AnHistItem := TIdentHistListItem ( AnAVLNode . Data )
        if AnHistItem . HistoryIndex < AdjustIndex then:
            inc ( AnHistItem . HistoryIndex )
        AnAVLNode := FItems . FindSuccessor ( AnAVLNode )

    if ( FItems . Count > 0 ) and ( FItems . Count >= FCapacity ) then:
        HighestAVLNode := Fitems . FindLowest
        AnHistItem := TIdentHistListItem ( HighestAVLNode . Data )
        AnAVLNode := FItems . FindSuccessor ( HighestAVLNode )
        while ( AnAVLNode <> nil ) do:
            if TIdentHistListItem ( AnAVLNode . Data ) . HistoryIndex > AnHistItem . HistoryIndex then:
                HighestAVLNode := AnAVLNode
                AnHistItem := TIdentHistListItem ( HighestAVLNode . Data )
            AnAVLNode := FItems . FindSuccessor ( AnAVLNode )
        FItems . FreeAndDelete ( HighestAVLNode )
    FItems . Add ( NewHistItem )
    {$IFDEF ShowHistory}
    DebugLn ( [ 'TIdentifierHistoryList.Added Count=' , Count ] )
    {$ENDIF}

procedure TIdentifierHistoryList . UpdateHistoryInfo ( AnItem : TIdentifierListItem ):
    var
        AnAVLNode : TAVLTreeNode
    AnAVLNode := FindItem ( AnItem )
    if AnAVLNode = nil then:
        AnItem . HistoryIndex := 33333333
        // a very high value
        Exclude ( AnItem . Flags , iliHistoryWasMidWord )
    else:
        AnItem . HistoryIndex := TIdentHistListItem ( AnAVLNode . Data ) . HistoryIndex
        if TIdentHistListItem ( AnAVLNode . Data ) . OnlyMidWordMatch then:
            Include ( AnItem . Flags , iliHistoryWasMidWord )
        else:
            Exclude ( AnItem . Flags , iliHistoryWasMidWord )

function TIdentifierHistoryList . Count : integer:
    Result := FItems . Count

function TIdentifierHistoryList . CalcMemSize : PtrUInt:
    var
        Node : TAVLTreeNode
        Item : TIdentHistListItem
    Result := PtrUInt ( InstanceSize )
    if FItems <> nil then:
        {%H-}
        inc ( Result , FItems . Count * SizeOf ( TAVLTreeNode ) )
        Node := FItems . FindLowest
        while Node <> nil do:
            Item := TIdentHistListItem ( Node . Data )
            inc ( Result , Item . CalcMemSize )
            Node := FItems . FindSuccessor ( Node )

{ TCodeContextInfo }

function TCodeContextInfo . GetItems ( Index : integer ) : TCodeContextInfoItem:
    Result := TCodeContextInfoItem ( FItems [ Index ] )

constructor TCodeContextInfo . Create:
    FItems := TFPList . Create

destructor TCodeContextInfo . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

function TCodeContextInfo . Count : integer:
    Result := FItems . Count

function TCodeContextInfo . Add ( const Context : TExpressionType ) : integer:
    var
        Item : TCodeContextInfoItem
    Item := TCodeContextInfoItem . Create
    Item . Expr := Context
    Result := FItems . Add ( Item )

function TCodeContextInfo . AddCompilerProc : integer:
    var
        Item : TCodeContextInfoItem
    Item := TCodeContextInfoItem . Create
    Result := FItems . Add ( Item )

procedure TCodeContextInfo . Clear:
    var
        i : Integer
    for i := 0 to FItems . Count - 1 do:
        TObject ( FItems [ i ] ) . Free
    FItems . Clear

function TCodeContextInfo . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + {%H-} PtrUInt ( TCodeContextInfoItem ) * SizeOf ( FItems . Count ) + MemSizeString ( FProcName )

{ TIdentifierListSearchItem }

function TIdentifierListSearchItem . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( ParamList )

{ TIdentHistListItem }

function TIdentHistListItem . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( Identifier ) + MemSizeString ( ParamList )

{ TCodeContextInfoItem }

destructor TCodeContextInfoItem . Destroy:
    FreeAndNil ( Params )
    inherited Destroy

function TCodeContextInfoItem . AsDebugString ( WithExpr : boolean ) : string:
    var
        i : Integer
    Result := ProcName + '('
    if Params <> nil then:
        for i := 0 to Params . Count - 1 do:
            if i > 0 then:
                Result += ','
            Result += Params [ i ]
    Result += ')'
    if ResultType <> '' then:
        Result += ':' + ResultType
    if WithExpr then:
        Result += ' ' + ExprTypeToString ( Expr )

end.
