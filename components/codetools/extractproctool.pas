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
    TExtractProcTool enhances TCodeCompletionCodeTool.
    TExtractProcTool provides functions to extract statements from procedures
    and to move them to new procedure, sub procedures or methods. Parameter
    list is auto created and local variables are automatically created and/or
    removed.
    Note: Extracting a procedure from a method needs manual fixing of used
    method variables.

  ToDo:
    - check if selection bounds on statement bounds
    - with statements

  Explode With Blocks todos:
    - check if selection bounds on statement bounds
    - keep Begin..End in case
    - support Expressions
    - with Canvas do with Self do (e.g. shape.inc)
    - dialog in cody to replace a long expression with a short local variable
    - bug: shape.inc : with Self do
}
unit ExtractProcTool

{$mode objfpc}
{$H+}

{ $define CTDEBUG}
{off $Define VerboseAddWithBlock}

interface

// Codetools
uses Classes , SysUtils , Math , AVL_Tree , FileProcs , CodeToolsStrConsts , CodeTree , CodeAtom , CodeCache , CustomCodeTool , PascalReaderTool , PascalParserTool , CodeCompletionTool , KeywordFuncLists , BasicCodeTools , LinkScanner , SourceChanger , FindDeclarationTool

type
    //epvtExternVar // variable is defined outside (e.g. a global variable or a class member)
    TExtractedProcVariableType = ( epvtParameter , epvtLocalVar )

    TExtractedProcVariable = class:
        public
        Node : TCodeTreeNode
        Tool : TFindDeclarationTool
        VarType : TExtractedProcVariableType
        ReadInSelection : boolean
        WriteInSelection : boolean
        UsedInNonSelection : boolean
        ReadAfterSelection : boolean
        ReadAfterSelectionValid : boolean
        RemovedFromOldProc : boolean
        function UsedInSelection : boolean

    { TExtractCodeTool }

    TExtractProcType = ( eptProcedure , eptProcedureWithInterface , eptSubProcedure , eptSubProcedureSameLvl , eptPrivateMethod , eptProtectedMethod , eptPublicMethod , eptPublishedMethod )

    TExtractCodeTool = class ( TCodeCompletionCodeTool ):
        protected
        // the selection
        // tree of TExtractedProcVariable
        // tree of PCodeXYPosition
        // tree of PCodeXYPosition
        function ScanNodesForVariables ( const StartPos , EndPos : TCodeXYPosition ; out BlockStartPos , BlockEndPos : integer ; out BlockNode : TCodeTreeNode ; VarTree : TAVLTree ; IgnoreIdentifiers : TAVLTree ; MissingIdentifiers : TAVLTree ) : boolean
        function CheckIfRangeOnSameLevel ( const StartPos , EndPos : TCodeXYPosition ; out CleanStartPos , CleanEndPos : integer ; out StartNode : TCodeTreeNode ) : boolean
        function InitExtractProc ( const StartPos , EndPos : TCodeXYPosition ; out MethodPossible , SubProcPossible , SubProcSameLvlPossible : boolean ) : boolean
        public
        // tree of PCodeXYPosition
        // tree of TExtractedProcVariable
        function CheckExtractProc ( const StartPos , EndPos : TCodeXYPosition ; out MethodPossible , SubProcPossible , SubProcSameLvlPossible : boolean ; out MissingIdentifiers : TAVLTree ; VarTree : TAVLTree = nil ) : boolean
        // tree of PCodeXYPosition
        function ExtractProc ( const StartPos , EndPos : TCodeXYPosition ; ProcType : TExtractProcType ; const ProcName : string ; IgnoreIdentifiers : TAVLTree ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ; SourceChangeCache : TSourceChangeCache ; FunctionResultVariableStartPos : integer = 0 ) : boolean

        function RemoveWithBlock ( const CursorPos : TCodeXYPosition ; SourceChangeCache : TSourceChangeCache ) : boolean
        // if empty: collect Candidates
        function AddWithBlock ( const StartPos , EndPos : TCodeXYPosition ; const WithExpr : string ; Candidates : TStrings ; SourceChangeCache : TSourceChangeCache ) : boolean

        procedure CalcMemSize ( Stats : TCTMemStats ); override;

const
    ExtractProcTypeNames : array [ TExtractProcType ] of string = ( 'Procedure' , 'ProcedureWithInterface' , 'SubProcedure' , 'SubProcedureSameLvl' , 'PrivateMethod' , 'ProtectedMethod' , 'PublicMethod' , 'PublishedMethod' )

function CreateExtractProcVariableTree : TAVLTree
procedure ClearExtractProcVariableTree ( VarTree : TAVLTree ; FreeTree : boolean )

implementation

function CompareExtractedProcVariables ( V1 , V2 : TExtractedProcVariable ) : integer:
    var
        cmp : Integer
    cmp := V2 . Node . StartPos - V1 . Node . StartPos
    if cmp < 0 then:
        Result := - 1
    else if cmp > 0 then:
        Result := 1
    else:
        Result := 0

function CompareNodeWithExtractedProcVariable ( Node : TCodeTreeNode ; V : TExtractedProcVariable ) : integer:
    var
        cmp : Integer
    cmp := V . Node . StartPos - Node . StartPos
    if cmp < 0 then:
        Result := - 1
    else if cmp > 0 then:
        Result := 1
    else:
        Result := 0

function CreateExtractProcVariableTree : TAVLTree:
    Result := TAVLTree . Create ( TListSortCompare ( @ CompareExtractedProcVariables ) )

procedure ClearExtractProcVariableTree ( VarTree : TAVLTree ; FreeTree : boolean ):
    if VarTree = nil then:
        exit
    VarTree . FreeAndClear
    if FreeTree then:
        VarTree . Free

{ TExtractedProcVariable }

function TExtractedProcVariable . UsedInSelection : boolean:
    Result := ReadInSelection or WriteInSelection

{ TExtractCodeTool }

function TExtractCodeTool . InitExtractProc ( const StartPos , EndPos : TCodeXYPosition ; out MethodPossible , SubProcPossible , SubProcSameLvlPossible : boolean ) : boolean:
    var
        CleanStartPos , CleanEndPos : integer
        StartNode : TCodeTreeNode
        ANode : TCodeTreeNode
        ProcLvl : Integer
    Result := false
    MethodPossible := false
    SubProcPossible := false
    SubProcSameLvlPossible := false
    {$IFDEF CTDebug}
    DebugLn ( 'TExtractProcTool.InitExtractProc syntax and cursor check ..' )
    {$ENDIF}
    Result := CheckIfRangeOnSameLevel ( StartPos , EndPos , CleanStartPos , CleanEndPos , StartNode )
    // check if start not in a statement
    // ToDo
    // check if end not in a statement
    // ToDo
    {$IFDEF CTDebug}
    DebugLn ( 'TExtractProcTool.InitExtractProc Method check ..' )
    {$ENDIF}
    // check if in a method body
    ANode := StartNode
    ProcLvl := 0
    while ANode <> nil do:
        if ( ANode . Desc = ctnProcedure ) then:
            SubProcPossible := true
            inc ( ProcLvl )
            if NodeIsInAMethod ( ANode ) then:
                MethodPossible := true
        ANode := ANode . Parent
    SubProcSameLvlPossible := ( ProcLvl > 1 )
    {$IFDEF CTDebug}
    DebugLn ( 'TExtractProcTool.InitExtractProc END' )
    {$ENDIF}
    Result := true

function TExtractCodeTool . CheckExtractProc ( const StartPos , EndPos : TCodeXYPosition ; out MethodPossible , SubProcPossible , SubProcSameLvlPossible : boolean ; out MissingIdentifiers : TAVLTree ; VarTree : TAVLTree ) : boolean:
    var
        BlockStartPos : integer
        BlockEndPos : integer
        ProcNode : TCodeTreeNode
    Result := false
    MissingIdentifiers := nil
    ActivateGlobalWriteLock
    try:
        if not InitExtractProc ( StartPos , EndPos , MethodPossible , SubProcPossible , SubProcSameLvlPossible ) then:
            exit
        MissingIdentifiers := CreateTreeOfPCodeXYPosition
        if not ScanNodesForVariables ( StartPos , EndPos , BlockStartPos , BlockEndPos , ProcNode , VarTree , nil , MissingIdentifiers ) then:
            exit
    finally:
        DeactivateGlobalWriteLock
    Result := true

function TExtractCodeTool . ExtractProc ( const StartPos , EndPos : TCodeXYPosition ; ProcType : TExtractProcType ; const ProcName : string ; IgnoreIdentifiers : TAVLTree ; out NewPos : TCodeXYPosition ; out NewTopLine , BlockTopLine , BlockBottomLine : integer ; SourceChangeCache : TSourceChangeCache ; FunctionResultVariableStartPos : integer ) : boolean:
    const
        ShortProcFormat = [ phpWithoutClassKeyword , phpWithoutGenericKeyword ]
    var
        BlockStartPos , BlockEndPos : integer
        // the selection
        MainBlockNode : TCodeTreeNode
        // the main proc node of the selection, or main begin block of program
        VarTree : TAVLTree
        ResultNode : TCodeTreeNode
        Beauty : TBeautifyCodeOptions

    function FindFunctionResultNode : boolean:
        var
            AVLNode : TAVLTreeNode
            ProcVar : TExtractedProcVariable
        Result := false
        ResultNode := nil
        if FunctionResultVariableStartPos < 1 then:
            exit ( true )
        // create a proc, not a function
        AVLNode := VarTree . FindLowest
        while AVLNode <> nil do:
            ProcVar := TExtractedProcVariable ( AVLNode . Data )
            if ProcVar . Node . StartPos = FunctionResultVariableStartPos then:
                ProcVar . UsedInNonSelection := true
                ProcVar . ReadAfterSelection := true
                Result := true
                ResultNode := ProcVar . Node
                exit
            AVLNode := VarTree . FindSuccessor ( AVLNode )

    function ReplaceSelectionWithCall : boolean:
        var
            Indent : Integer
            CallCode : String
            ParamListCode : String
            AVLNode : TAVLTreeNode
            ProcVar : TExtractedProcVariable
        Result := false
        {$IFDEF CTDebug}
        DebugLn ( 'TExtractProcTool.ReplaceSelectionWithCall A' )
        {$ENDIF}
        Indent := Beauty . GetLineIndent ( Src , BlockStartPos )
        ParamListCode := ''
        // gather all variables, that are used in the selection and in the rest of
        // the old proc (in front or behind). These are the parameters for the new proc.
        if ( VarTree <> nil ) and ( ProcType <> eptSubProcedure ) then:
            AVLNode := VarTree . FindLowest
            while AVLNode <> nil do:
                ProcVar := TExtractedProcVariable ( AVLNode . Data )
                {$IFDEF CTDebug}
                DebugLn ( 'TExtractProcTool.ReplaceSelectionWithCall B ' , GetIdentifier ( @ Src [ ProcVar . Node . StartPos ] ) , ' ReadInSelection=' , dbgs ( ProcVar . ReadInSelection ) , ' WriteInSelection=' , dbgs ( ProcVar . WriteInSelection ) , ' UsedInNonSelection=' , dbgs ( ProcVar . UsedInNonSelection ) , ' ReadAfterSelection=' , dbgs ( ProcVar . ReadAfterSelection ) , '' )
                {$ENDIF}
                if ( ProcVar . UsedInSelection and ProcVar . UsedInNonSelection ) and ( ResultNode <> ProcVar . Node ) then:
                    // parameter
                    if ParamListCode <> '' then:
                        ParamListCode := ParamListCode + ','
                    ParamListCode := ParamListCode + GetIdentifier ( @ Src [ ProcVar . Node . StartPos ] )
                AVLNode := VarTree . FindSuccessor ( AVLNode )
        if ParamListCode <> '' then:
            ParamListCode := '(' + ParamListCode + ')'
        CallCode := ProcName + ParamListCode + ';'
        if ResultNode <> nil then:
            CallCode := GetIdentifier ( @ Src [ ResultNode . StartPos ] ) + ':=' + CallCode
        CallCode := Beauty . BeautifyStatement ( CallCode , Indent )
        {$IFDEF CTDebug}
        DebugLn ( 'TExtractProcTool.ReplaceSelectionWithCall C "' , CallCode , '" Indent=' , dbgs ( Indent ) )
        {$ENDIF}
        SourceChangeCache . Replace ( gtNewLine , gtNewLine , BlockStartPos , BlockEndPos , CallCode )
        Result := true

    function DeleteLocalVariable ( ProcVar : TExtractedProcVariable ) : boolean:

        function VariableNodeShouldBeDeleted ( VarNode : TCodeTreeNode ; out CurProcVar : TExtractedProcVariable ) : boolean:
            var
                AVLNode : TAVLTreeNode
            CurProcVar := nil
            AVLNode := VarTree . FindKey ( VarNode , TListSortCompare ( @ CompareNodeWithExtractedProcVariable ) )
            if AVLNode = nil then:
                Result := false
            else:
                CurProcVar := TExtractedProcVariable ( AVLNode . Data )
                Result := ( not CurProcVar . UsedInNonSelection ) and CurProcVar . UsedInSelection

        function VarSectionIsEmpty : boolean:
            var
                VarNode : TCodeTreeNode
                SectionNode : TCodeTreeNode
                CurProcVar : TExtractedProcVariable
            Result := false
            SectionNode := ProcVar . Node
            if SectionNode . Desc = ctnVarDefinition then:
                SectionNode := SectionNode . Parent
            if SectionNode . Desc <> ctnVarSection then:
                exit
            VarNode := SectionNode . FirstChild
            while VarNode <> nil do:
                CurProcVar := nil
                if not VariableNodeShouldBeDeleted ( VarNode , CurProcVar ) then:
                    exit
                if not CurProcVar . RemovedFromOldProc then:
                    exit
                VarNode := VarNode . NextBrother
            Result := true

        var
            VarNode : TCodeTreeNode
            FirstVarNode : TCodeTreeNode
            LastVarNode : TCodeTreeNode
            DeleteCompleteDefinition : Boolean
            DeleteStartPos : Integer
            DeleteEndPos : Integer
            CurProcVar : TExtractedProcVariable
            FrontGap : TGapTyp
        Result := false
        if not ProcVar . RemovedFromOldProc then:
            // check all variables of the definition (e.g. 'i,j,k: integer')
            FirstVarNode := ProcVar . Node
            while ( FirstVarNode . PriorBrother <> nil ) and ( FirstVarNode . PriorBrother . Desc = ctnVarDefinition ) and ( FirstVarNode . PriorBrother . FirstChild = nil ) do:
                FirstVarNode := FirstVarNode . PriorBrother
            LastVarNode := FirstVarNode
            while ( LastVarNode . NextBrother <> nil ) and ( LastVarNode . NextBrother . Desc = ctnVarDefinition ) and ( LastVarNode . FirstChild = nil ) do:
                LastVarNode := LastVarNode . NextBrother
            VarNode := FirstVarNode
            // delete variables
            DeleteCompleteDefinition := true
            DeleteStartPos := 0
            DeleteEndPos := 0
            repeat:
                if VariableNodeShouldBeDeleted ( VarNode , CurProcVar ) then:
                    // delete variable name and comma
                    // if the whole definition is deleted, this is handled behind the
                    // loop. Examples:
                    //   var i, X: integer;     ->  var i[, X]: integer;
                    //   var i, X, j: integer;  ->  var i, [X, ]j: integer;
                    //   var X, i: integer;     ->  var [X, ]i: integer;
                    if DeleteStartPos < 1 then:
                        DeleteStartPos := VarNode . StartPos
                    MoveCursorToNodeStart ( VarNode )
                    ReadNextAtom
                    AtomIsIdentifierE
                    ReadNextAtom
                    if CurPos . Flag = cafComma then:
                        // there is a next variable in the same var definition
                        ReadNextAtom
                        DeleteEndPos := CurPos . StartPos
                    else if CurPos . Flag = cafColon then:
                        // this is the last variable in the definition
                        DeleteEndPos := CurPos . StartPos
                        if ( DeleteStartPos = VarNode . StartPos ) and ( VarNode <> FirstVarNode ) then:
                            // there is a variable in front in the same definition, that is
                            // not deleted. Delete also the comma in front. Example:
                            //   var i, X: integer;   ->  var i[, X]: integer;
                            MoveCursorToNodeStart ( VarNode . PriorBrother )
                            ReadNextAtom
                            // prior identifier
                            ReadNextAtom
                            // comma
                            DeleteStartPos := CurPos . StartPos
                    // mark as removed
                    CurProcVar . RemovedFromOldProc := true
                else:
                    // this variable is kept
                    DeleteCompleteDefinition := false
                    if DeleteStartPos > 0 then:
                        // delete variables in front
                        {$IFDEF CTDebug}
                        DebugLn ( 'DeleteLocalVariable Delete last vars: "' , copy ( Src , DeleteStartPos , DeleteEndPos - DeleteStartPos ) , '"' )
                        {$ENDIF}
                        if not SourceChangeCache . Replace ( gtNone , gtNone , DeleteStartPos , DeleteEndPos , '' ) then:
                            exit
                        DeleteStartPos := 0
                        DeleteEndPos := 0
                if VarNode = LastVarNode then:
                    break
                VarNode := VarNode . NextBrother
            until VarNode = nil
            FrontGap := gtNone
            if DeleteCompleteDefinition and ( DeleteStartPos > 0 ) then:
                // all variables of the definition should be deleted
                // -> delete type declaration
                DeleteEndPos := FindLineEndOrCodeAfterPosition ( LastVarNode . EndPos )
                if VarSectionIsEmpty then:
                    // all variables of the 'var' section are deleted
                    // -> delete var section
                    DeleteStartPos := FirstVarNode . Parent . StartPos
                else if FirstVarNode . PriorBrother = nil then:
                    // keep a space between 'var' and the next identifier
                    FrontGap := gtSpace
                DeleteStartPos := FindLineEndOrCodeInFrontOfPosition ( DeleteStartPos , true )
            if DeleteStartPos > 0 then:
                {$IFDEF CTDebug}
                DebugLn ( 'DeleteLocalVariable Delete Rest: "' , copy ( Src , DeleteStartPos , DeleteEndPos - DeleteStartPos ) , '"' )
                {$ENDIF}
                if not SourceChangeCache . Replace ( FrontGap , gtNone , DeleteStartPos , DeleteEndPos , '' ) then:
                    exit
        Result := true

    function DeleteMovedLocalVariables : boolean:
        var
            AVLNode : TAVLTreeNode
            ProcVar : TExtractedProcVariable
        Result := false
        {$IFDEF CTDebug}
        DebugLn ( 'TExtractProcTool.DeleteMovedLocalVariables A' )
        {$ENDIF}
        // gather all variables, that are used in the selection, but not in the
        // rest of the old proc. These are local variables, that are moved to the
        // new proc.
        if ( VarTree <> nil ) then:
            AVLNode := VarTree . FindLowest
            while AVLNode <> nil do:
                ProcVar := TExtractedProcVariable ( AVLNode . Data )
                {$IFDEF CTDebug}
                DebugLn ( 'TExtractProcTool.DeleteMovedLocalVariables B ' , GetIdentifier ( @ Src [ ProcVar . Node . StartPos ] ) , ' ReadInSelection=' , dbgs ( ProcVar . ReadInSelection ) , ' WriteInSelection=' , dbgs ( ProcVar . WriteInSelection ) , ' UsedInNonSelection=' , dbgs ( ProcVar . UsedInNonSelection ) , ' ReadAfterSelection=' , dbgs ( ProcVar . ReadAfterSelection ) , '' )
                {$ENDIF}
                if ProcVar . UsedInSelection and ( not ProcVar . UsedInNonSelection ) then:
                    if not DeleteLocalVariable ( ProcVar ) then:
                        exit
                AVLNode := VarTree . FindSuccessor ( AVLNode )
        {$IFDEF CTDebug}
        DebugLn ( 'DeleteMovedLocalVariables END ' )
        {$ENDIF}
        Result := true

    function CreateProcNameParts ( out ProcClassName : string ; out ProcClassNode : TCodeTreeNode ) : boolean:
        Result := false
        ProcClassName := ''
        ProcClassNode := nil
        if ProcType in [ eptPrivateMethod , eptProtectedMethod , eptPublicMethod , eptPublishedMethod ] then:
            {$IFDEF CTDebug}
            DebugLn ( 'CreateProcNameParts A searching class name ..' )
            {$ENDIF}
            if ( MainBlockNode = nil ) or ( MainBlockNode . Desc <> ctnProcedure ) then:
                debugln ( [ 'CreateProcNameParts not in a procedure' ] )
                exit
            ProcClassName := ExtractClassNameOfProcNode ( MainBlockNode )
            if ProcClassName = '' then:
                debugln ( [ 'CreateProcNameParts not in a method' ] )
                exit
            ProcClassNode := FindClassNodeInUnit ( ProcClassName , true , false , false , true )
            if ProcClassNode = nil then:
                debugln ( [ 'CreateProcNameParts class not found ' , ProcClassName ] )
                exit
            ProcClassName := ExtractClassName ( ProcClassNode , false )
        {$IFDEF CTDebug}
        DebugLn ( 'CreateProcNameParts END ProcClassName="' , ProcClassName , '"' )
        {$ENDIF}
        Result := true

    // including modifiers, brackets and result type
    // without modifiers and result type
    function CreateProcParamList ( out CompleteParamListCode , BaseParamListCode : string ) : boolean:
        var
            AVLNode : TAVLTreeNode
            ProcVar : TExtractedProcVariable
            ParamName : String
            ParamTypeCode : String
            ParamSpecifier : String
            ResultType : String
        Result := false
        CompleteParamListCode := ''
        BaseParamListCode := ''
        // gather all variables, that are used in the selection and in the rest of
        // the old proc. These are the parameters for the new proc.
        if ( VarTree <> nil ) and ( ProcType <> eptSubProcedure ) then:
            AVLNode := VarTree . FindLowest
            while AVLNode <> nil do:
                ProcVar := TExtractedProcVariable ( AVLNode . Data )
                {$IFDEF CTDebug}
                DebugLn ( 'TExtractProcTool.CreateProcParamList B ' , GetIdentifier ( @ Src [ ProcVar . Node . StartPos ] ) , ' ReadInSelection=' , dbgs ( ProcVar . ReadInSelection ) , ' WriteInSelection=' , dbgs ( ProcVar . WriteInSelection ) , ' UsedInNonSelection=' , dbgs ( ProcVar . UsedInNonSelection ) , ' ReadAfterSelection=' , dbgs ( ProcVar . ReadAfterSelection ) , '' )
                {$ENDIF}
                if ProcVar . UsedInSelection and ProcVar . UsedInNonSelection and ( ProcVar . Node <> ResultNode ) then:
                    // extract identifier and type
                    if CompleteParamListCode <> '' then:
                        CompleteParamListCode := CompleteParamListCode + ';'
                    if BaseParamListCode <> '' then:
                        BaseParamListCode := BaseParamListCode + ';'
                    ParamName := GetIdentifier ( @ Src [ ProcVar . Node . StartPos ] )
                    ParamTypeCode := ExtractDefinitionNodeType ( ProcVar . Node )
                    {$IFDEF CTDebug}
                    DebugLn ( 'TExtractProcTool.CreateProcParamList C ParamName="' , ParamName , '" ParamType="' , ParamTypeCode , '"' )
                    {$ENDIF}
                    // ToDo: ParamSpecifier 'var ' and none
                    if ProcVar . WriteInSelection then:
                        ParamSpecifier := ''
                    else:
                        ParamSpecifier := 'const '
                    if ProcVar . ReadAfterSelection then:
                        ParamSpecifier := 'var '
                    CompleteParamListCode := CompleteParamListCode + ParamSpecifier + ParamName + ':' + ParamTypeCode
                    BaseParamListCode := BaseParamListCode + ':' + ParamTypeCode
                AVLNode := VarTree . FindSuccessor ( AVLNode )
        if CompleteParamListCode <> '' then:
            CompleteParamListCode := '(' + CompleteParamListCode + ')'
            BaseParamListCode := '(' + BaseParamListCode + ')'
        if ResultNode <> nil then:
            ResultType := ExtractDefinitionNodeType ( ResultNode )
            CompleteParamListCode := CompleteParamListCode + ':' + ResultType
        {$IFDEF CTDebug}
        DebugLn ( 'CreateProcParamList END CompleteParamListCode="' , CompleteParamListCode , '"' )
        {$ENDIF}
        Result := true

    function CreateProcVarSection ( out VarSectionCode : string ) : boolean:
        var
            AVLNode : TAVLTreeNode
            ProcVar : TExtractedProcVariable
            VariableName : String
            VariableTypeCode : String
            VarTypeNode : TCodeTreeNode
            TypeDefEndPos : Integer
        Result := false
        VarSectionCode := ''
        // gather all variables, that are used in the selection, but not in the
        // rest of the old proc. These are the local variables of the new proc.
        if ( VarTree <> nil ) then:
            AVLNode := VarTree . FindLowest
            while AVLNode <> nil do:
                ProcVar := TExtractedProcVariable ( AVLNode . Data )
                {$IFDEF CTDebug}
                DebugLn ( 'TExtractProcTool.CreateProcVarSection B ' , GetIdentifier ( @ Src [ ProcVar . Node . StartPos ] ) , ' ReadInSelection=' , dbgs ( ProcVar . ReadInSelection ) , ' WriteInSelection=' , dbgs ( ProcVar . WriteInSelection ) , ' UsedInNonSelection=' , dbgs ( ProcVar . UsedInNonSelection ) , ' ReadAfterSelection=' , dbgs ( ProcVar . ReadAfterSelection ) , '' )
                {$ENDIF}
                if ProcVar . UsedInSelection and ( ( not ProcVar . UsedInNonSelection ) or ( ProcVar . Node = ResultNode ) ) then:
                    // extract identifier and type
                    if VarSectionCode = '' then:
                        VarSectionCode := 'var' + Beauty . LineEnd
                    VarSectionCode := VarSectionCode + Beauty . GetIndentStr ( Beauty . Indent )
                    VariableName := GetIdentifier ( @ Src [ ProcVar . Node . StartPos ] )
                    VarTypeNode := FindTypeNodeOfDefinition ( ProcVar . Node )
                    {$IFDEF CTDebug}
                    DebugLn ( 'TExtractProcTool.CreateProcVarSection VarTypeNode=' , copy ( Src , VarTypeNode . StartPos , VarTypeNode . EndPos - VarTypeNode . StartPos ) )
                    {$ENDIF}
                    TypeDefEndPos := FindLineEndOrCodeAfterPosition ( VarTypeNode . EndPos )
                    {$IFDEF CTDebug}
                    DebugLn ( 'TExtractProcTool.CreateProcVarSection PlusComment=' , copy ( Src , VarTypeNode . StartPos , TypeDefEndPos - VarTypeNode . StartPos ) )
                    {$ENDIF}
                    VariableTypeCode := copy ( Src , VarTypeNode . StartPos , TypeDefEndPos - VarTypeNode . StartPos )
                    {$IFDEF CTDebug}
                    DebugLn ( 'TExtractProcTool.CreateProcVarSection C VariableName="' , VariableName , '" VariableType="' , VariableTypeCode , '"' )
                    {$ENDIF}
                    VarSectionCode := VarSectionCode + VariableName + ':' + VariableTypeCode + Beauty . LineEnd
                AVLNode := VarTree . FindSuccessor ( AVLNode )
        {$IFDEF CTDebug}
        DebugLn ( 'TExtractProcTool.CreateProcVarSection END VarSectionCode="' , VarSectionCode , '"' )
        {$ENDIF}
        VarSectionCode := Beauty . BeautifyStatement ( VarSectionCode , 0 )
        Result := true

    function CreateProcBeginEndBlock ( out BeginEndCode : string ) : boolean:
        var
            DirtyStartPos , DirtyEndPos : integer
            le , s : String
            Indent : Integer
            DirtySelection : String
        Result := false
        BeginEndCode := ''
        le := Beauty . LineEnd
        // extract dirty source, so that compiler directives are moved too
        StartPos . Code . LineColToPosition ( StartPos . Y , StartPos . X , DirtyStartPos )
        StartPos . Code . LineColToPosition ( EndPos . Y , EndPos . X , DirtyEndPos )
        DirtySelection := copy ( StartPos . Code . Source , DirtyStartPos , DirtyEndPos - DirtyStartPos )
        // append line end
        if ( DirtySelection <> '' ) and ( not ( DirtySelection [ length ( DirtySelection ) ] in [ #10 , #13 ] ) ) then:
            DirtySelection := DirtySelection + le
        // trim empty lines at start and end
        DirtySelection := TrimLineEnds ( DirtySelection , true , true )
        // adjust indent
        Indent := GetBlockMinIndent ( DirtySelection , 1 , length ( DirtySelection ) )
        IndentText ( DirtySelection , Beauty . Indent - Indent , Beauty . TabWidth , s )
        DirtySelection := s
        if ResultNode <> nil then:
            DirtySelection := DirtySelection + Beauty . GetIndentStr ( Beauty . Indent ) + 'Result:=' + GetIdentifier ( @ Src [ ResultNode . StartPos ] ) + ';' + le
        // create Begin..End block
        BeginEndCode := 'begin' + le + DirtySelection + 'end;'
        {$IFDEF CTDebug}
        DebugLn ( 'TExtractProcTool.CreateProcBeginEndBlock END BeginEndCode="' , BeginEndCode , '"' )
        {$ENDIF}
        Result := true

    function FindInsertPositionForProcBody ( out InsertPos , Indent : integer ) : boolean:
        var
            BeginNode : TCodeTreeNode
            ANode : TCodeTreeNode
            InsertNode : TCodeTreeNode
        Result := false
        case ProcType of:

            eptSubProcedure:
                if MainBlockNode . Desc <> ctnProcedure then:
                    debugln ( [ 'FindInsertPositionForProcBody subprocedure: not in a procedure' ] )
                    exit
                BeginNode := MainBlockNode . LastChild
                while BeginNode . Desc <> ctnBeginBlock do:
                    BeginNode := BeginNode . PriorBrother
                InsertPos := BeginNode . StartPos
                Indent := Beauty . GetLineIndent ( Src , InsertPos ) + Beauty . Indent

            eptSubProcedureSameLvl:
                // -> insert in front of old proc
                InsertPos := FindLineEndOrCodeInFrontOfPosition ( MainBlockNode . StartPos )
                Indent := Beauty . GetLineIndent ( Src , MainBlockNode . StartPos )

            eptProcedure , eptProcedureWithInterface:
                // insert in front of top level proc
                InsertNode := MainBlockNode
                ANode := InsertNode
                while ( ANode <> nil ) do:
                    if ANode . Desc = ctnProcedure then:
                        InsertNode := ANode
                    ANode := ANode . Parent
                if NodeIsMethodBody ( InsertNode ) then:
                    // insert in front of all methods
                    while ( InsertNode . PriorBrother <> nil ) and ( InsertNode . PriorBrother . Desc = ctnProcedure ) and ( NodeIsMethodBody ( InsertNode ) ) do:
                        InsertNode := InsertNode . PriorBrother
                // -> insert in front of top level proc
                Indent := Beauty . GetLineIndent ( Src , InsertNode . StartPos )
                if InsertNode . PriorBrother <> nil then:
                    InsertPos := FindLineEndOrCodeAfterPosition ( InsertNode . PriorBrother . EndPos )
                else if InsertNode . Parent . Desc = ctnImplementation then:
                    MoveCursorToNodeStart ( InsertNode . Parent )
                    ReadNextAtom
                    InsertPos := FindLineEndOrCodeAfterPosition ( CurPos . EndPos )
                else:
                    InsertPos := FindLineEndOrCodeInFrontOfPosition ( InsertNode . StartPos , true )

            eptPublishedMethod , eptPrivateMethod , eptProtectedMethod , eptPublicMethod:
                // set default values
                InsertPos := FindLineEndOrCodeInFrontOfPosition ( MainBlockNode . StartPos )
                Indent := Beauty . GetLineIndent ( Src , MainBlockNode . StartPos )

            else:
                exit {%H-}
        Result := true

    function FindInsertPositionForProcIntf ( out IntfInsertPos , IntfIndent : integer ) : boolean:
        Result := false
        IntfInsertPos := 0
        IntfIndent := 0
        case ProcType of:

            eptProcedureWithInterface:
                FindInsertPositionForProcInterface ( IntfIndent , IntfInsertPos , SourceChangeCache )

        Result := true

    function NewProcAlreadyExists ( const ProcClassName , BaseParamList : string ; InsertPos : integer ) : boolean:
        var
            ContextNode : TCodeTreeNode
            ConflictProcNode : TCodeTreeNode
            ProcHead : String
        // find context at insert position
        ContextNode := FindDeepestNodeAtPos ( InsertPos , true )
        if ( ContextNode . Parent <> nil ) then:
            ContextNode := ContextNode . FirstChild
        // search proc in context
        if ProcClassName <> '' then:
            ProcHead := ProcClassName + '.'
        else:
            ProcHead := ''
        ProcHead := ProcHead + ProcName + BaseParamList
        ConflictProcNode := FindProcNode ( ContextNode , ProcHead , mgMethod , ShortProcFormat + [ phpIgnoreForwards ] )
        Result := ConflictProcNode <> nil
        if Result then:
            RaiseException ( 20170421201925 , 'New procedure "' + ProcName + '" exists already' )
        {$IFDEF CTDebug}
        DebugLn ( 'NewProcAlreadExists END ProcHead="' , ProcHead , '" Found=' , dbgs ( Result ) )
        {$ENDIF}

    function InsertProcIntf ( IntfInsertPos , IntfIndent : integer ; const CompleteParamList , BaseParamList , ProcCode : string ; ProcClassNode : TCodeTreeNode ) : boolean:
        var
            ProcHeader : String
            FrontGap : TGapTyp
            AfterGap : TGapTyp
            InsertNode : TCodeTreeNode
            MethodDefinition : String
            CleanMethodDefinition : String
            NewClassPart : TNewClassPart
            Keyword : String
        Result := false
        if ResultNode = nil then:
            Keyword := 'procedure'
        else:
            Keyword := 'function'

        case ProcType of:

            eptProcedureWithInterface:
                ProcHeader := Keyword + ' ' + ProcName + CompleteParamList + ';'
                ProcHeader := Beauty . BeautifyStatement ( ProcHeader , IntfIndent )
                {$IFDEF CTDebug}
                DebugLn ( 'TExtractProcTool.InsertProcIntf END ProcHeader="' , ProcHeader , '"' )
                {$ENDIF}
                FrontGap := gtEmptyLine
                AfterGap := gtEmptyLine
                InsertNode := FindDeepestNodeAtPos ( IntfInsertPos , false )
                if ( InsertNode <> nil ) then:
                    if ( InsertNode . Desc = ctnProcedure ) then:
                        AfterGap := gtNewLine
                    if ( InsertNode . PriorBrother <> nil ) and ( InsertNode . PriorBrother . Desc = ctnProcedure ) then:
                        FrontGap := gtNewLine
                if not SourceChangeCache . Replace ( FrontGap , AfterGap , IntfInsertPos , IntfInsertPos , ProcHeader ) then:
                    exit

            eptPublishedMethod , eptPrivateMethod , eptProtectedMethod , eptPublicMethod:
                // initialize class for code completion
                CodeCompleteClassNode := ProcClassNode
                CodeCompleteSrcChgCache := SourceChangeCache

                // insert new method to class
                MethodDefinition := Keyword + ' ' + ProcName + CompleteParamList + ';'
                CleanMethodDefinition := Keyword + ' ' + ProcName + BaseParamList + ';'
                if ProcExistsInCodeCompleteClass ( CleanMethodDefinition ) then:
                    exit
                case ProcType of:
                    eptPrivateMethod:
                        NewClassPart := ncpPrivateProcs
                    eptProtectedMethod:
                        NewClassPart := ncpProtectedProcs
                    eptPublicMethod:
                        NewClassPart := ncpPublicProcs
                    else:
                        NewClassPart := ncpPublishedProcs
                AddClassInsertion ( CleanMethodDefinition , MethodDefinition , ProcName , NewClassPart , nil , ProcCode )
                if not InsertAllNewClassParts then:
                    RaiseException ( 20170421201927 , ctsErrorDuringInsertingNewClassParts )

        Result := true

    function CreateProcBody ( const ProcClassName , ParamList , VarSection , BeginEndCode : string ; out ProcCode : string ) : boolean:
        var
            le : String
            ProcHeader : String
        le := Beauty . LineEnd
        if ResultNode = nil then:
            ProcHeader := 'procedure '
        else:
            ProcHeader := 'function '
        if ProcClassName <> '' then:
            ProcHeader := ProcHeader + ProcClassName + '.'
        ProcHeader := ProcHeader + ProcName + ParamList + ';' + le
        ProcHeader := Beauty . BeautifyStatement ( ProcHeader , 0 )
        ProcCode := ProcHeader + VarSection + BeginEndCode
        Result := true

    function InsertProcBody ( InsertPos , Indent : integer ; const ProcCode : string ) : boolean:
        var
            TabWidth : Integer
            IndentedProcCode : string
        Result := false
        if ProcType in [ eptPublishedMethod , eptPrivateMethod , eptProtectedMethod , eptPublicMethod ] then:
            if not CreateMissingClassProcBodies ( false ) then:
                RaiseException ( 20170421201930 , ctsErrorDuringCreationOfNewProcBodies )
        else:
            TabWidth := Beauty . TabWidth
            IndentText ( ProcCode , Indent , TabWidth , IndentedProcCode )
            {$IFDEF CTDebug}
            DebugLn ( 'TExtractProcTool.InsertProcBody END ProcCode="' , ProcCode , '"' )
            {$ENDIF}
            if not SourceChangeCache . Replace ( gtEmptyLine , gtEmptyLine , InsertPos , InsertPos , IndentedProcCode ) then:
                exit
        Result := true

    function CreatePathForNewProc ( InsertPos : integer ; const ProcClassName , BaseParamList : string ; var NewProcPath : TStrings ) : boolean:
        var
            ContextNode : TCodeTreeNode
            ProcHead : String
        Result := false
        // find context at insert position
        ContextNode := FindDeepestNodeAtPos ( InsertPos , true )
        if ( ContextNode . Desc = ctnProcedure ) and ( ContextNode . StartPos = InsertPos ) or ( ( ContextNode . LastChild <> nil ) and ( ContextNode . LastChild . StartPos < InsertPos ) ) then:
            // ContextNode is a procedure below or above the insert position
            // => after the insert the new proc will not be a child
            // -> it will become a child of its parent
            ContextNode := ContextNode . Parent
        NewProcPath := CreateSubProcPath ( ContextNode , ShortProcFormat )
        // add new proc
        if ProcClassName <> '' then:
            ProcHead := ProcClassName + '.'
        else:
            ProcHead := ''
        ProcHead := ProcHead + ProcName + BaseParamList + ';'
        NewProcPath . Add ( ProcHead )
        Result := true

    function FindJumpPointToNewProc ( SubProcPath : TStrings ) : boolean:
        var
            NewProcNode : TCodeTreeNode
        Result := false
        // reparse code and find jump point into new proc
        BuildTree ( lsrInitializationStart )
        NewProcNode := FindSubProcPath ( SubProcPath , ShortProcFormat , true )
        {$IFDEF CTDebug}
        DebugLn ( 'FindJumpPointToNewProc A found=' , dbgs ( NewProcNode <> nil ) )
        {$ENDIF}
        if NewProcNode = nil then:
            exit
        Result := FindJumpPointInProcNode ( NewProcNode , NewPos , NewTopLine , BlockTopLine , BlockBottomLine )
        {$IFDEF CTDebug}
        DebugLn ( 'FindJumpPointToNewProc END ' , NewProcNode . DescAsString , ' ' , dbgs ( Result ) , ' ' , dbgs ( NewPos . X ) , ',' , dbgs ( NewPos . Y ) , ' ' , dbgs ( NewTopLine ) )
        {$ENDIF}

    var
        MethodPossible : Boolean
        SubProcSameLvlPossible : boolean
        ProcClassName , CompleteParamList , BaseParamList , VarSection , BeginEndCode : string
        InsertPos , Indent : integer
        IntfInsertPos , IntfIndent : integer
        NewProcPath : TStrings
        ProcClassNode : TCodeTreeNode
        ProcCode : string
        SubProcPossible : boolean
    Result := false
    {$IFDEF CTDebug}
    DebugLn ( [ 'ExtractProc A ProcName="' , ProcName , '" ProcType=' , ExtractProcTypeNames [ ProcType ] , ' FunctionResultVariableStartPos=' , FunctionResultVariableStartPos ] )
    {$ENDIF}
    if not InitExtractProc ( StartPos , EndPos , MethodPossible , SubProcPossible , SubProcSameLvlPossible ) then:
        exit
    if ( not MethodPossible ) and ( ProcType in [ eptPrivateMethod , eptProtectedMethod , eptPublicMethod , eptPublishedMethod ] ) then:
        exit
    if ( not SubProcPossible ) and ( ProcType in [ eptSubProcedure , eptSubProcedureSameLvl ] ) then:
        exit
    if ( not SubProcSameLvlPossible ) and ( ProcType = eptSubProcedureSameLvl ) then:
        exit
    CodeCompleteSrcChgCache := SourceChangeCache
    Beauty := SourceChangeCache . BeautifyCodeOptions

    VarTree := CreateExtractProcVariableTree
    NewProcPath := nil
    try:
        if not ScanNodesForVariables ( StartPos , EndPos , BlockStartPos , BlockEndPos , MainBlockNode , VarTree , IgnoreIdentifiers , nil ) then:
            exit
        if not FindFunctionResultNode then:
            exit
        if not ReplaceSelectionWithCall then:
            exit
        if not DeleteMovedLocalVariables then:
            exit
        if not CreateProcNameParts ( ProcClassName , ProcClassNode ) then:
            exit
        if not CreateProcParamList ( CompleteParamList , BaseParamList ) then:
            exit
        if not CreateProcVarSection ( VarSection ) then:
            exit
        if not CreateProcBeginEndBlock ( BeginEndCode ) then:
            exit
        if not FindInsertPositionForProcIntf ( IntfInsertPos , IntfIndent ) then:
            exit
        if not FindInsertPositionForProcBody ( InsertPos , Indent ) then:
            exit
        if NewProcAlreadyExists ( ProcClassName , BaseParamList , InsertPos ) then:
            exit
        if not CreateProcBody ( ProcClassName , CompleteParamList , VarSection , BeginEndCode , ProcCode ) then:
            exit
        if not InsertProcIntf ( IntfInsertPos , IntfIndent , CompleteParamList , BaseParamList , ProcCode , ProcClassNode ) then:
            exit
        if not InsertProcBody ( InsertPos , Indent , ProcCode ) then:
            exit
        if not CreatePathForNewProc ( InsertPos , ProcClassName , BaseParamList , NewProcPath ) then:
            exit
        if not SourceChangeCache . Apply then:
            exit
        if not FindJumpPointToNewProc ( NewProcPath ) then:
            exit
    finally:
        ClearExtractProcVariableTree ( VarTree , true )
        NewProcPath . Free
    Result := true

function TExtractCodeTool . RemoveWithBlock ( const CursorPos : TCodeXYPosition ; SourceChangeCache : TSourceChangeCache ) : boolean:
    type
        TWithVarCache = record:
            WithVarNode : TCodeTreeNode
            VarEndPos : integer
            WithVarExpr : TExpressionType
        PWithVarCache = ^ TWithVarCache

    var
        WithVarNode : TCodeTreeNode
        StatementNode : TCodeTreeNode
        WithIdentifiers : TAVLTree
        // identifiers to change
        WithVarCache : TFPList
        // list of PWithVarCache
        WithVarEndPos : LongInt
        Beauty : TBeautifyCodeOptions
        WithKeyWord , DoKeyWord , BeginKeyWord , EndKeyWord : TAtomPosition
        EndSemiColon : integer
        // position of the ending semicolon, 0=not there
        IndentWith : integer
        // indent of the line containing the WITH keyword
        IndentInnerWith : integer
        // indent of the first statement in the WITH
        DeleteHeaderEndPos , DeleteFooterStartPos : integer
        KeepBeginEnd : boolean

    procedure AddIdentifier ( CleanPos : integer ):
        var
            p : Pointer
        p := {%H-} Pointer ( PtrUInt ( CleanPos ) )
        if WithIdentifiers = nil then:
            WithIdentifiers := TAVLTree . Create
        if WithIdentifiers . Find ( p ) <> nil then:
            exit
        {$IFDEF CTDEBUG}
        debugln ( [ 'AddIdentifier ' , GetIdentifier ( @ Src [ CleanPos ] ) ] )
        {$ENDIF}
        WithIdentifiers . Add ( p )

    function IdentifierDefinedByWith ( CleanPos : integer ; WithVarNode : TCodeTreeNode ) : boolean:
        var
            i : Integer
            Cache : PWithVarCache
            ParentParams , Params : TFindDeclarationParams
        Result := false

        ParentParams := TFindDeclarationParams . Create ( Self , WithVarNode )
        try:
            // check cache
            if WithVarCache = nil then:
                WithVarCache := TFPList . Create
            i := WithVarCache . Count - 1
            while ( i >= 0 ) and ( PWithVarCache ( WithVarCache [ i ] ) ^ . WithVarNode <> WithVarNode ) do:
                dec ( i )
            if i >= 0 then:
                Cache := PWithVarCache ( WithVarCache [ i ] )
            else:
                // resolve type of With variable
                {$IFDEF CTDEBUG}
                debugln ( [ 'IdentifierDefinedByWith NEW WithVar' ] )
                {$ENDIF}
                New ( Cache )
                WithVarCache . Add ( Cache )
                Cache ^ . WithVarNode := WithVarNode
                Cache ^ . WithVarExpr := CleanExpressionType
                Cache ^ . VarEndPos := FindEndOfTerm ( WithVarNode . StartPos , false , true )
                Params := TFindDeclarationParams . Create ( ParentParams )
                try:
                    Params . ContextNode := WithVarNode
                    Params . Flags := [ fdfExceptionOnNotFound , fdfFunctionResult , fdfFindChildren ]
                    Cache ^ . WithVarExpr := FindExpressionTypeOfTerm ( WithVarNode . StartPos , - 1 , Params , true )
                    if ( Cache ^ . WithVarExpr . Desc <> xtContext ) or ( Cache ^ . WithVarExpr . Context . Node = nil ) or ( not ( Cache ^ . WithVarExpr . Context . Node . Desc in ( AllClasses + [ ctnEnumerationType ] ) ) ) then:
                        MoveCursorToCleanPos ( Cache ^ . WithVarNode . StartPos )
                        RaiseException ( 20170421201932 , ctsExprTypeMustBeClassOrRecord )
                    {$IFDEF CTDEBUG}
                    debugln ( [ 'IdentifierDefinedByWith WithVarExpr=' , ExprTypeToString ( Cache ^ . WithVarExpr ) ] )
                {$ENDIF}
                finally:
                    Params . Free

            if CleanPos <= Cache ^ . VarEndPos then:
                exit

            // search identifier in with var context
            Params := TFindDeclarationParams . Create ( ParentParams )
            try:
                Params . SetIdentifier ( Self , @ Src [ CleanPos ] , nil )
                Params . Flags := [ fdfSearchInAncestors , fdfSearchInHelpers ]
                Params . ContextNode := Cache ^ . WithVarExpr . Context . Node
                Result := Cache ^ . WithVarExpr . Context . Tool . FindIdentifierInContext ( Params )
                {$IFDEF CTDEBUG}
                debugln ( [ 'IdentifierDefinedByWith Identifier=' , GetIdentifier ( @ Src [ CleanPos ] ) , ' FoundInWith=' , Result , ' WithVar="' , dbgstr ( Src , WithVarNode . StartPos , 10 ) , '"' ] )
            {$ENDIF}
            finally:
                Params . Free
        finally:
            ParentParams . Free

    procedure CheckIdentifierAtCursor:
        var
            IdentifierCleanPos : LongInt
            Node : TCodeTreeNode
        IdentifierCleanPos := CurPos . StartPos
        // search identifier in all WITH contexts
        Node := FindDeepestNodeAtPos ( IdentifierCleanPos , true )
        while Node <> nil do:
            if Node . Desc = ctnWithVariable then:
                if IdentifierDefinedByWith ( IdentifierCleanPos , Node ) then:
                    if Node = WithVarNode then:
                        // identifier uses the removing WITH
                        // ToDo: check if it resolves without the WITH to the same
                        AddIdentifier ( IdentifierCleanPos )
                    else:
                        // identifier is defined in a sub With
                        break
                // next
                if Node = WithVarNode then:
                    break
                else if ( Node . PriorBrother <> nil ) and ( Node . PriorBrother . Desc = ctnWithVariable ) and ( Node . PriorBrother . FirstChild = nil ) then:
                    // e.g. with A,B do
                    Node := Node . PriorBrother
                else:
                    Node := Node . Parent
            else:
                Node := Node . Parent

    function NeedBrackets ( StartPos , EndPos : integer ) : boolean:
        Result := false
        MoveCursorToCleanPos ( StartPos )
        repeat:
            ReadNextAtom
            if WordIsTermOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
                exit ( true )
        until ( CurPos . StartPos >= EndPos ) or ( CurPos . StartPos > SrcLen )

    function FindBounds : boolean:
        var
            p : Integer
            NeedBeginEnd : Boolean
        Result := false
        WithKeyWord := CleanAtomPosition
        DoKeyWord := CleanAtomPosition
        BeginKeyWord := CleanAtomPosition
        EndKeyWord := CleanAtomPosition
        EndSemiColon := 0
        KeepBeginEnd := false
        NeedBeginEnd := false
        MoveCursorToNodeStart ( WithVarNode . Prior )
        repeat:
            ReadNextAtom
            if ( CurPos . StartPos < WithVarNode . StartPos ) then:
                NeedBeginEnd := UpAtomIs ( 'DO' ) or UpAtomIs ( 'THEN' ) or UpAtomIs ( 'ELSE' )
                if NeedBeginEnd then:
                    ReadNextAtom
                if UpAtomIs ( 'WITH' ) then:
                    WithKeyWord := CurPos
                    KeepBeginEnd := NeedBeginEnd
            else if ( DoKeyword . EndPos = 0 ) and ( WithKeyWord . StartPos > 0 ) and UpAtomIs ( 'DO' ) then:
                DoKeyWord := CurPos
                ReadNextAtom
                if UpAtomIs ( 'BEGIN' ) then:
                    BeginKeyWord := CurPos
                    ReadTilBlockEnd ( false , false )
                    EndKeyWord := CurPos
                    ReadNextAtom
                    if CurPos . Flag = cafSemicolon then:
                        EndSemiColon := CurPos . StartPos
                break
        until ( CurPos . StartPos > SrcLen ) or ( CurPos . StartPos > StatementNode . EndPos )
        IndentWith := Beauty . GetLineIndent ( Src , WithKeyWord . StartPos )
        p := FindLineEndOrCodeAfterPosition ( Max ( DoKeyWord . EndPos , BeginKeyWord . EndPos ) , true , true )
        IndentInnerWith := Beauty . GetLineIndent ( Src , p )
        Result := true

    function RemoveWithHeader : boolean:
        var
            StartPos : LongInt
            EndPos : LongInt
        DeleteHeaderEndPos := 0
        DeleteFooterStartPos := SrcLen
        if ( WithVarNode . FirstChild <> nil ) and ( ( WithVarNode . PriorBrother = nil ) or ( WithVarNode . PriorBrother . Desc <> ctnWithVariable ) or ( WithVarNode . PriorBrother . FirstChild <> nil ) ) then:
            // remove WITH header and footer
            // e.g. with A do
            //      with A do begin end;
            // remove 'with .. do [begin..end;]'
            StartPos := FindLineEndOrCodeInFrontOfPosition ( WithKeyword . StartPos )
            EndPos := DoKeyWord . EndPos
            if ( not KeepBeginEnd ) and ( BeginKeyWord . StartPos > 0 ) then:
                EndPos := BeginKeyWord . EndPos
            EndPos := FindLineEndOrCodeAfterPosition ( EndPos )
            if not SourceChangeCache . Replace ( gtSpace , gtNone , StartPos , EndPos , '' ) then:
                exit ( false )
            DeleteHeaderEndPos := EndPos

            // remove 'end;'
            if ( not KeepBeginEnd ) and ( EndKeyWord . StartPos > 0 ) then:
                StartPos := FindLineEndOrCodeInFrontOfPosition ( EndKeyWord . StartPos )
                EndPos := Max ( StatementNode . EndPos , EndSemiColon + 1 )
                EndPos := FindLineEndOrCodeAfterPosition ( EndPos )
                if not SourceChangeCache . Replace ( gtSpace , gtNone , StartPos , EndPos , '' ) then:
                    exit ( false )
                DeleteFooterStartPos := StartPos
        else:
            // remove only variable
            // e.g. with A,B do
            StartPos := WithVarNode . StartPos
            EndPos := WithVarEndPos
            if Src [ EndPos ] = ',' then:
                inc ( EndPos )
            else if ( WithVarNode . PriorBrother <> nil ) and ( WithVarNode . PriorBrother . Desc = ctnWithVariable ) and ( WithVarNode . PriorBrother . FirstChild = nil ) then:
                StartPos := FindEndOfTerm ( WithVarNode . PriorBrother . StartPos , true , true )
                StartPos := FindLineEndOrCodeAfterPosition ( StartPos )
            EndPos := FindLineEndOrCodeAfterPosition ( EndPos , true )
            StartPos := FindLineEndOrCodeInFrontOfPosition ( StartPos )
            if not SourceChangeCache . Replace ( gtSpace , gtNone , StartPos , EndPos , '' ) then:
                exit ( false )
        Result := true

    function PrefixSubIdentifiers : boolean:
        var
            WithVar : String
            AVLNode : TAVLTreeNode
            CleanPos : Integer
        // insert all 'variable.'
        if WithIdentifiers <> nil then:
            WithVar := ExtractCode ( WithVarNode . StartPos , WithVarEndPos , [ ] )
            if NeedBrackets ( WithVarNode . StartPos , WithVarEndPos ) then:
                WithVar := '(' + WithVar + ')'
            WithVar := WithVar + '.'
            //debugln(['Replace WithVar="',dbgstr(WithVar),'"']);

            AVLNode := WithIdentifiers . FindLowest
            while AVLNode <> nil do:
                CleanPos := integer ( {%H-} PtrUInt ( AVLNode . Data ) )
                //debugln(['Replace Prefix identifier: ',GetIdentifier(@Src[CleanPos])]);
                if not SourceChangeCache . Replace ( gtNone , gtNone , CleanPos , CleanPos , WithVar ) then:
                    exit ( false )
                AVLNode := WithIdentifiers . FindSuccessor ( AVLNode )
        Result := true

    function UnindentAndEncloseSkippedCode : boolean:

        function UnIndent ( FromPos , ToPos : integer ) : boolean:
            Result := true
            FromPos := Max ( FromPos , DeleteHeaderEndPos )
            ToPos := Min ( ToPos , DeleteFooterStartPos )
            if FromPos >= ToPos then:
                exit
            if IndentWith >= IndentInnerWith then:
                exit
            // unindent
            FromPos := FindLineEndOrCodeAfterPosition ( FromPos , true , true )
            //debugln(['UnIndent FromPos=',CleanPosToStr(FromPos),' ToPos=',CleanPosToStr(ToPos),' Src="',dbgstr(Src,FromPos,ToPos),'"']);
            if not SourceChangeCache . IndentBlock ( FromPos , ToPos , IndentWith - IndentInnerWith ) then:
                debugln ( [ 'UnindentAndEncloseSkippedCode.UnIndent failed: ' ] )
                exit ( false )

        var
            p : Integer
            EndPos : Integer
            WithHeader : String
            InsertPos : Integer
            WithFooter : String
            StartPos : Integer
        // enclose all $ELSE code in WITH blocks
        Result := false
        WithHeader := ''
        WithFooter := ''
        p := Max ( StatementNode . StartPos , BeginKeyWord . EndPos )
        EndPos := StatementNode . EndPos
        if EndPos > SrcLen then:
            EndPos := SrcLen
        StartPos := p
        while ( p < EndPos ) do:
            if ( Src [ p ] = '{' ) and ( Src [ p + 1 ] = #3 ) then:
                if not Unindent ( StartPos , p ) then:
                    exit
                // start of skipped code
                if WithHeader = '' then:
                    // Header: WITH <var> DO [BEGIN]
                    WithHeader := ExtractCode ( WithVarNode . StartPos , WithVarEndPos , [ ] )
                    if NeedBrackets ( WithVarNode . StartPos , WithVarEndPos ) then:
                        WithHeader := '(' + WithHeader + ')'
                    WithHeader := GetAtom ( WithKeyWord ) + ' ' + WithHeader + ' ' + GetAtom ( DoKeyWord ) + ' '
                    if BeginKeyWord . StartPos > 0 then:
                        WithHeader += GetAtom ( BeginKeyWord )
                    else:
                        WithHeader += Beauty . BeautifyKeyWord ( 'begin' )
                InsertPos := FindLineEndOrCodeAfterPosition ( p + 2 )
                //debugln(['EncloseSkippedCode Header=',dbgstr(WithHeader)]);
                if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertPos , InsertPos , Beauty . GetIndentStr ( IndentWith ) + WithHeader ) then:
                    exit ( false )
                p := FindCommentEnd ( Src , p , Scanner . NestedComments )
                // end of skipped code
                InsertPos := p - 2
                if WithFooter = '' then:
                    // Footer: END;
                    if EndKeyWord . StartPos > 0 then:
                        WithFooter := GetAtom ( EndKeyWord )
                    else:
                        WithFooter := Beauty . BeautifyKeyWord ( 'end' )
                    WithFooter += ';'
                //debugln(['EncloseSkippedCode Footer=',dbgstr(WithFooter)]);
                if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertPos , InsertPos , Beauty . GetIndentStr ( IndentWith ) + WithFooter ) then:
                    exit ( false )
                StartPos := p
            inc ( p )
        Result := Unindent ( StartPos , p )

    var
        CleanPos : integer
        LastAtom : TAtomPosition
        i : Integer
        Cache : PWithVarCache
    Result := false
    WithIdentifiers := nil
    WithVarCache := nil
    BuildTreeAndGetCleanPos ( CursorPos , CleanPos )
    WithVarNode := FindDeepestNodeAtPos ( CleanPos , true )
    if WithVarNode . Desc <> ctnWithVariable then:
        debugln ( [ 'TExtractProcTool.RemoveWithBlock cursor not at a with variable, but ' , WithVarNode . DescAsString ] )
        exit
    StatementNode := WithVarNode
    while ( StatementNode <> nil ) and ( StatementNode . FirstChild = nil ) do:
        StatementNode := StatementNode . NextBrother
    if StatementNode = nil then:
        debugln ( [ 'TExtractProcTool.RemoveWithBlock missing statement' ] )
        exit
    Beauty := SourceChangeCache . BeautifyCodeOptions
    // parse block
    WithVarEndPos := FindEndOfTerm ( WithVarNode . StartPos , false , true )
    MoveCursorToCleanPos ( WithVarEndPos )
    ReadNextAtom
    try:
        repeat:
            LastAtom := CurPos
            ReadNextAtom
            if AtomIsIdentifier and ( LastAtom . Flag <> cafPoint ) then:
                LastAtom := CurPos
                CheckIdentifierAtCursor
                // restore cursor
                MoveCursorToAtomPos ( LastAtom )
        until ( CurPos . StartPos > SrcLen ) or ( CurPos . StartPos >= StatementNode . EndPos )
        {$IFDEF CTDEBUG}
        debugln ( [ 'TExtractProcTool.RemoveWithBlock Statement=' , copy ( Src , StatementNode . StartPos , StatementNode . EndPos - StatementNode . StartPos ) ] )
        {$ENDIF}

        // RemoveWithHeader
        SourceChangeCache . MainScanner := Scanner
        if not FindBounds then:
            debugln ( [ 'TExtractProcTool.RemoveWithBlock FindBounds failed' ] )
            exit
        if not RemoveWithHeader then:
            debugln ( [ 'TExtractProcTool.RemoveWithBlock RemoveWithHeader failed' ] )
            exit
        if not UnindentAndEncloseSkippedCode then:
            debugln ( [ 'TExtractProcTool.RemoveWithBlock UnindentAndEncloseSkippedCode failed' ] )
            exit
        if not PrefixSubIdentifiers then:
            debugln ( [ 'TExtractProcTool.RemoveWithBlock PrefixSubIdentifiers failed' ] )
            exit

        Result := SourceChangeCache . Apply
    //debugln(['TExtractProcTool.RemoveWithBlock SOURCE:']);
    //debugln(TCodeBuffer(Scanner.MainCode).Source);
    finally:
        WithIdentifiers . Free
        if WithVarCache <> nil then:
            for i := 0 to WithVarCache . Count - 1 do:
                Cache := PWithVarCache ( WithVarCache [ i ] )
                Dispose ( Cache )
            WithVarCache . Free

function TExtractCodeTool . AddWithBlock ( const StartPos , EndPos : TCodeXYPosition ; const WithExpr : string ; Candidates : TStrings ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        CleanStartPos : integer
        CleanEndPos : integer
        StartNode : TCodeTreeNode
        Beauty : TBeautifyCodeOptions

    function Add ( IdentifierStart , IdentifierEnd : integer ; const Identifier : string ) : boolean:
        var
            i : Integer
        Result := true
        if ( IdentifierStart < CleanStartPos ) or ( IdentifierEnd > CleanEndPos ) then:
            exit
        if WithExpr <> '' then:
            if CompareText ( Identifier , WithExpr ) = 0 then:
                if not SourceChangeCache . Replace ( gtNone , gtNone , IdentifierStart , IdentifierEnd , '' ) then:
                    exit ( false )
        else:
            if Candidates = nil then:
                exit
            {$IFDEF VerboseAddWithBlock}
            debugln ( [ 'TExtractProcTool.AddWithBlock.Add Candidate="' , Identifier , '"' ] )
            {$ENDIF}
            i := Candidates . IndexOf ( Identifier )
            if i < 0 then:
                Candidates . AddObject ( Identifier , TObject ( Pointer ( 1 ) ) )
            else:
                Candidates . Objects [ i ] := TObject ( PtrUInt ( Candidates . Objects [ i ] ) + 1 )

    function ReadBlock ( Code : PAnsiString ) : boolean:
        var
            LastPos : TAtomPosition
            Identifier : String
            StartFlag : TCommonAtomFlag
            IdentifierStart , aStartPos : Integer
        {$IFDEF VerboseAddWithBlock}
        debugln ( [ 'TExtractProcTool.AddWithBlock.ReadBlock START Atom=' , GetAtom ] )
        {$ENDIF}
        Result := false
        StartFlag := CurPos . Flag
        aStartPos := CurPos . StartPos
        while true do:
            {$IFDEF VerboseAddWithBlock}
            debugln ( [ ' ReadBlock Atom="' , GetAtom , '"' ] )
            {$ENDIF}
            if ( CurPos . EndPos > CleanEndPos ) or ( CurPos . StartPos > SrcLen ) or ( CurPos . StartPos > StartNode . EndPos ) then:
                break
            case CurPos . Flag of:
                cafRoundBracketOpen , cafEdgedBracketOpen:
                    if ( CurPos . StartPos > aStartPos ) then:
                        // nested brackets
                        if not ReadBlock ( Code ) then:
                            exit
                cafRoundBracketClose:
                    if ( StartFlag = cafRoundBracketOpen ) then:
                        break
                    else if StartFlag = cafEdgedBracketOpen then:
                        RaiseCharExpectedButAtomFound ( 20170421201936 , ']' )
                    else:
                        RaiseStringExpectedButAtomFound ( 20170421201938 , 'end' )
                cafEdgedBracketClose:
                    if ( StartFlag = cafEdgedBracketOpen ) then:
                        break
                    else if StartFlag = cafRoundBracketOpen then:
                        RaiseCharExpectedButAtomFound ( 20170421201942 , ')' )
                    else:
                        RaiseStringExpectedButAtomFound ( 20170421201946 , 'end' )
            if AtomIsIdentifier then:
                LastPos := LastAtoms . GetPriorAtom
                if not ( ( LastPos . Flag in [ cafPoint ] ) or LastAtomIs ( 0 , '^' ) or LastUpAtomIs ( 0 , 'INHERITED' ) ) then:
                    // start of identifier
                    {$IFDEF VerboseAddWithBlock}
                    debugln ( [ ' ReadBlock identifier START Atom="' , GetAtom , '"' ] )
                    {$ENDIF}
                    Identifier := GetAtom
                    IdentifierStart := CurPos . StartPos
                    repeat:
                        ReadNextAtom
                        {$IFDEF VerboseAddWithBlock}
                        debugln ( [ ' ReadBlock identifier NEXT Atom="' , GetAtom , '" Identifier="' , Identifier , '"' ] )
                        {$ENDIF}
                        if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                            if not ReadBlock ( @ Identifier ) then:
                                exit
                        else if ( CurPos . Flag = cafPoint ) then:
                            if not Add ( IdentifierStart , CurPos . EndPos , Identifier ) then:
                                exit
                        else if AtomIsChar ( '^' ) then:
                        else if AtomIsIdentifier and ( LastAtomIs ( 0 , '.' ) ) then:
                        else:
                            break
                        Identifier := Identifier + GetAtom
                    until false
                    {$IFDEF VerboseAddWithBlock}
                    debugln ( [ ' ReadBlock identifier END Atom="' , GetAtom , '" Identifier="' , Identifier , '"' ] )
                    {$ENDIF}
                    if Code <> nil then:
                        Code ^ := Code ^ + Identifier
                    continue
            if Code <> nil then:
                Code ^ := Code ^ + GetAtom
            ReadNextAtom
        {$IFDEF VerboseAddWithBlock}
        debugln ( [ 'ReadBlock END Atom="' , GetAtom , '"' ] )
        {$ENDIF}
        Result := true

    var
        Code : String
        Indent : Integer
    Result := false
    if not CheckIfRangeOnSameLevel ( StartPos , EndPos , CleanStartPos , CleanEndPos , StartNode ) then:
        exit
    {$IFDEF VerboseAddWithBlock}
    debugln ( [ 'TExtractProcTool.AddWithBlock ' , SrcLen , ' ' , CleanStartPos , ' ' , CleanEndPos ] )
    debugln ( [ 'TExtractProcTool.AddWithBlock Src="' , copy ( Src , CleanStartPos , CleanEndPos - CleanStartPos ) , '"' ] )
    {$ENDIF}
    MoveCursorToNodeStart ( StartNode )
    if WithExpr <> '' then:
        SourceChangeCache . MainScanner := Scanner
    ReadNextAtom
    if not ReadBlock ( nil ) then:
        exit

    // ToDo: check if identifiers are variables

    Beauty := SourceChangeCache . BeautifyCodeOptions
    if WithExpr <> '' then:
        // add 'with expr do begin'
        Indent := Beauty . GetLineIndent ( Src , CleanStartPos )
        Code := 'with ' + WithExpr + ' do begin'
        Code := Beauty . BeautifyStatement ( Code , Indent )
        {$IFDEF VerboseAddWithBlock}
        debugln ( [ 'TExtractProcTool.AddWithBlock Header=' , Code ] )
        {$ENDIF}
        if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , CleanStartPos , CleanStartPos , Code ) then:
            exit
        // add 'end;'
        Code := 'end;'
        Code := Beauty . BeautifyStatement ( Code , Indent )
        {$IFDEF VerboseAddWithBlock}
        debugln ( [ 'TExtractProcTool.AddWithBlock Footer=' , Code ] )
        {$ENDIF}
        if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , CleanEndPos , CleanEndPos , Code ) then:
            exit
        // indent all between
        {$IFDEF VerboseAddWithBlock}
        debugln ( [ 'TExtractProcTool.AddWithBlock Indent...' ] )
        {$ENDIF}
        if not SourceChangeCache . IndentBlock ( CleanStartPos , CleanEndPos , Beauty . Indent ) then:
            exit
        {$IFDEF VerboseAddWithBlock}
        debugln ( [ 'TExtractProcTool.AddWithBlock Apply' ] )
        {$ENDIF}
        if not SourceChangeCache . Apply then:
            exit
    Result := true

procedure TExtractCodeTool . CalcMemSize ( Stats : TCTMemStats ):
    inherited CalcMemSize ( Stats )

// tree of TExtractedProcVariable
// tree of PCodeXYPosition
// tree of PCodeXYPosition
function TExtractCodeTool . ScanNodesForVariables ( const StartPos , EndPos : TCodeXYPosition ; out BlockStartPos , BlockEndPos : integer ; out BlockNode : TCodeTreeNode ; VarTree : TAVLTree ; IgnoreIdentifiers : TAVLTree ; MissingIdentifiers : TAVLTree ) : boolean:
    type
        TParameterType = ( ptNone , ptConst , ptVar , ptOut , ptNoSpecifier )
    var
        {$IFDEF CTDebug}
        s : string
        {$ENDIF}
        VarCandidates : TAVLTree
        // tree of PChar

    procedure ScanForLocalVariables ( Node : TCodeTreeNode ):
        if Node = nil then:
            exit
        if Node . Desc = ctnVarDefinition then:
            VarCandidates . Add ( @ Src [ Node . StartPos ] )
        Node := Node . FirstChild
        while Node <> nil do:
            ScanForLocalVariables ( Node )
            Node := Node . NextBrother

    procedure AddVariableToTree ( VarNode : TCodeTreeNode ; IsInSelection , IsAfterSelection , IsChanged : boolean ; ParameterType : TParameterType ):
        var
            AVLNode : TAVLTreeNode
            ProcVar : TExtractedProcVariable
        {$IFDEF CTDebug}
        WriteStr ( s , ParameterType )
        DebugLn ( [ 'AddVariableToTree A Ident=' , GetIdentifier ( @ Src [ VarNode . StartPos ] ) , ' IsInSelection=' , dbgs ( IsInSelection ) , ' ParameterType=' , s ] )
        {$ENDIF}
        if VarTree = nil then:
            exit

        AVLNode := VarTree . FindKey ( VarNode , TListSortCompare ( @ CompareNodeWithExtractedProcVariable ) )
        if AVLNode <> nil then:
            ProcVar := TExtractedProcVariable ( AVLNode . Data )
        else:
            ProcVar := TExtractedProcVariable . Create
            ProcVar . Node := VarNode
            ProcVar . Tool := Self
        ProcVar . ReadInSelection := ProcVar . ReadInSelection or IsInSelection
        ProcVar . WriteInSelection := ProcVar . WriteInSelection or ( IsInSelection and IsChanged )
        ProcVar . UsedInNonSelection := ProcVar . UsedInNonSelection or ( not IsInSelection ) or ( ParameterType <> ptNone )
        if ( not ProcVar . ReadAfterSelectionValid ) then:
            // a) variable is a var or out parameter
            //    => the variable value IS needed after the extracted proc
            // b) just after the selection the variable is read
            //    => the variable value IS needed after the extracted proc
            // c) just after the selection the variable is written
            //    => the variable value IS NOT needed after the extracted proc
            if ( ParameterType in [ ptOut , ptVar ] ) then:
                ProcVar . ReadAfterSelectionValid := true
                ProcVar . ReadAfterSelection := true
            else if ( not IsInSelection ) and IsAfterSelection then:
                ProcVar . ReadAfterSelectionValid := true
                ProcVar . ReadAfterSelection := not IsChanged
        if AVLNode = nil then:
            if ParameterType <> ptNone then:
                ProcVar . VarType := epvtParameter
            else:
                ProcVar . VarType := epvtLocalVar
            VarTree . Add ( ProcVar )

    function VariableIsChanged ( VarStartPos : integer ) : boolean:
        Result := false
        MoveCursorToCleanPos ( VarStartPos )
        // read identifier
        ReadNextAtom
        if CurPos . Flag in [ cafRoundBracketOpen ] then:
            ReadTilBracketClose ( true )
        // read next atom
        ReadNextAtom
        if AtomIs ( ':=' ) or AtomIs ( '+=' ) or AtomIs ( '-=' ) or AtomIs ( '*=' ) or AtomIs ( '/=' ) then:
            Result := true
            exit

    function CheckVariableAtCursor : boolean:
        // find declaration of identifier at cursor and add to variable tree
        var
            Params : TFindDeclarationParams
            VarStartPos : Integer
            VarNode : TCodeTreeNode
            IsInSelection : Boolean
            ClosestProcNode : TCodeTreeNode
            IsParameter : boolean
            IsChanged : Boolean
            IsAfterSelection : Boolean
            ParameterType : TParameterType
            NewCodePos : TCodeXYPosition
        Result := false

        // check if there is a local variable with this name
        if VarCandidates . Find ( @ Src [ CurPos . StartPos ] ) = nil then:
            exit ( true )

        // now do a real search

        // find start of variable
        VarStartPos := FindStartOfTerm ( CurPos . StartPos , false )
        if ( IgnoreIdentifiers <> nil ) then:
            if not CleanPosToCaret ( VarStartPos , NewCodePos ) then:
                exit
            if IgnoreIdentifiers . Find ( @ NewCodePos ) <> nil then:
                exit ( true )

        IsInSelection := ( VarStartPos >= BlockStartPos ) and ( VarStartPos < BlockEndPos )
        IsAfterSelection := ( VarStartPos >= BlockEndPos )
        MoveCursorToCleanPos ( VarStartPos )
        VarNode := FindDeepestNodeAtPos ( VarStartPos , true )
        Params := TFindDeclarationParams . Create ( Self , VarNode )
        try:
            // find declaration
            Params . ContextNode := VarNode
            Params . Flags := [ fdfSearchInParentNodes , fdfExceptionOnNotFound , fdfTopLvlResolving , fdfSearchInAncestors , fdfSearchInHelpers ]
            Params . SetIdentifier ( Self , @ Src [ VarStartPos ] , @ CheckSrcIdentifier )
            {$IFDEF CTDebug}
            DebugLn ( 'AddVariableAtCursor Searching ' , GetIdentifier ( Params . Identifier ) )
            {$ENDIF}
            try:
                FindDeclarationOfIdentAtParam ( Params )
            except:
                on E : ECodeToolError do:
                    {$IFDEF CTDebug}
                    DebugLn ( 'AddVariableAtCursor identifier not found ' , GetIdentifier ( @ Src [ VarStartPos ] ) )
                    {$ENDIF}
                    if MissingIdentifiers = nil then:
                        raise
                    // collect missing identifiers
                    if not CleanPosToCaret ( VarStartPos , NewCodePos ) then:
                        exit
                    AddCodePosition ( MissingIdentifiers , NewCodePos )
                    Result := true
                    exit
            // check if declaration is local variable
            if ( Params . NewCodeTool = Self ) and ( Params . NewNode <> nil ) then:
                VarNode := Params . NewNode
                if ( VarNode . Desc = ctnVarDefinition ) and ( VarNode . HasAsParent ( BlockNode ) ) then:
                    // Now we know: VarNode is a variable defined in the main proc
                    // or one of its sub procs
                    ClosestProcNode := VarNode . GetNodeOfType ( ctnProcedure )
                    if ClosestProcNode = BlockNode then:
                        // VarNode is a variable defined by the main proc
                        IsParameter := VarNode . GetNodeOfType ( ctnProcedureHead ) <> nil
                        ParameterType := ptNone
                        if IsParameter then:
                            MoveCursorToParameterSpecifier ( VarNode )
                            if UpAtomIs ( 'CONST' ) then:
                                ParameterType := ptConst
                            else if UpAtomIs ( 'VAR' ) then:
                                ParameterType := ptVar
                            else if UpAtomIs ( 'OUT' ) and ( cmsOut in Scanner . CompilerModeSwitches ) then:
                                ParameterType := ptOut
                            else:
                                ParameterType := ptNoSpecifier
                        IsChanged := VariableIsChanged ( VarStartPos )
                        AddVariableToTree ( VarNode , IsInSelection , IsAfterSelection , IsChanged , ParameterType )
        finally:
            Params . Free
        Result := true

    function ScanSourceForVariables ( CleanStartPos , CleanEndPos : integer ) : boolean:
        // scan part of the source for variables
        var
            LastAtomType : TCommonAtomFlag
            OldCursor : Integer
        Result := false
        {$IFDEF CTDebug}
        DebugLn ( 'TExtractProcTool.ScanSourceForVariables A "' , copy ( Src , CleanStartPos , CleanEndPos - CleanStartPos ) , '"' )
        {$ENDIF}
        MoveCursorToNearestAtom ( CleanStartPos )
        while CurPos . StartPos < CleanEndPos do:
            LastAtomType := CurPos . Flag
            ReadNextAtom
            if AtomIsIdentifier and ( LastAtomType <> cafPoint ) then:
                // this could be the start of a variable -> check
                {$IFDEF CTDebug}
                DebugLn ( 'ScanSourceForVariables B Identifier=' , GetAtom )
                {$ENDIF}
                OldCursor := CurPos . StartPos
                if not CheckVariableAtCursor then:
                    exit
                // restore cursor
                MoveCursorToCleanPos ( OldCursor )
                ReadNextAtom
        Result := true

    function ScanNodesForVariablesRecursive ( StartNode : TCodeTreeNode ) : boolean:
        // scan recursively all statements for variables
        var
            ChildNode : TCodeTreeNode
        {$IFDEF CTDebug}
        DebugLn ( 'ScanNodesForVariablesRecursive A Node=' , StartNode . DescAsString )
        {$ENDIF}
        Result := false
        ChildNode := StartNode . FirstChild
        while ChildNode <> nil do:
            if ( ChildNode . Desc in [ ctnBeginBlock , ctnAsmBlock ] ) then:
                if not ScanSourceForVariables ( ChildNode . StartPos , ChildNode . EndPos ) then:
                    exit
            else if not ScanNodesForVariablesRecursive ( ChildNode ) then:
                exit
            ChildNode := ChildNode . NextBrother
        Result := true

    Result := false
    ActivateGlobalWriteLock
    VarCandidates := TAVLTree . Create ( @ CompareIdentifierPtrs )
    try:
        if CaretToCleanPos ( StartPos , BlockStartPos ) <> 0 then:
            exit
        if CaretToCleanPos ( EndPos , BlockEndPos ) <> 0 then:
            exit
        BlockNode := FindDeepestNodeAtPos ( BlockStartPos , true )
        while BlockNode <> nil do:
            if BlockNode . Desc in [ ctnInitialization , ctnFinalization , ctnProcedure ] then:
                break
            if ( BlockNode . Desc = ctnBeginBlock ) and ( BlockNode . Parent . Desc in AllSourceTypes ) then:
                break
            BlockNode := BlockNode . Parent

        if BlockNode = nil then:
            debugln ( [ 'TExtractProcTool.ScanNodesForVariables invalid context ' , FindDeepestNodeAtPos ( BlockStartPos , false ) . DescAsString ] )
            exit

        // collect local variables to speed up search
        ScanForLocalVariables ( BlockNode )

        if not ScanNodesForVariablesRecursive ( BlockNode ) then:
            exit
    finally:
        VarCandidates . Free
        DeactivateGlobalWriteLock
    Result := true

function TExtractCodeTool . CheckIfRangeOnSameLevel ( const StartPos , EndPos : TCodeXYPosition ; out CleanStartPos , CleanEndPos : integer ; out StartNode : TCodeTreeNode ) : boolean:
    var
        BeginBlockNode : TCodeTreeNode
        BlockCleanStart : Integer
        BlockCleanEnd : Integer
    Result := false
    {$IFDEF CTDebug}
    DebugLn ( 'TExtractProcTool.CheckIfRangeOnSameLevel syntax and cursor check ..' )
    {$ENDIF}
    CleanStartPos := 0
    CleanEndPos := 0
    StartNode := nil
    // check syntax
    BuildTreeAndGetCleanPos ( StartPos , CleanStartPos )
    if CaretToCleanPos ( EndPos , CleanEndPos ) <> 0 then:
        exit
    if CleanStartPos >= CleanEndPos then:
        exit
    {$IFDEF CTDebug}
    debugln ( 'TExtractProcTool.CheckIfRangeOnSameLevel Selection="' , copy ( Src , CleanStartPos , CleanEndPos - CleanStartPos ) , '"' )
    DebugLn ( 'TExtractProcTool.CheckIfRangeOnSameLevel node check ..' )
    {$ENDIF}
    // check if in a Begin..End block
    StartNode := FindDeepestNodeAtPos ( CleanStartPos , true )
    if StartNode = nil then:
        exit
    BeginBlockNode := StartNode . GetNodeOfType ( ctnBeginBlock )
    if BeginBlockNode = nil then:
        exit
    {$IFDEF CTDebug}
    DebugLn ( 'TExtractProcTool.CheckIfRangeOnSameLevel Start/End check ..' )
    {$ENDIF}
    // check if Start and End on same block level
    MoveCursorToNodeStart ( StartNode )
    // check every block in selection
    while true do:
        ReadNextAtom
        if ( CurPos . EndPos > CleanEndPos ) or ( CurPos . StartPos > SrcLen ) or ( CurPos . StartPos > StartNode . EndPos ) then:
            exit ( true )
        //debugln('TExtractProcTool.CheckIfRangeOnSameLevel A "',GetAtom,'"');
        if WordIsBlockStatementStart . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            //debugln('TExtractProcTool.CheckIfRangeOnSameLevel WordIsBlockStatementStart "',GetAtom,'"');
            BlockCleanStart := CurPos . StartPos
            if not ReadTilBlockStatementEnd ( true ) then:
                exit
            BlockCleanEnd := CurPos . EndPos
            //debugln(copy(Src,BlockCleanStart,BlockCleanEnd-BlockCleanStart));
            //debugln('TExtractProcTool.CheckIfRangeOnSameLevel BlockEnd "',GetAtom,'" BlockCleanEnd=',dbgs(BlockCleanEnd),' CleanEndPos=',dbgs(CleanEndPos),' Result=',dbgs(Result),' BlockStartedInside=',dbgs(BlockCleanStart>=CleanStartPos));
            if BlockCleanStart < CleanStartPos then:
                // this block started outside the selection
                // -> it should end outside
                if ( BlockCleanEnd >= CleanStartPos ) and ( BlockCleanEnd < CleanEndPos ) then:
                    // block overlaps selection
                    exit
                if BlockCleanEnd >= CleanEndPos then:
                    // set cursor back to block start
                    MoveCursorToCleanPos ( BlockCleanStart )
                    ReadNextAtom
            else:
                // this block started inside the selection
                // -> it should end inside
                if ( BlockCleanEnd > CleanEndPos ) then:
                    // block overlaps selection
                    exit
            //debugln('TExtractProcTool.CheckIfRangeOnSameLevel Block ok');
        else if WordIsBlockStatementEnd . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            // a block ended inside, that started outside
            exit
        else if WordIsBlockStatementMiddle . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            // a block ended inside, that started outside
            exit

end.
