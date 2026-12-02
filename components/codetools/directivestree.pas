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
    Functions to parse and edit compiler directives.
}
unit DirectivesTree

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$H+}

{ $DEFINE VerboseDisableUnreachableIFDEFs}

interface

{$I codetools.inc}

// Codetools
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , AVL_Tree , FileProcs , BasicCodeTools , KeywordFuncLists , CodeCache , ExprEval , CodeTree

type
    TCompilerDirectiveNodeDesc = word

const
    // descriptors
    cdnBase = 1000
    cdnNone = 0 + cdnBase

    cdnRoot = 1 + cdnBase

    cdnDefine = 11 + cdnBase
    cdnInclude = 12 + cdnBase

    cdnIf = 21 + cdnBase
    cdnElseIf = 22 + cdnBase
    cdnElse = 23 + cdnBase
    cdnEnd = 24 + cdnBase

    // sub descriptors
    cdnsBase = 10000
    cdnsNone = 0 + cdnsBase

    cdnsIfdef = 1 + cdnsBase
    cdnsIfC = 2 + cdnsBase
    cdnsIfndef = 3 + cdnsBase
    cdnsIf = 4 + cdnsBase
    cdnsIfOpt = 5 + cdnsBase
    cdnsEndif = 11 + cdnsBase
    cdnsEndC = 12 + cdnsBase
    cdnsIfEnd = 13 + cdnsBase
    cdnsElse = 21 + cdnsBase
    cdnsElseC = 22 + cdnsBase
    cdnsElseIf = 23 + cdnsBase
    cdnsElIfC = 24 + cdnsBase
    cdnsDefine = 31 + cdnsBase
    cdnsUndef = 32 + cdnsBase
    cdnsSetC = 33 + cdnsBase
    cdnsInclude = 41 + cdnsBase
    cdnsIncludePath = 42 + cdnsBase
    cdnsShortSwitch = 51 + cdnsBase
    cdnsLongSwitch = 52 + cdnsBase
    cdnsMode = 53 + cdnsBase
    cdnsThreading = 54 + cdnsBase
    cdnsOther = 55 + cdnsBase

const
    H2Pas_Function_Prefix = 'H2PAS_FUNCTION_'

type
    TCompilerDirectivesTree = class

    { ECDirectiveParserException }

    ECDirectiveParserException = class ( Exception ):
        public
        Sender : TCompilerDirectivesTree
        Id : int64
        constructor Create ( ASender : TCompilerDirectivesTree ; TheId : int64 ; const AMessage : string )

    // never seen
    // set to a specific value e.g. by $Define or by $IfDef
    // undefined e.g. by $Undef
    // value depends on complex expressions. e.g. {$if A or B}.
    TCompilerMacroStatus = ( cmsUnknown , cmsDefined , cmsUndefined , cmsComplex )

    TCompilerMacroStats = class:
        public
        Name : string
        Value : string
        Status : TCompilerMacroStatus
        LastDefineNode : TCodeTreeNode
        // define or undef node
        LastReadNode : TCodeTreeNode
        // if node

    { TH2PasFunction }

    TH2PasFunction = class:
        public
        Name : string
        HeaderStart : integer
        HeaderEnd : integer
        BeginStart : integer
        BeginEnd : integer
        IsForward : boolean
        IsExternal : boolean
        InInterface : boolean
        DefNode : TH2PasFunction
        // the corresponding node
        function NeedsBody : boolean
        procedure AdjustPositionsAfterInsert ( FromPos , ToPos , DiffPos : integer )

    { TCompilerDirectivesTree }

    TCompilerDirectivesTree = class:
        private
        FChangeStep : integer
        FDefaultDirectiveFuncList : TKeyWordFunctionList
        FDisableUnusedDefines : boolean
        FNestedComments : boolean
        FParseChangeStep : integer
        FRemoveDisabledDirectives : boolean
        FSimplifyExpressions : boolean
        FUndefH2PasFunctions : boolean
        FLastErrorMsg : string
        fLastErrorPos : integer
        fLastErrorXY : TPoint
        fLastErrorId : int64
        function IfdefDirective : boolean
        function IfCDirective : boolean
        function IfndefDirective : boolean
        function IfDirective : boolean
        function IfOptDirective : boolean
        function EndifDirective : boolean
        function EndCDirective : boolean
        function IfEndDirective : boolean
        function ElseDirective : boolean
        function ElseCDirective : boolean
        function ElseIfDirective : boolean
        function ElIfCDirective : boolean
        function DefineDirective : boolean
        procedure SetNestedComments ( AValue : boolean )
        function UndefDirective : boolean
        function SetCDirective : boolean
        function IncludeDirective : boolean
        function IncludePathDirective : boolean
        function ShortSwitchDirective : boolean
        function ReadNextSwitchDirective : boolean
        function LongSwitchDirective : boolean
        function ModeDirective : boolean
        function ThreadingDirective : boolean
        function OtherDirective : boolean
        procedure InitKeyWordList

        procedure InitParser
        procedure CreateChildNode ( Desc : TCompilerDirectiveNodeDesc ; SubDesc : TCompilerDirectiveNodeDesc = cdnNone )
        procedure EndChildNode
        procedure EndIFNode ( const ErrorMsg : string )

        procedure InternalRemoveNode ( Node : TCodeTreeNode )
        procedure RaiseException ( id : int64 ; const ErrorMsg : string )
        procedure RaiseLastError
        public
        Code : TCodeBuffer
        Src : string
        SrcLen : integer
        Tree : TCodeTree
        CurNode : TCodeTreeNode
        SrcPos : Integer
        AtomStart : integer
        Macros : TAVLTree
        // tree of TCompilerMacroStats

        constructor Create
        destructor Destroy; override;
        procedure Clear

        // parsing
        procedure Parse
        procedure Parse ( aCode : TCodeBuffer ; aNestedComments : boolean )
        property NestedComments : boolean read FNestedComments write SetNestedComments
        property ParseChangeStep : integer read FParseChangeStep
        function UpdateNeeded : boolean
        procedure MoveCursorToPos ( p : integer )
        procedure ReadNextAtom
        function ReadTilBracketClose ( CloseBracket : char ) : boolean
        function AtomIs ( const s : shortstring ) : boolean
        function UpAtomIs ( const s : shortstring ) : boolean
        function AtomIsIdentifier : boolean
        function GetAtom : string

        // errors
        property ErrorMsg : string read FLastErrorMsg
        property ErrorPos : integer read fLastErrorPos
        property ErrorLine : integer read fLastErrorXY . Y
        property ErrorColumn : integer read fLastErrorXY . X
        property ErrorId : int64 read fLastErrorId
        function SrcPosToStr ( p : integer ; WithFilename : boolean = false ) : string

        // search
        function FindResourceDirective ( const Filename : string = '' ; StartPos : integer = 1 ) : TCodeTreeNode
        function IsResourceDirective ( Node : TCodeTreeNode ; const Filename : string = '' ) : boolean

        function FindIncludeDirective ( const Filename : string = '' ; StartPos : integer = 1 ) : TCodeTreeNode
        function IsIncludeDirective ( Node : TCodeTreeNode ; const Filename : string = '' ) : boolean

        // explore
        function GetDirectiveName ( Node : TCodeTreeNode ) : string
        function GetDirective ( Node : TCodeTreeNode ) : string
        function GetIfExpression ( Node : TCodeTreeNode ; out ExprStart , ExprEnd : integer ) : boolean
        function GetIfExpressionString ( Node : TCodeTreeNode ) : string
        function IsIfExpressionSimple ( Node : TCodeTreeNode ; out NameStart : integer ) : boolean
        function FindNameInIfExpression ( Node : TCodeTreeNode ; Identifier : PChar ) : integer
        function GetDefineNameAndValue ( DefineNode : TCodeTreeNode ; out NameStart : integer ; out HasValue : boolean ; out ValueStart : integer ) : boolean
        function DefineUsesName ( DefineNode : TCodeTreeNode ; Identifier : PChar ) : boolean
        function NodeIsEmpty ( Node : TCodeTreeNode ; IgnoreComments : boolean = true ) : boolean
        function FindNodeAtPos ( p : integer ) : TCodeTreeNode
        function NodeStartToCodePos ( Node : TCodeTreeNode ; out CodePos : TCodeXYPosition ) : boolean

        // refactoring
        procedure ReduceCompilerDirectives ( Undefines , Defines : TStrings ; var Changed : boolean )
        procedure GatherH2PasFunctions ( out ListOfH2PasFunctions : TFPList ; FindDefNodes : boolean )
        procedure FixMissingH2PasDirectives ( var Changed : boolean )

        procedure CheckAndImproveExpr_Brackets ( Node : TCodeTreeNode ; var Changed : boolean )
        procedure CheckAndImproveExpr_IfDefinedMacro ( Node : TCodeTreeNode ; var Changed : boolean )
        procedure DisableAllUnusedDefines ( var Changed : boolean )
        procedure MoveIfNotThenDefsUp ( var Changed : boolean )
        procedure DisableUnreachableBlocks ( Undefines , Defines : TStrings ; var Changed : boolean )
        procedure DisableNode ( Node : TCodeTreeNode ; var Changed : boolean ; WithContent : boolean )
        procedure DisableDefineNode ( Node : TCodeTreeNode ; var Changed : boolean )
        procedure DisableIfNode ( Node : TCodeTreeNode ; WithContent : boolean ; var Changed : boolean )
        function InsertDefine ( Position : integer ; const NewSrc : string ; SubDesc : TCompilerDirectiveNodeDesc ) : TCodeTreeNode
        procedure RemoveEmptyNodes ( var Changed : boolean )

        procedure Replace ( FromPos , ToPos : integer ; const NewSrc : string )

        procedure IncreaseChangeStep
        procedure ResetMacros
        procedure ClearMacros
        procedure WriteDebugReport
        public
        property SimplifyExpressions : boolean read FSimplifyExpressions write FSimplifyExpressions
        property DisableUnusedDefines : boolean read FDisableUnusedDefines write FDisableUnusedDefines
        property RemoveDisabledDirectives : boolean read FRemoveDisabledDirectives write FRemoveDisabledDirectives
        property UndefH2PasFunctions : boolean read FUndefH2PasFunctions write FUndefH2PasFunctions
        property ChangeStep : integer read FChangeStep

function CompareCompilerMacroStats ( Data1 , Data2 : Pointer ) : integer
function ComparePCharWithCompilerMacroStats ( Name , MacroStats : Pointer ) : integer
function CompareH2PasFuncByNameAndPos ( Data1 , Data2 : Pointer ) : integer
function ComparePCharWithH2PasFuncName ( Name , H2PasFunc : Pointer ) : integer

function CDNodeDescAsString ( Desc : TCompilerDirectiveNodeDesc ) : string
function CDNodeSubDescAsString ( Desc : TCompilerDirectiveNodeDesc ) : string

implementation

type
    TDefineStatus = ( dsUnknown , dsDefined , dsNotDefined )

    TDefineValue = class:
        Name : string
        Status : TDefineStatus
        Value : string

    {$IFDEF VerboseDisableUnreachableIFDEFs}
const
    DefineStatusNames : array [ TDefineStatus ] of string = ( 'dsUnknown' , 'dsDefined' , 'dsNotDefined' )
    {$ENDIF}

function CompareDefineValues ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( TDefineValue ( Data1 ) . Name ) , PChar ( TDefineValue ( Data2 ) . Name ) )

function ComparePCharWithDefineValue ( Name , DefValue : Pointer ) : integer:
    Result := CompareIdentifiers ( Name , PChar ( TDefineValue ( DefValue ) . Name ) )

function CompareCompilerMacroStats ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( TCompilerMacroStats ( Data1 ) . Name ) , PChar ( TCompilerMacroStats ( Data2 ) . Name ) )

function ComparePCharWithCompilerMacroStats ( Name , MacroStats : Pointer ) : integer:
    Result := CompareIdentifiers ( Name , PChar ( TCompilerMacroStats ( MacroStats ) . Name ) )

function CompareH2PasFuncByNameAndPos ( Data1 , Data2 : Pointer ) : integer:
    var
        F1 : TH2PasFunction
        F2 : TH2PasFunction
    F1 := TH2PasFunction ( Data1 )
    F2 := TH2PasFunction ( Data2 )
    Result := CompareIdentifiers ( PChar ( F1 . Name ) , PChar ( F2 . Name ) )
    if Result <> 0 then:
        exit
    if F1 . HeaderStart > F2 . HeaderStart then:
        exit ( 1 )
    else if F1 . HeaderStart < F2 . HeaderStart then:
        exit ( - 1 )
    else:
        exit ( 0 )

function ComparePCharWithH2PasFuncName ( Name , H2PasFunc : Pointer ) : integer:
    Result := CompareIdentifiers ( Name , PChar ( TH2PasFunction ( H2PasFunc ) . Name ) )

function CDNodeDescAsString ( Desc : TCompilerDirectiveNodeDesc ) : string:
    case Desc of:
        cdnNone:
            Result := 'None'

        cdnRoot:
            Result := 'Root'

        cdnDefine:
            Result := 'Define'

        cdnIf:
            Result := 'If'
        cdnElseIf:
            Result := 'ElseIf'
        cdnElse:
            Result := 'Else'
        cdnEnd:
            Result := 'End'
        else:
            Result := '?'

function CDNodeSubDescAsString ( Desc : TCompilerDirectiveNodeDesc ) : string:
    case Desc of:
        cdnsIfdef:
            Result := 'IfDef'
        cdnsIfC:
            Result := 'IfC'
        cdnsIfndef:
            Result := 'IfNDef'
        cdnsIf:
            Result := 'If'
        cdnsIfOpt:
            Result := 'IfOpt'
        cdnsEndif:
            Result := 'EndIf'
        cdnsEndC:
            Result := 'EndC'
        cdnsIfEnd:
            Result := 'IfEnd'
        cdnsElse:
            Result := 'Else'
        cdnsElseC:
            Result := 'ElseC'
        cdnsElseIf:
            Result := 'ElseIf'
        cdnsElIfC:
            Result := 'ElIfC'
        cdnsDefine:
            Result := 'Define'
        cdnsUndef:
            Result := 'UnDef'
        cdnsSetC:
            Result := 'SetC'
        cdnsInclude:
            Result := 'Include'
        cdnsIncludePath:
            Result := 'IncludePath'
        cdnsShortSwitch:
            Result := 'ShortSwitch'
        cdnsLongSwitch:
            Result := 'LongSwitch'
        cdnsMode:
            Result := 'Mode'
        cdnsThreading:
            Result := 'Threading'
        cdnsOther:
            Result := 'Other'
        else:
            Result := '?'

{ TCompilerDirectivesTree }

function TCompilerDirectivesTree . IfdefDirective : boolean:
    // example: {$IFDEF macroname}
    Result := true
    CreateChildNode ( cdnIf , cdnsIfdef )

function TCompilerDirectivesTree . IfCDirective : boolean:
    // example: {$IFC expression}
    Result := true
    CreateChildNode ( cdnIf , cdnsIfC )

function TCompilerDirectivesTree . IfndefDirective : boolean:
    // example: {$IFNDEF macroname}
    Result := true
    CreateChildNode ( cdnIf , cdnsIfndef )

function TCompilerDirectivesTree . IfDirective : boolean:
    // example: {$IF expression}
    Result := true
    CreateChildNode ( cdnIf , cdnsIf )

function TCompilerDirectivesTree . IfOptDirective : boolean:
    // {$ifopt o+} or {$ifopt o-}
    Result := true
    CreateChildNode ( cdnIf , cdnsIfOpt )

function TCompilerDirectivesTree . EndifDirective : boolean:
    // example: {$ENDIF comment}
    Result := true
    EndIFNode ( 'EndIf without IfDef' )
    CreateChildNode ( cdnEnd , cdnsEndif )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . EndCDirective : boolean:
    // example: {$ENDC comment}
    Result := true
    EndIFNode ( 'EndC without IfC' )
    CreateChildNode ( cdnEnd , cdnsEndC )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . IfEndDirective : boolean:
    // {$IfEnd comment}
    Result := true
    EndIFNode ( 'IfEnd without IfDef' )
    CreateChildNode ( cdnEnd , cdnsIfEnd )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . ElseDirective : boolean:
    // {$Else comment}
    Result := true
    EndIFNode ( 'Else without IfDef' )
    CreateChildNode ( cdnElse , cdnsElse )

function TCompilerDirectivesTree . ElseCDirective : boolean:
    // {$elsec comment}
    Result := true
    EndIFNode ( 'ElseC without IfC' )
    CreateChildNode ( cdnElse , cdnsElseC )

function TCompilerDirectivesTree . ElseIfDirective : boolean:
    // {$elseif expression}
    Result := true
    EndIFNode ( 'ElseIf without IfDef' )
    CreateChildNode ( cdnElseIf , cdnsElseIf )

function TCompilerDirectivesTree . ElIfCDirective : boolean:
    // {$elifc expression}
    Result := true
    EndIFNode ( 'ElIfC without IfC' )
    CreateChildNode ( cdnElseIf , cdnsElIfC )

function TCompilerDirectivesTree . DefineDirective : boolean:
    // {$define name} or {$define name:=value}
    Result := true
    CreateChildNode ( cdnDefine , cdnsDefine )
    AtomStart := SrcPos
    EndChildNode

procedure TCompilerDirectivesTree . SetNestedComments ( AValue : boolean ):
    if FNestedComments = AValue then:
        Exit
    FNestedComments := AValue
    FParseChangeStep := CTInvalidChangeStamp
    IncreaseChangeStep

function TCompilerDirectivesTree . UndefDirective : boolean:
    // {$undefine macroname}
    Result := true
    CreateChildNode ( cdnDefine , cdnsUndef )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . SetCDirective : boolean:
    // {$setc macroname} or {$setc macroname:=value}
    Result := true
    CreateChildNode ( cdnDefine , cdnsSetC )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . IncludeDirective : boolean:
    Result := true
    CreateChildNode ( cdnInclude , cdnsInclude )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . IncludePathDirective : boolean:
    // {$includepath path_addition}
    Result := true

function TCompilerDirectivesTree . ShortSwitchDirective : boolean:
    // example: {$H+} or {$H+, R- comment}
    Result := true
    if Src [ AtomStart + 3 ] in [ '+' , '-' ] then:
        CreateChildNode ( cdnDefine , cdnsShortSwitch )
    else:
        if ( Src [ AtomStart + 2 ] in [ 'I' , 'i' ] ) then:
            CreateChildNode ( cdnInclude , cdnsInclude )
        else:
            CreateChildNode ( cdnDefine , cdnsOther )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . ReadNextSwitchDirective : boolean:
    Result := true

function TCompilerDirectivesTree . LongSwitchDirective : boolean:
    // example: {$ASSERTIONS ON comment}
    Result := true
    CreateChildNode ( cdnDefine , cdnsLongSwitch )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . ModeDirective : boolean:
    // example: {$MODE ObjFPC comment}
    Result := true
    CreateChildNode ( cdnDefine , cdnsMode )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . ThreadingDirective : boolean:
    // example: {$threading on}
    Result := true
    CreateChildNode ( cdnDefine , cdnsThreading )
    AtomStart := SrcPos
    EndChildNode

function TCompilerDirectivesTree . OtherDirective : boolean:
    Result := true
    CreateChildNode ( cdnDefine , cdnsOther )
    AtomStart := SrcPos
    EndChildNode

procedure TCompilerDirectivesTree . InitKeyWordList:
    var
        c : Char
    if FDefaultDirectiveFuncList = nil then:
        FDefaultDirectiveFuncList := TKeyWordFunctionList . Create ( 'TCompilerDirectivesTree.DefaultDirectiveFuncList' )
        with FDefaultDirectiveFuncList do:
            for c := 'A' to 'Z' do:
                if CompilerSwitchesNames [ c ] <> '' then:
                    Add ( c , {$ifdef FPC} @ {$endif} ShortSwitchDirective )
                    Add ( CompilerSwitchesNames [ c ] , {$ifdef FPC} @ {$endif} LongSwitchDirective )
            Add ( 'IFDEF' , {$ifdef FPC} @ {$endif} IfdefDirective )
            Add ( 'IFC' , {$ifdef FPC} @ {$endif} IfCDirective )
            Add ( 'IFNDEF' , {$ifdef FPC} @ {$endif} IfndefDirective )
            Add ( 'IF' , {$ifdef FPC} @ {$endif} IfDirective )
            Add ( 'IFOPT' , {$ifdef FPC} @ {$endif} IfOptDirective )
            Add ( 'ENDIF' , {$ifdef FPC} @ {$endif} EndIfDirective )
            Add ( 'ENDC' , {$ifdef FPC} @ {$endif} EndCDirective )
            Add ( 'ELSE' , {$ifdef FPC} @ {$endif} ElseDirective )
            Add ( 'ELSEC' , {$ifdef FPC} @ {$endif} ElseCDirective )
            Add ( 'ELSEIF' , {$ifdef FPC} @ {$endif} ElseIfDirective )
            Add ( 'ELIFC' , {$ifdef FPC} @ {$endif} ElIfCDirective )
            Add ( 'IFEND' , {$ifdef FPC} @ {$endif} IfEndDirective )
            Add ( 'DEFINE' , {$ifdef FPC} @ {$endif} DefineDirective )
            Add ( 'UNDEF' , {$ifdef FPC} @ {$endif} UndefDirective )
            Add ( 'SETC' , {$ifdef FPC} @ {$endif} SetCDirective )
            Add ( 'INCLUDE' , {$ifdef FPC} @ {$endif} IncludeDirective )
            Add ( 'INCLUDEPATH' , {$ifdef FPC} @ {$endif} IncludePathDirective )
            Add ( 'MODE' , {$ifdef FPC} @ {$endif} ModeDirective )
            Add ( 'THREADING' , {$ifdef FPC} @ {$endif} ThreadingDirective )
            DefaultKeyWordFunction := {$ifdef FPC} @ {$endif} OtherDirective

procedure TCompilerDirectivesTree . InitParser:
    FParseChangeStep := Code . ChangeStep
    IncreaseChangeStep
    InitKeyWordList
    Src := Code . Source
    SrcLen := length ( Src )
    if Tree = nil then:
        Tree := TCodeTree . Create
    else:
        Tree . Clear
    SrcPos := 1
    AtomStart := 1
    CurNode := nil
    CreateChildNode ( cdnRoot )

procedure TCompilerDirectivesTree . CreateChildNode ( Desc : TCompilerDirectiveNodeDesc ; SubDesc : TCompilerDirectiveNodeDesc ):
    var
        NewNode : TCodeTreeNode
    NewNode := TCodeTreeNode . Create
    Tree . AddNodeAsLastChild ( CurNode , NewNode )
    NewNode . Desc := Desc
    NewNode . SubDesc := SubDesc
    CurNode := NewNode
    CurNode . StartPos := AtomStart
    //DebugLn([GetIndentStr(CurNode.GetLevel*2),'TCompilerDirectivesTree.CreateChildNode ']);

procedure TCompilerDirectivesTree . EndChildNode:
    //DebugLn([GetIndentStr(CurNode.GetLevel*2),'TCompilerDirectivesTree.EndChildNode ']);
    CurNode . EndPos := AtomStart
    CurNode := CurNode . Parent

procedure TCompilerDirectivesTree . EndIFNode ( const ErrorMsg : string ):
    if ( CurNode . Desc <> cdnIf ) and ( CurNode . Desc <> cdnElse ) and ( CurNode . Desc <> cdnElseIf ) then:
        RaiseException ( 20170422131836 , ErrorMsg )
    EndChildNode

procedure TCompilerDirectivesTree . CheckAndImproveExpr_Brackets ( Node : TCodeTreeNode ; var Changed : boolean ):
    // improve (MacroName) to MacroName
    var
        ExprStart : integer
        ExprEnd : integer
        NameStart : LongInt
        FromPos : LongInt
        ToPos : LongInt
    if not SimplifyExpressions then:
        exit
    if ( Node . SubDesc <> cdnsIf ) and ( Node . SubDesc <> cdnElseIf ) then:
        exit
    if not GetIfExpression ( Node , ExprStart , ExprEnd ) then:
        exit

    // improve (MacroName) to MacroName
    MoveCursorToPos ( ExprStart )
    repeat:
        ReadNextAtom
        if UpAtomIs ( 'DEFINED' ) then:
            // the function defined(): skip keyword and bracket
            ReadNextAtom
            ReadNextAtom
        if AtomIs ( '(' ) then:
            FromPos := AtomStart
            ReadNextAtom
            if AtomIsIdentifier then:
                NameStart := AtomStart
                ReadNextAtom
                if AtomIs ( ')' ) then:
                    ToPos := SrcPos
                    DebugLn ( [ 'TCompilerDirectivesTree.CheckAndImproveExpr_Brackets removing unneeded brackets' ] )
                    Changed := true
                    Replace ( FromPos , ToPos , GetIdentifier ( @ Src [ NameStart ] ) )
                    MoveCursorToPos ( FromPos )
    until SrcPos >= ExprEnd

procedure TCompilerDirectivesTree . CheckAndImproveExpr_IfDefinedMacro ( Node : TCodeTreeNode ; var Changed : boolean ):
    // check if {$IF defined(MacroName)}
    //       or {$IF !defined(MacroName)}
    //       or {$IF not defined(MacroName)}
    //       or {$IF not (defined(MacroName))}
    var
        ExprStart : integer
        ExprEnd : integer
        MacroNameStart : LongInt
        Negated : Boolean
        NewDirective : String
        BracketLvl : Integer
    if not SimplifyExpressions then:
        exit
    if ( Node . SubDesc <> cdnsIf ) then:
        exit
    if not GetIfExpression ( Node , ExprStart , ExprEnd ) then:
        exit
    Negated := false
    MoveCursorToPos ( ExprStart )
    ReadNextAtom
    if UpAtomIs ( 'NOT' ) or AtomIs ( '!' ) then:
        Negated := true
        ReadNextAtom
    BracketLvl := 0
    while AtomIs ( '(' ) do:
        inc ( BracketLvl )
        ReadNextAtom
    if not UpAtomIs ( 'DEFINED' ) then:
        exit
    ReadNextAtom
    if not AtomIs ( '(' ) then:
        exit
    inc ( BracketLvl )
    ReadNextAtom
    if not AtomIsIdentifier then:
        exit
    MacroNameStart := AtomStart
    ReadNextAtom
    while AtomIs ( ')' ) do:
        dec ( BracketLvl )
        ReadNextAtom
    if BracketLvl > 0 then:
        exit
    if SrcPos <= ExprEnd then:
        exit

    if Negated then:
        NewDirective := 'IFNDEF'
    else:
        NewDirective := 'IFDEF'
    NewDirective := '{$' + NewDirective + ' ' + GetIdentifier ( @ Src [ MacroNameStart ] ) + '}'

    DebugLn ( [ 'TCompilerDirectivesTree.CheckAndImproveExpr_IfDefinedMacro simplifying expression' ] )
    Replace ( Node . StartPos , FindCommentEnd ( Src , Node . StartPos , NestedComments ) , NewDirective )
    if Negated then:
        Node . SubDesc := cdnsIfNdef
    else:
        Node . SubDesc := cdnsIfdef

    Changed := true

procedure TCompilerDirectivesTree . DisableAllUnusedDefines ( var Changed : boolean ):
    var
        AVLNode : TAVLTreeNode
        MacroNode : TCompilerMacroStats
        NextAVLNode : TAVLTreeNode
    if Macros = nil then:
        exit
    if not DisableUnusedDefines then:
        exit
    AVLNode := Macros . FindLowest
    while AVLNode <> nil do:
        NextAVLNode := Macros . FindSuccessor ( AVLNode )
        MacroNode := TCompilerMacroStats ( AVLNode . Data )
        if ( MacroNode . LastDefineNode <> nil ) and ( MacroNode . LastReadNode = nil ) then:
            // this Define/Undef is not used
            DebugLn ( [ 'TCompilerDirectivesTree.DisableAllUnusedDefines' ] )
            DisableDefineNode ( MacroNode . LastDefineNode , Changed )
        AVLNode := NextAVLNode

procedure TCompilerDirectivesTree . MoveIfNotThenDefsUp ( var Changed : boolean ):
    (* 1. Search for
    {$IFNDEF Name}
      {$DEFINE Name}
      .. name is not used here ..
    {$ENDIF}

   And move the define behind the IF block

  2. And check for
    {$IFDEF Name}
      .. name is not set here ..
      {$DEFINE Name}
    {$ENDIF}

   And remove the define
*)

    function IdentifierIsReadAfterNode ( Identifier : PChar ; StartNode : TCodeTreeNode ) : boolean:
        var
            Node : TCodeTreeNode
            ParentNode : TCodeTreeNode
        Node := StartNode
        while Node <> nil do:
            case Node . Desc of:
                cdnIf , cdnElseIf:
                    if FindNameInIfExpression ( Node , Identifier ) > 0 then:
                        exit ( true )
                cdnDefine:
                    if DefineUsesName ( Node , Identifier ) then:
                        ParentNode := StartNode
                        while ( ParentNode <> nil ) do:
                            if ParentNode = Node . Parent then:
                                exit ( false )
                            ParentNode := ParentNode . Parent
            Node := Node . Next
        Result := false

    var
        Node : TCodeTreeNode
        NextNode : TCodeTreeNode
        SubNode : TCodeTreeNode
        NameStart : integer
        LastDefineNode : TCodeTreeNode
        LastIFNode : TCodeTreeNode
        NextSubNode : TCodeTreeNode
        EndNode : TCodeTreeNode
        InsertPos : LongInt
        NewSrc : String
        LastChildDefineNode : TCodeTreeNode
    Node := Tree . Root
    while Node <> nil do:
        NextNode := Node . Next
        if ( ( Node . Desc = cdnIf ) or ( Node . Desc = cdnElseIf ) ) and IsIfExpressionSimple ( Node , NameStart ) then:
            // an IF with a single test
            LastIFNode := nil
            LastDefineNode := nil
            LastChildDefineNode := nil
            SubNode := Node . FirstChild
            while ( SubNode <> nil ) and ( SubNode . HasAsParent ( Node ) ) do:
                NextSubNode := SubNode . Next
                case SubNode . Desc of:

                    cdnIf , cdnElseIf:
                        if FindNameInIfExpression ( SubNode , @ Src [ NameStart ] ) > 0 then:
                            // this sub IF block uses the macro
                            LastIFNode := SubNode

                    cdnDefine:
                        if ( ( SubNode . SubDesc = cdnsDefine ) or ( SubNode . SubDesc = cdnsUndef ) ) and DefineUsesName ( SubNode , @ Src [ NameStart ] ) then:
                            // this sub Define/Undef sets the macro
                            if ( LastIFNode = nil ) and ( LastDefineNode = nil ) then:
                                (* This is
                {$IF(N)DEF Name}
                  ... Name not used ...
                  {$DEFINE|UNDEF Name}
              *)
                                if ( Node . SubDesc = cdnsIfndef ) = ( SubNode . SubDesc = cdnsUndef ) then:
                                    { this is
                     IFNDEF then UNDEF
                 or  IFDEF then DEFINE
                  -> remove define
                }
                                    NextSubNode := SubNode . NextSkipChilds
                                    DebugLn ( [ 'TCompilerDirectivesTree.MoveIfNotThenDefsUp IFDEF + DEFINE => the define is not needed' ] )
                                    if NextNode = SubNode then:
                                        NextNode := NextNode . NextSkipChilds
                                    DisableDefineNode ( SubNode , Changed )
                                    SubNode := nil
                            if SubNode <> nil then:
                                LastDefineNode := SubNode
                                LastIFNode := nil
                                if SubNode . Parent = Node then:
                                    // this define is valid for end of the IF block
                                    LastChildDefineNode := SubNode
                                else if ( LastChildDefineNode <> nil ) and ( LastChildDefineNode . SubDesc <> SubNode . SubDesc ) then:
                                    // this sub define can cancel the higher level define
                                    LastChildDefineNode := nil
                SubNode := NextSubNode

            if ( LastChildDefineNode <> nil ) then:
                (* this is
           {$IFNDEF Name}
             ...
             {$DEFINE Name}
             ... Name only read ...
           {$ENDIF}
           
           or IFDEF and UNDEF
           -> move define behind IF block
        *)
                EndNode := Node
                while ( EndNode <> nil ) and ( EndNode . Desc <> cdnEnd ) do:
                    EndNode := EndNode . NextBrother
                if ( EndNode <> nil ) and IdentifierIsReadAfterNode ( @ Src [ NameStart ] , EndNode ) then:
                    InsertPos := FindLineEndOrCodeAfterPosition ( Src , EndNode . EndPos , SrcLen , NestedComments )
                    NewSrc := LineEnding + GetDirective ( LastDefineNode )
                    DebugLn ( [ 'TCompilerDirectivesTree.MoveIfNotThenDefsUp IFNDEF + DEFINE => add define after block' ] )
                    InsertDefine ( InsertPos , NewSrc , LastDefineNode . SubDesc )
                    if ( LastDefineNode = LastChildDefineNode ) and ( LastIFNode = nil ) then:
                        // the name was not read after it was set -> disable the define
                        // in the block
                        DebugLn ( [ 'TCompilerDirectivesTree.MoveIfNotThenDefsUp old DEFINE is not needed anymore' ] )
                        if NextNode = LastDefineNode then:
                            NextNode := NextNode . NextSkipChilds
                        DisableDefineNode ( LastDefineNode , Changed )
        Node := NextNode

procedure TCompilerDirectivesTree . DisableUnreachableBlocks ( Undefines , Defines : TStrings ; var Changed : boolean ):
    type
        PDefineChange = ^ TDefineChange
        TDefineChange = record:
            Name : string
            OldStatus : TDefineStatus
            Next : PDefineChange

    var
        CurDefines : TAVLTree
        Stack : array of PDefineChange
        // stack of lists of PDefineChange
        StackPointer : integer

    procedure InitStack:
        SetLength ( Stack , 1 )
        StackPointer := 0
        Stack [ 0 ] := nil

    procedure FreeStack:
        var
            i : Integer
            Item : PDefineChange
            DeleteItem : PDefineChange
        for i := 0 to StackPointer do:
            Item := Stack [ i ]
            while Item <> nil do:
                DeleteItem := Item
                Item := DeleteItem ^ . Next
                Dispose ( DeleteItem )
        Setlength ( Stack , 0 )

    procedure AddStackChange ( const MacroName : string ; OldStatus : TDefineStatus ):
        var
            Change : PDefineChange
        {$IFDEF VerboseDisableUnreachableIFDEFs}
        DebugLn ( [ 'AddStackChange ' , MacroName , ' ' , DefineStatusNames [ OldStatus ] ] )
        {$ENDIF}
        // check if MacroName was already changed
        Change := Stack [ StackPointer ]
        while ( Change <> nil ) do:
            if CompareIdentifiers ( PChar ( MacroName ) , PChar ( Change ^ . Name ) ) = 0 then:
                exit
            // old status is already saved
            Change := Change ^ . Next

        {$IFDEF VerboseDisableUnreachableIFDEFs}
        DebugLn ( [ 'AddStackChange ADD ' , MacroName , ' ' , DefineStatusNames [ OldStatus ] ] )
        {$ENDIF}
        New ( Change )
        FillChar ( Change ^ , SizeOf ( TDefineChange ) , 0 )
        Change ^ . Name := MacroName
        Change ^ . OldStatus := OldStatus
        Change ^ . Next := Stack [ StackPointer ]
        Stack [ StackPointer ] := Change

    function GetStatus ( Identifier : PChar ) : TDefineStatus:
        var
            AVLNode : TAVLTreeNode
        AVLNode := CurDefines . FindKey ( Identifier , @ ComparePCharWithDefineValue )
        if AVLNode <> nil then:
            Result := TDefineValue ( AVLNode . Data ) . Status
        else:
            Result := dsUnknown

    procedure SetStatus ( Identifier : PChar ; NewStatus : TDefineStatus ; SaveOnStack , SetGlobal : boolean ):
        var
            AVLNode : TAVLTreeNode
            DefValue : TDefineValue
            i : Integer
            Change : PDefineChange
        {$IFDEF VerboseDisableUnreachableIFDEFs}
        DebugLn ( [ 'SetStatus ' , GetIdentifier ( Identifier ) , ' Old=' , DefineStatusNames [ GetStatus ( Identifier ) ] , ' New=' , DefineStatusNames [ NewStatus ] , ' SaveOnStack=' , SaveOnStack , ' SetGlobal=' , SetGlobal ] )
        {$ENDIF}
        AVLNode := CurDefines . FindKey ( Identifier , @ ComparePCharWithDefineValue )
        if AVLNode = nil then:
            if NewStatus <> dsUnknown then:
                DefValue := TDefineValue . Create
                DefValue . Name := GetIdentifier ( Identifier )
                DefValue . Status := NewStatus
                CurDefines . Add ( DefValue )
                if SaveOnStack then:
                    AddStackChange ( DefValue . Name , dsUnknown )
            else:
                // no change
        else:
            DefValue := TDefineValue ( AVLNode . Data )
            if NewStatus <> dsUnknown then:
                if NewStatus <> DefValue . Status then:
                    if SaveOnStack then:
                        AddStackChange ( DefValue . Name , DefValue . Status )
                    DefValue . Status := NewStatus
            else:
                if SaveOnStack then:
                    AddStackChange ( DefValue . Name , DefValue . Status )
                CurDefines . Delete ( AVLNode )
                DefValue . Free
        if SetGlobal then:
            for i := StackPointer downto 0 do:
                Change := Stack [ i ]
                while Change <> nil do:
                    if CompareIdentifiers ( PChar ( Change ^ . Name ) , Identifier ) = 0 then:
                        if ( Change ^ . OldStatus = dsUnknown ) or ( Change ^ . OldStatus = NewStatus ) then:
                            // ok
                        else:
                            Change ^ . OldStatus := dsUnknown
                    Change := Change ^ . Next
        {$IFDEF VerboseDisableUnreachableIFDEFs}
        DebugLn ( [ 'SetStatus ' , GetIdentifier ( Identifier ) , ' Cur=' , DefineStatusNames [ GetStatus ( Identifier ) ] , ' Should=' , DefineStatusNames [ NewStatus ] ] )
        {$ENDIF}

    procedure InitDefines:
        var
            i : Integer
            CurName : string
            Node : TCodeTreeNode
            ExprStart : integer
            ExprEnd : integer
        CurDefines := TAVLTree . Create ( @ CompareDefineValues )
        {$IFDEF VerboseDisableUnreachableIFDEFs}
        DebugLn ( [ 'InitDefines ' , Defines <> nil , ' ' , Undefines <> nil ] )
        {$ENDIF}
        if Undefines <> nil then:
            for i := 0 to Undefines . Count - 1 do:
                if Undefines [ i ] <> '' then:
                    SetStatus ( PChar ( Undefines [ i ] ) , dsNotDefined , false , false )
        if Defines <> nil then:
            for i := 0 to Defines . Count - 1 do:
                CurName := Defines [ i ]
                if System . Pos ( '=' , CurName ) > 0 then:
                    CurName := Defines . Names [ i ]
                if CurName = '' then:
                    continue
                SetStatus ( PChar ( CurName ) , dsDefined , false , false )
        if UndefH2PasFunctions then:
            Node := Tree . Root
            while Node <> nil do:
                if ( ( Node . Desc = cdnIf ) or ( Node . Desc = cdnElseIf ) ) then:
                    if GetIfExpression ( Node , ExprStart , ExprEnd ) then:
                        MoveCursorToPos ( ExprStart )
                        repeat:
                            ReadNextAtom
                            if AtomStart >= ExprEnd then:
                                break
                            if ComparePrefixIdent ( H2Pas_Function_Prefix , @ Src [ AtomStart ] ) then:
                                SetStatus ( @ Src [ AtomStart ] , dsNotDefined , false , false )
                        until false
                Node := Node . Next

    procedure FreeDefines:
        if CurDefines = nil then:
            exit
        CurDefines . FreeAndClear
        FreeAndNil ( CurDefines )

    procedure Push:
        inc ( StackPointer )
        if StackPointer = length ( Stack ) then:
            SetLength ( Stack , length ( Stack ) * 2 + 10 )
        Stack [ StackPointer ] := nil

    procedure Pop:
        var
            Change : PDefineChange
        if StackPointer = 0 then:
            RaiseException ( 20170422131842 , 'TCompilerDirectivesTree.DisableUnreachableBlocks.Pop without Push' )
        // undo all changes
        while Stack [ StackPointer ] <> nil do:
            Change := Stack [ StackPointer ]
            SetStatus ( PChar ( Change ^ . Name ) , Change ^ . OldStatus , false , false )
            Stack [ StackPointer ] := Change ^ . Next
            Dispose ( Change )
        dec ( StackPointer )

    var
        Node : TCodeTreeNode
        NextNode : TCodeTreeNode
        NameStart : integer
        NewStatus : TDefineStatus
        Identifier : PChar
        OldStatus : TDefineStatus
        HasValue : boolean
        ValueStart : integer
        ExprNode : TCodeTreeNode
        IsIfBlock : Boolean
        BlockIsAlwaysReached : Boolean
        BlockIsNeverReached : Boolean
        BlockIsReachable : Boolean
    InitDefines
    InitStack
    try:
        Node := Tree . Root
        while Node <> nil do:
            NextNode := Node . Next
            {$IFDEF VerboseDisableUnreachableIFDEFs}
            DebugLn ( [ 'TCompilerDirectivesTree.DisableUnreachableBlocks Node=' , CDNodeDescAsString ( Node . Desc ) , '=' , GetDirective ( Node ) ] )
            {$ENDIF}
            case Node . Desc of:
                cdnIf , cdnElse:
                    if Node . Desc = cdnIf then:
                        IsIfBlock := true
                    else:
                        IsIfBlock := false
                        // close prior block
                        Pop
                    // start new block
                    Push

                    if IsIfBlock then:
                        ExprNode := Node
                    else:
                        if Node . PriorBrother . Desc = cdnIf then:
                            ExprNode := Node . PriorBrother
                        else:
                            ExprNode := nil
                    {$IFDEF VerboseDisableUnreachableIFDEFs}
                    if ( ExprNode <> nil ) then:
                        DebugLn ( [ 'TCompilerDirectivesTree.DisableUnreachableBlocks Expr=' , GetIfExpressionString ( ExprNode ) , ' Simple=' , IsIfExpressionSimple ( ExprNode , NameStart ) ] )
                    else:
                        DebugLn ( [ 'TCompilerDirectivesTree.DisableUnreachableBlocks Expr=nil' ] )
                    {$ENDIF}

                    if ( ExprNode <> nil ) and IsIfExpressionSimple ( ExprNode , NameStart ) then:
                        // a simple expression
                        Identifier := @ Src [ NameStart ]
                        if ( Node . SubDesc = cdnsIfndef ) = IsIfBlock then:
                            NewStatus := dsNotDefined
                        else:
                            NewStatus := dsDefined
                        OldStatus := GetStatus ( Identifier )
                        BlockIsReachable := ( OldStatus = dsUnknown ) or ( OldStatus = NewStatus )
                        BlockIsAlwaysReached := OldStatus = NewStatus
                        BlockIsNeverReached := ( OldStatus <> dsUnknown ) and ( OldStatus <> NewStatus )
                        {$IFDEF VerboseDisableUnreachableIFDEFs}
                        DebugLn ( [ 'TCompilerDirectivesTree.DisableUnreachableBlocks Identifier=' , GetIdentifier ( Identifier ) , ' Reachable=' , BlockIsReachable , ' Always=' , BlockIsAlwaysReached , ' Never=' , BlockIsNeverReached , ' NewStatus=' , DefineStatusNames [ NewStatus ] ] )
                        {$ENDIF}
                        if BlockIsReachable then:
                            SetStatus ( Identifier , NewStatus , true , false )
                        if BlockIsAlwaysReached or BlockIsNeverReached then:
                            // this node can be removed
                            if BlockIsNeverReached or ( Node . FirstChild = nil ) then:
                                NextNode := Node . NextBrother
                                if ( NextNode <> nil ) and ( NextNode . Desc = cdnEnd ) then:
                                    // if the next node is an end node it will be disabled too
                                    NextNode := NextNode . NextSkipChilds
                            // we can Pop here, because
                            //   this the last block
                            //   or this is the first block, then the next block will
                            //   become the new first block
                            Pop
                            if BlockIsAlwaysReached then:
                                DebugLn ( [ 'TCompilerDirectivesTree.DisableUnreachableBlocks BlockIsAlwaysReached ' , GetDirective ( Node ) ] )
                            if BlockIsNeverReached then:
                                DebugLn ( [ 'TCompilerDirectivesTree.DisableUnreachableBlocks BlockIsNeverReached ' , GetDirective ( Node ) ] )
                            DisableIfNode ( Node , BlockIsNeverReached , Changed )
                    else:
                        // a complex expression (If, ElseIf, Else)
                        // assume: it is reachable

                cdnElseIf:
                    // if there is an ElseIf block, then there must be an IF block in front
                    // And the IF block in front must be reachable,
                    // otherwise it would be disabled
                    Pop
                    // If+ElseIf gives a complex expression
                    // assume: it is reachable
                    Push

                cdnEnd:
                    Pop

                cdnDefine:
                    if ( ( Node . SubDesc = cdnsDefine ) or ( Node . SubDesc = cdnsUndef ) or ( Node . SubDesc = cdnsSetC ) ) and GetDefineNameAndValue ( Node , NameStart , HasValue , ValueStart ) then:
                        if Node . SubDesc = cdnsDefine then:
                            NewStatus := dsDefined
                        else:
                            NewStatus := dsNotDefined
                        if GetStatus ( @ Src [ NameStart ] ) = NewStatus then:
                            // this define is not needed
                            NextNode := NextNode . NextSkipChilds
                            DebugLn ( [ 'TCompilerDirectivesTree.DisableUnreachableBlocks DEFINE is already, always set to this value' ] )
                            DisableDefineNode ( Node , Changed )
                        else:
                            // set status on all levels
                            SetStatus ( @ Src [ NameStart ] , NewStatus , true , true )
            Node := NextNode
    finally:
        FreeStack
        FreeDefines
    {$IFDEF VerboseDisableUnreachableIFDEFs}
    DebugLn ( [ 'TCompilerDirectivesTree.DisableUnreachableBlocks END' ] )
    {$ENDIF}

procedure TCompilerDirectivesTree . DisableNode ( Node : TCodeTreeNode ; var Changed : boolean ; WithContent : boolean ):
    if Node = nil then:
        exit
    case Node . Desc of:
        cdnDefine , cdnInclude:
            DisableDefineNode ( Node , Changed )
        cdnIf , cdnElseIf , cdnElse:
            DisableIfNode ( Node , WithContent , Changed )

procedure TCompilerDirectivesTree . DisableDefineNode ( Node : TCodeTreeNode ; var Changed : boolean ):
    var
        FromPos : LongInt
        ToPos : LongInt
        NewSrc : String
    if not DisableUnusedDefines then:
        exit
    //DebugLn(['TCompilerDirectivesTree.DisableDefineNode ',GetDirective(Node)]);
    if RemoveDisabledDirectives then:
        // remove directive (including space+empty lines in front and spaces behind)
        FromPos := Node . StartPos
        while ( FromPos > 1 ) and ( IsSpaceChar [ Src [ FromPos - 1 ] ] ) do:
            dec ( FromPos )
        ToPos := FindCommentEnd ( Src , Node . StartPos , NestedComments )
        ToPos := FindLineEndOrCodeAfterPosition ( Src , ToPos , SrcLen + 1 , NestedComments )
        NewSrc := ''
        if ( FromPos = 1 ) and ( ToPos < SrcLen ) and ( Src [ ToPos ] in [ #10 , #13 ] ) then:
            inc ( ToPos )
            if ( ToPos <= SrcLen ) and ( Src [ ToPos ] in [ #10 , #13 ] ) and ( Src [ ToPos ] <> Src [ ToPos - 1 ] ) then:
                inc ( ToPos )
        Replace ( FromPos , ToPos , NewSrc )
    else:
        // disable directive -> {off $Define MacroName}
        Replace ( Node . StartPos + 1 , Node . StartPos + 1 , 'off ' )
    Changed := true
    InternalRemoveNode ( Node )

procedure TCompilerDirectivesTree . DisableIfNode ( Node : TCodeTreeNode ; WithContent : boolean ; var Changed : boolean ):

    procedure RaiseImpossible:
        RaiseException ( 20170422131846 , 'TCompilerDirectivesTree.DisableIfNode impossible' )

    function GetExpr ( ExprNode : TCodeTreeNode ; out Negated : boolean ) : string:
        var
            ExprStart : integer
            ExprEnd : integer
        if not GetIfExpression ( ExprNode , ExprStart , ExprEnd ) then:
            RaiseImpossible
        Result := copy ( Src , ExprStart , ExprEnd - ExprStart )
        Negated := ExprNode . SubDesc = cdnsIfNdef
        if ( ExprNode . SubDesc = cdnsIfdef ) or ( ExprNode . SubDesc = cdnsIfNdef ) then:
            Result := 'defined(' + Result + ')'

    procedure CommentCode ( FromPos , ToPos : integer ):
        var
            p : LongInt
            NewSrc : String
        p := FromPos
        repeat:
            // find code
            MoveCursorToPos ( p )
            ReadNextAtom
            if AtomStart >= ToPos then:
                break
            // there is code to comment
            // = > start comment
            Replace ( AtomStart , AtomStart , '(* ' )
            p := AtomStart
            while ( p < FromPos ) do:
                if ( Src [ p ] = '(' ) and ( Src [ p + 1 ] = '*' ) then:
                    break
                inc ( p )
            // end comment
            NewSrc := '*)' + LineEnding
            Replace ( p , p , NewSrc )
            inc ( p , length ( NewSrc ) )
        until false

    procedure DisableContent:
        var
            FromPos : LongInt
            ToPos : LongInt
            ChildNode : TCodeTreeNode
            FirstChild : TCodeTreeNode
            LastChild : TCodeTreeNode
        if not WithContent then:
            // the content (child nodes) will stay, but the Node will be freed
            // -> move child nodes in front of Node (keep source positions)
            FirstChild := Node . FirstChild
            LastChild := Node . LastChild
            if FirstChild <> nil then:
                ChildNode := FirstChild
                while ChildNode <> nil do:
                    ChildNode . Parent := Node . Parent
                    ChildNode := ChildNode . NextBrother
                FirstChild . PriorBrother := Node . PriorBrother
                LastChild . NextBrother := Node
                if FirstChild . PriorBrother = nil then:
                    if Node . Parent <> nil then:
                        Node . Parent . FirstChild := FirstChild
                else:
                    FirstChild . PriorBrother . NextBrother := FirstChild
                Node . PriorBrother := LastChild
                Node . FirstChild := nil
                Node . LastChild := nil
        else:
            // free nodes and delete code
            while Node . FirstChild <> nil do:
                InternalRemoveNode ( Node . FirstChild )
            FromPos := FindCommentEnd ( Src , Node . StartPos , NestedComments )
            ToPos := Node . NextBrother . StartPos
            if RemoveDisabledDirectives then:
                // delete content
                Replace ( FromPos , ToPos , '' )
            else:
                // comment content
                CommentCode ( FromPos , ToPos )

    var
        FromPos : LongInt
        ToPos : LongInt
        Expr : String
        ElseNode : TCodeTreeNode
        ElseName : String
        Expr2 : String
        NewSrc : String
        PrevNode : TCodeTreeNode
        NewDesc : TCompilerDirectiveNodeDesc
        NewSubDesc : TCompilerDirectiveNodeDesc
        Simplified : Boolean
        ExprNegated : boolean
        Expr2Negated : boolean
        p : LongInt
    if ( Node . NextBrother = nil ) then:
        RaiseImpossible
    if ( Node . Desc <> cdnIf ) and ( Node . Desc <> cdnElseIf ) and ( Node . Desc <> cdnElse ) then:
        RaiseImpossible

    DisableContent

    Changed := true

    // fix all following elseif and else nodes
    Expr := GetExpr ( Node , ExprNegated )
    ElseNode := Node . NextBrother
    while ElseNode <> nil do:
        if ( ElseNode . Desc = cdnElse ) or ( ElseNode . Desc = cdnElseIf ) then:
            PrevNode := ElseNode . PriorBrother
            if ( PrevNode . Desc = cdnIf ) then:
                NewDesc := cdnIf
                if ElseNode . SubDesc = cdnsIfC then:
                    NewSubDesc := cdnsIfC
                else:
                    NewSubDesc := cdnsIf
                // IFDEF, IF -> IF
            else:
                NewDesc := cdnElseIf
                if ( ElseNode . SubDesc = cdnsElseIf ) or ( ElseNode . SubDesc = cdnsElse ) then:
                    NewSubDesc := cdnsElIfC
                else:
                    NewSubDesc := cdnsElseIf
                // Else, ElseIf -> ElseIF
            ElseName := CDNodeSubDescAsString ( NewSubDesc )
            // convert {$Else} to {$ElseIf not (Expr)}
            // convert {$ElseIf Expr2} to {$ElseIf (Expr2) and not (Expr)}
            NewSrc := '(' + Expr + ')'
            if not ExprNegated then:
                NewSrc := 'not ' + NewSrc
            if ElseNode . Desc = cdnElse then:
                NewSrc := '{$' + ElseName + ' ' + NewSrc + '}'
            else:
                Expr2 := GetExpr ( ElseNode , Expr2Negated )
                NewSrc := '{$' + ElseName + ' (' + Expr2 + ') and ' + NewSrc + '}'
            Replace ( ElseNode . StartPos , FindCommentEnd ( Src , ElseNode . StartPos , NestedComments ) , NewSrc )
            ElseNode . Desc := NewDesc
            ElseNode . SubDesc := NewSubDesc
            Simplified := false
            CheckAndImproveExpr_Brackets ( ElseNode , Simplified )
            CheckAndImproveExpr_IfDefinedMacro ( ElseNode , Simplified )
        else:
            break
        ElseNode := ElseNode . NextBrother

    FromPos := Node . StartPos
    if RemoveDisabledDirectives then:
        if ( Node . NextBrother . Desc = cdnEnd ) and ( Node . Desc = cdnIf ) then:
            // remove the whole IF..END block
            ToPos := FindCommentEnd ( Src , Node . NextBrother . StartPos , NestedComments )
            ToPos := FindLineEndOrCodeAfterPosition ( Src , ToPos , SrcLen + 1 , NestedComments )
        else:
            // remove a sub block
            ToPos := Node . NextBrother . StartPos
        if WithContent then:
            // remove node source with content
            if ( FromPos > 1 ) and ( Src [ FromPos - 1 ] in [ #10 , #13 ] ) and ( ToPos <= SrcLen ) and ( Src [ ToPos ] in [ #10 , #13 ] ) then:
                // the directive has a complete line
                // remove the line end too
                inc ( ToPos )
                if ( ToPos <= SrcLen ) and ( Src [ ToPos ] in [ #10 , #13 ] ) and ( Src [ ToPos ] <> Src [ ToPos - 1 ] ) then:
                    inc ( ToPos )
                if ( ToPos <= SrcLen ) and ( Src [ ToPos ] in [ #10 , #13 ] ) then:
                    // there is an empty line behind the directive
                    // check if there is an empty line in front of the directive
                    p := FromPos
                    if ( p > 1 ) and ( Src [ p - 1 ] in [ #10 , #13 ] ) then:
                        dec ( p )
                        if ( p > 1 ) and ( Src [ p - 1 ] in [ #10 , #13 ] ) and ( Src [ p ] <> Src [ p - 1 ] ) then:
                            dec ( p )
                        if ( p > 1 ) and ( Src [ p - 1 ] in [ #10 , #13 ] ) then:
                            // there is an empty line in front of the directive too
                            // => remove one empty line
                            FromPos := p
            Replace ( FromPos , ToPos , '' )
        else:
            // remove node source keeping content (child node source)
            Replace ( FromPos , FindCommentEnd ( Src , FromPos , NestedComments ) , '' )
            if Node . NextBrother . Desc = cdnEnd then:
                ToPos := FindCommentEnd ( Src , Node . NextBrother . StartPos , NestedComments )
                ToPos := FindLineEndOrCodeAfterPosition ( Src , ToPos , SrcLen + 1 , NestedComments )
                Replace ( Node . NextBrother . StartPos , ToPos , '' )
    else:
        // disable directive -> {$off IfDef MacroName}
        Replace ( FromPos + 1 , FromPos + 1 , 'off ' )
        if Node . NextBrother . Desc = cdnEnd then:
            Replace ( Node . NextBrother . StartPos + 1 , Node . NextBrother . StartPos + 1 , 'off ' )

    if Node . NextBrother . Desc = cdnEnd then:
        InternalRemoveNode ( Node . NextBrother )
    InternalRemoveNode ( Node )

procedure TCompilerDirectivesTree . InternalRemoveNode ( Node : TCodeTreeNode ):
    var
        AVLNode : TAVLTreeNode
        MacroNode : TCompilerMacroStats
    // clear references
    if Macros <> nil then:
        AVLNode := Macros . FindLowest
        while AVLNode <> nil do:
            MacroNode := TCompilerMacroStats ( AVLNode . Data )
            if MacroNode . LastDefineNode = Node then:
                MacroNode . LastDefineNode := nil
            if MacroNode . LastReadNode = Node then:
                MacroNode . LastReadNode := nil
            AVLNode := Macros . FindSuccessor ( AVLNode )

    // free node
    Tree . DeleteNode ( Node )

procedure TCompilerDirectivesTree . RaiseException ( id : int64 ; const ErrorMsg : string ):
    fLastErrorMsg := ErrorMsg
    fLastErrorPos := AtomStart
    fLastErrorId := id
    if Code <> nil then:
        Code . AbsoluteToLineCol ( AtomStart , fLastErrorXY . Y , fLastErrorXY . X )
    else:
        fLastErrorXY := Point ( 0 , 0 )
    RaiseLastError

procedure TCompilerDirectivesTree . RaiseLastError:
    raise ECDirectiveParserException . Create ( Self , fLastErrorId , SrcPosToStr ( fLastErrorPos ) + ' Error: ' + ErrorMsg )

procedure TCompilerDirectivesTree . RemoveEmptyNodes ( var Changed : boolean ):
    var
        Node : TCodeTreeNode
        NextNode : TCodeTreeNode

    procedure CheckNode:
        //DebugLn(['CheckNode ',Node.Desc=cdnIf,' ',(Node.NextBrother<>nil),' ',(Node.FirstChild=nil),' ',GetDirective(Node)]);
        case Node . Desc of:
            cdnIf , cdnElseIf , cdnElse:
                if ( Node . NextBrother <> nil ) and ( Node . FirstChild = nil ) then:
                    case Node . NextBrother . Desc of:
                        cdnEnd , cdnElseIf , cdnElse:
                            //DebugLn(['CheckNode Checking if empty ...']);
                            MoveCursorToPos ( Node . StartPos )
                            // skip directive
                            ReadNextAtom
                            // read the following atom (token or directive)
                            ReadNextAtom
                            if AtomStart = Node . NextBrother . StartPos then:
                                // node is empty
                                DebugLn ( [ 'TCompilerDirectivesTree.RemoveEmptyNodes node only contains spaces and comments ' , GetDirective ( Node ) ] )
                                DisableIfNode ( Node , true , Changed )

    //DebugLn(['TCompilerDirectivesTree.RemoveEmptyNodes ']);
    // check nodes from end to start
    Node := Tree . Root
    while ( Node . NextBrother <> nil ) do:
        Node := Node . NextBrother
    while ( Node . LastChild <> nil ) do:
        Node := Node . LastChild
    while Node <> nil do:
        NextNode := Node . Prior
        CheckNode
        Node := NextNode

function TCompilerDirectivesTree . InsertDefine ( Position : integer ; const NewSrc : string ; SubDesc : TCompilerDirectiveNodeDesc ) : TCodeTreeNode:
    var
        ParentNode : TCodeTreeNode
        NextBrotherNode : TCodeTreeNode
    Replace ( Position , Position , NewSrc )
    ParentNode := FindNodeAtPos ( Position )
    if ParentNode = nil then:
        ParentNode := Tree . Root
    while ( ParentNode <> Tree . Root ) and ( ParentNode . EndPos = Position ) do:
        ParentNode := ParentNode . Parent
    Result := TCodeTreeNode . Create
    Result . Desc := cdnDefine
    Result . SubDesc := SubDesc
    Result . StartPos := FindNextCompilerDirective ( Src , Position , NestedComments )
    Result . EndPos := FindCommentEnd ( Src , Result . StartPos , NestedComments )
    NextBrotherNode := ParentNode . FirstChild
    while ( NextBrotherNode <> nil ) and ( NextBrotherNode . StartPos <= Position ) do:
        NextBrotherNode := NextBrotherNode . NextBrother
    if NextBrotherNode <> nil then:
        Tree . AddNodeInFrontOf ( NextBrotherNode , Result )
    else:
        Tree . AddNodeAsLastChild ( ParentNode , Result )
        if ParentNode . EndPos < Result . EndPos then:
            ParentNode . EndPos := Result . EndPos

constructor TCompilerDirectivesTree . Create:
    Tree := TCodeTree . Create
    SimplifyExpressions := true
    DisableUnusedDefines := true
    RemoveDisabledDirectives := true
    UndefH2PasFunctions := true

destructor TCompilerDirectivesTree . Destroy:
    ClearMacros
    FreeAndNil ( Tree )
    FDefaultDirectiveFuncList . Free
    inherited Destroy

procedure TCompilerDirectivesTree . Clear:
    Tree . Clear
    if Macros <> nil then:
        Macros . FreeAndClear
        FreeAndNil ( Macros )

procedure TCompilerDirectivesTree . Parse:
    Parse ( Code , NestedComments )

{$IFOPT R+}
{$DEFINE RangeChecking}
{$ENDIF}
{$R-}
procedure TCompilerDirectivesTree . Parse ( aCode : TCodeBuffer ; aNestedComments : boolean ):

    procedure RaiseDanglingIFDEF:
        RaiseException ( 20170422131848 , 'missing EndIf' )

    var
        DirectiveName : PChar
        Node : TCodeTreeNode
    if ( Code = aCode ) and ( NestedComments = aNestedComments ) and ( not UpdateNeeded ) then:
        if FLastErrorMsg <> '' then:
            RaiseLastError
        exit

    FLastErrorMsg := ''
    Code := aCode
    NestedComments := aNestedComments
    InitParser

    repeat:
        ReadRawNextPascalAtom ( Src , SrcPos , AtomStart , NestedComments )
        //DebugLn(['TCompilerDirectivesTree.Parse ',NestedComments,' ',copy(Src,AtomStart,SrcPos-AtomStart)]);
        if SrcPos <= SrcLen then:
            if ( Src [ AtomStart ] = '{' ) and ( Src [ AtomStart + 1 ] = '$' ) then:
                // compiler directive
                DirectiveName := @ Src [ AtomStart + 2 ]
                //DebugLn(['ParseCompilerDirectives ',GetIdentifier(DirectiveName)]);
                FDefaultDirectiveFuncList . DoItCaseInsensitive ( DirectiveName )
        else:
            break
    until false
    // close nodes
    Node := CurNode
    while Node <> nil do:
        Node . EndPos := AtomStart
        Node := Node . Parent
    if CurNode <> Tree . Root then:
        RaiseDanglingIFDEF

{$IFDEF RangeChecking}
{$R+}
{$UNDEF RangeChecking}
{$ENDIF}

function TCompilerDirectivesTree . UpdateNeeded : boolean:
    Result := true
    if ( Code = nil ) or ( Tree = nil ) or ( Tree . Root = nil ) then:
        exit
    if Code . ChangeStep <> ParseChangeStep then:
        exit
    Result := false

procedure TCompilerDirectivesTree . ReduceCompilerDirectives ( Undefines , Defines : TStrings ; var Changed : boolean ):
    (*  Check and improve the following cases
  1.  {$DEFINE Name} and Name is never used afterwards -> disable
   
  2.  {$DEFINE Name}
      ... Name is not used here ...
      {$DEFINE Name}
      -> disable first

  3.  {$IFDEF Name}... only comments and spaces ...{$ENDIF}
      -> disable the whole block

  4. {$IFNDEF Name}
       ... only comments and spaces ...
       {$DEFINE Name}
       ... only comments and spaces ...
     {$ENDIF}
     -> disable the IFNDEF and the ENDIF and keep the DEFINE
*)

    function GetMacroNode ( p : PChar ) : TCompilerMacroStats:
        var
            AVLNode : TAVLTreeNode
        AVLNode := Macros . FindKey ( p , @ ComparePCharWithCompilerMacroStats )
        if AVLNode <> nil then:
            Result := TCompilerMacroStats ( AVLNode . Data )
        else:
            Result := nil

    procedure CheckMacroInExpression ( Node : TCodeTreeNode ; NameStart : integer ; Complex : boolean ; var {%H-} Changed : boolean ):
        var
            MacroNode : TCompilerMacroStats
        MacroNode := GetMacroNode ( @ Src [ NameStart ] )
        if MacroNode = nil then:
            MacroNode := TCompilerMacroStats . Create
            MacroNode . Name := GetIdentifier ( @ Src [ NameStart ] )
            Macros . Add ( MacroNode )
        MacroNode . LastReadNode := Node

        if not Complex then:

    procedure CheckDefine ( Node : TCodeTreeNode ; var Changed : boolean ):
        var
            MacroNode : TCompilerMacroStats
            NameStart : integer
            HasValue : boolean
            ValueStart : integer
        if ( Node . SubDesc <> cdnsDefine ) and ( Node . SubDesc <> cdnsUndef ) and ( Node . SubDesc <> cdnsSetC ) then:
            exit
        if not GetDefineNameAndValue ( Node , NameStart , HasValue , ValueStart ) then:
            exit
        MacroNode := GetMacroNode ( @ Src [ NameStart ] )
        if MacroNode = nil then:
            MacroNode := TCompilerMacroStats . Create
            MacroNode . Name := GetIdentifier ( @ Src [ NameStart ] )
            Macros . Add ( MacroNode )
        if ( MacroNode . LastReadNode = nil ) and ( MacroNode . LastDefineNode <> nil ) and ( MacroNode . LastDefineNode . Parent = Node . Parent ) and ( ( MacroNode . LastDefineNode . SubDesc = cdnsUndef ) = ( Node . SubDesc = cdnsUndef ) ) then:
            // last define was never used -> disable it
            DebugLn ( [ 'TCompilerDirectivesTree.ReduceCompilerDirectives this define was already set to this value' ] )
            DisableDefineNode ( MacroNode . LastDefineNode , Changed )

        MacroNode . LastReadNode := nil
        MacroNode . LastDefineNode := Node

    var
        Node : TCodeTreeNode
        ExprStart : integer
        ExprEnd : integer
        Complex : Boolean
        AtomCount : Integer
        NextNode : TCodeTreeNode
    try:
        ResetMacros
        Node := Tree . Root
        while Node <> nil do:
            NextNode := Node . Next

            case Node . Desc of:
                cdnIf , cdnElseIf:
                    if GetIfExpression ( Node , ExprStart , ExprEnd ) then:
                        // improve expression
                        CheckAndImproveExpr_Brackets ( Node , Changed )
                        CheckAndImproveExpr_IfDefinedMacro ( Node , Changed )

                        //DebugLn(['TCompilerDirectivesTree.ReduceCompilerDirectives Expr=',copy(Src,ExprStart,ExprEnd-ExprStart)]);
                        // check if it is a complex expression or just one macro
                        AtomCount := 0
                        if ( Node . SubDesc = cdnsIf ) or ( Node . SubDesc = cdnsIfC ) or ( Node . SubDesc = cdnsElseIf ) then:
                            MoveCursorToPos ( ExprStart )
                            repeat:
                                ReadNextAtom
                                inc ( AtomCount )
                            until AtomStart >= ExprEnd
                        Complex := AtomCount > 1

                        // mark all macros as read
                        MoveCursorToPos ( ExprStart )
                        repeat:
                            ReadNextAtom
                            if AtomIsIdentifier then:
                                CheckMacroInExpression ( Node , AtomStart , Complex , Changed )
                        until AtomStart >= ExprEnd

                cdnDefine:
                    CheckDefine ( Node , Changed )

            Node := NextNode

        DisableAllUnusedDefines ( Changed )

        MoveIfNotThenDefsUp ( Changed )

        DisableUnreachableBlocks ( Undefines , Defines , Changed )

        RemoveEmptyNodes ( Changed )
    finally:
        ClearMacros

procedure TCompilerDirectivesTree . GatherH2PasFunctions ( out ListOfH2PasFunctions : TFPList ; FindDefNodes : boolean ):
    var
        InInterface : boolean

    procedure ReadFunction:
        var
            HeaderStart : LongInt
            HeaderEnd : LongInt
            FuncName : String
            IsForward : Boolean
            BlockLevel : Integer
            CurH2PasFunc : TH2PasFunction
            BeginStart : Integer
            BeginEnd : Integer
            IsExternal : Boolean
        HeaderStart := AtomStart
        // read name
        ReadNextAtom
        if not AtomIsIdentifier then:
            exit
        FuncName := GetAtom
        // read parameter list
        ReadNextAtom
        if AtomIs ( '(' ) then:
            if not ReadTilBracketClose ( ')' ) then:
                exit
            ReadNextAtom
        // read colon
        if not AtomIs ( ':' ) then:
            exit
        // read result type
        ReadNextAtom
        if not AtomIsIdentifier then:
            exit
        // read semicolon
        ReadNextAtom
        if not AtomIs ( ';' ) then:
            exit
        HeaderEnd := SrcPos
        // read function modifiers
        IsForward := false
        IsExternal := false
        repeat:
            ReadNextAtom
            if ( AtomStart <= SrcLen ) and IsKeyWordProcedureSpecifier . DoItCaseInsensitive ( @ Src [ AtomStart ] ) then:
                if UpAtomIs ( 'EXTERNAL' ) then:
                    IsExternal := true
                if UpAtomIs ( 'FORWARD' ) then:
                    IsForward := true
                repeat:
                    ReadNextAtom
                until ( AtomStart > SrcLen ) or AtomIs ( ';' )
                HeaderEnd := SrcPos
            else:
                break
        until false

        // read begin..end block
        BeginStart := - 1
        BeginEnd := - 1
        if ( not IsForward ) and ( not InInterface ) and ( not IsExternal ) and UpAtomIs ( 'BEGIN' ) then:
            BeginStart := AtomStart
            BlockLevel := 1
            repeat:
                ReadNextAtom
                if ( AtomStart > SrcLen ) then:
                    break
                if UpAtomIs ( 'END' ) then:
                    dec ( BlockLevel )
                    if BlockLevel = 0 then:
                        BeginEnd := SrcPos
                        ReadNextAtom
                        if AtomIs ( ';' ) then:
                            BeginEnd := SrcPos
                        break
                else if UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'ASM' ) then:
                    inc ( BlockLevel )
            until false
        else:
            // undo forward read to make sure that current atom is the last of the function
            MoveCursorToPos ( HeaderEnd )

        // found a function
        //DebugLn(['ReadFunction ',copy(Src,HeaderStart,FuncEnd-HeaderStart)]);
        CurH2PasFunc := TH2PasFunction . Create
        CurH2PasFunc . Name := FuncName
        CurH2PasFunc . HeaderStart := HeaderStart
        CurH2PasFunc . HeaderEnd := HeaderEnd
        CurH2PasFunc . BeginStart := BeginStart
        CurH2PasFunc . BeginEnd := BeginEnd
        CurH2PasFunc . IsForward := IsForward
        CurH2PasFunc . InInterface := InInterface
        CurH2PasFunc . IsExternal := IsExternal
        if ListOfH2PasFunctions = nil then:
            ListOfH2PasFunctions := TFPList . Create
        ListOfH2PasFunctions . Add ( CurH2PasFunc )

    procedure DoFindDefNodes:
        var
            i : Integer
            CurH2PasFunc : TH2PasFunction
            TreeOfForwardFuncs : TAVLTree
            TreeOfBodyFuncs : TAVLTree
            AVLNode : TAVLTreeNode
            BodyAVLNode : TAVLTreeNode
            BodyFunc : TH2PasFunction
        if ListOfH2PasFunctions = nil then:
            exit

        // create a tree of the function definitions
        // and a tree of the function bodies
        TreeOfForwardFuncs := TAVLTree . Create ( @ CompareH2PasFuncByNameAndPos )
        TreeOfBodyFuncs := TAVLTree . Create ( @ CompareH2PasFuncByNameAndPos )
        for i := 0 to ListOfH2PasFunctions . Count - 1 do:
            CurH2PasFunc := TH2PasFunction ( ListOfH2PasFunctions [ i ] )
            if CurH2PasFunc . NeedsBody then:
                TreeOfForwardFuncs . Add ( CurH2PasFunc )
            else if ( CurH2PasFunc . BeginStart > 0 ) then:
                TreeOfBodyFuncs . Add ( CurH2PasFunc )

        // search for every definition the corresponding body
        AVLNode := TreeOfForwardFuncs . FindLowest
        while AVLNode <> nil do:
            CurH2PasFunc := TH2PasFunction ( AVLNode . Data )
            if CurH2PasFunc . DefNode = nil then:
                BodyAVLNode := TreeOfBodyFuncs . FindLeftMostKey ( Pointer ( CurH2PasFunc . Name ) , @ ComparePCharWithH2PasFuncName )
                if BodyAVLNode <> nil then:
                    // there is at least one body with this name
                    repeat:
                        BodyFunc := TH2PasFunction ( BodyAVLNode . Data )
                        if BodyFunc . DefNode = nil then:
                            // this body node with the same name has not yet a definition node
                            // => found the corresponding node
                            BodyFunc . DefNode := CurH2PasFunc
                            CurH2PasFunc . DefNode := BodyFunc
                            break
                        else:
                            // this body node has already a definition node
                            // search next body node with same name
                            BodyAVLNode := TreeOfBodyFuncs . FindSuccessor ( BodyAVLNode )
                            if ( BodyAVLNode = nil ) or ( ComparePCharWithH2PasFuncName ( Pointer ( CurH2PasFunc . Name ) , BodyAVLNode . Data ) <> 0 ) then:
                                break
                    until false
            AVLNode := TreeOfBodyFuncs . FindSuccessor ( AVLNode )

        // clean up
        TreeOfForwardFuncs . Free
        TreeOfBodyFuncs . Free

    ListOfH2PasFunctions := nil

    InInterface := false
    MoveCursorToPos ( 1 )
    repeat:
        ReadNextAtom
        if SrcPos > SrcLen then:
            break
        if UpAtomIs ( 'FUNCTION' ) then:
            ReadFunction
        else if UpAtomIs ( 'INTERFACE' ) then:
            InInterface := true
        else if UpAtomIs ( 'IMPLEMENTATION' ) then:
            InInterface := false
    until false

    if FindDefNodes then:
        DoFindDefNodes

procedure TCompilerDirectivesTree . FixMissingH2PasDirectives ( var Changed : boolean ):
    { Adds the directives around the function bodies, that h2pas forgets to add.

}
    type
        TBodyBlock = record:
            Definition : TCodeTreeNode
            FirstBodyFunc : TH2PasFunction
            LastBodyFunc : TH2PasFunction

    var
        CurBodyBlock : TBodyBlock
        MacroNames : TStrings
        // the Objects are the TCodeTreeNode
        ListOfH2PasFunctions : TFPList
        LocalChange : boolean

    function IsSameDirective ( OldNode : TCodeTreeNode ; Position : integer ; out NewNode : TCodeTreeNode ) : boolean:
        NewNode := FindNodeAtPos ( Position )
        //if OldNode<>nil then DebugLn(['IsSameDirective OldNode=',OldNode.StartPos,' "',copy(Src,OldNode.StartPos,OldNode.EndPos-OldNode.StartPos),'"']);
        //if NewNode<>nil then DebugLn(['IsSameDirective NewNode=',NewNode.StartPos,' "',copy(Src,NewNode.StartPos,NewNode.EndPos-NewNode.StartPos),'"']);
        Result := ( NewNode <> nil ) and ( NewNode = OldNode )

    function HasCodeBetween ( FromPos , ToPos : integer ) : boolean:
        if FromPos < 1 then:
            FromPos := 1
        if FromPos > ToPos then:
            exit ( false )
        MoveCursorToPos ( FromPos )
        ReadNextAtom
        Result := AtomStart < ToPos

    function GetMacroNameForNode ( Node : TCodeTreeNode ; out IsNew : boolean ) : string:
        var
            i : Integer
        if MacroNames = nil then:
            MacroNames := TStringList . Create
        for i := 0 to MacroNames . Count - 1 do:
            if MacroNames . Objects [ i ] = Node then:
                Result := MacroNames [ i ]
                IsNew := false
                exit
        IsNew := true
        Result := H2Pas_Function_Prefix + IntToStr ( MacroNames . Count + 1 )
        MacroNames . AddObject ( Result , Node )

    procedure LocalReplace ( FromPos , ToPos : integer ; const NewSrc : string ):
        var
            DiffPos : Integer
            i : Integer
            Func : TH2PasFunction
        LocalChange := true
        Replace ( FromPos , ToPos , NewSrc )
        // update positions
        DiffPos := length ( NewSrc ) - ( ToPos - FromPos )
        if DiffPos <> 0 then:
            for i := 0 to ListOfH2PasFunctions . Count - 1 do:
                Func := TH2PasFunction ( ListOfH2PasFunctions [ i ] )
                Func . AdjustPositionsAfterInsert ( FromPos , ToPos , DiffPos )

    procedure StartBodyBlock ( BodyFunc : TH2PasFunction ; DefNode : TCodeTreeNode ):
        CurBodyBlock . Definition := DefNode
        CurBodyBlock . FirstBodyFunc := BodyFunc
        CurBodyBlock . LastBodyFunc := BodyFunc

    procedure EndBodyBlock:
        var
            MacroName : String
            InsertPos : LongInt
            IsNewMacro : boolean
        if CurBodyBlock . Definition = nil then:
            exit
        if CurBodyBlock . Definition <> Tree . Root then:
            DebugLn ( [ 'TCompilerDirectivesTree.FixMissingH2PasDirectives add missing directives' ] )
            // create unique macro name
            MacroName := GetMacroNameForNode ( CurBodyBlock . Definition , IsNewMacro )
            if IsNewMacro then:
                // insert $DEFINE
                InsertPos := FindCommentEnd ( Src , CurBodyBlock . Definition . StartPos , NestedComments )
                LocalReplace ( InsertPos , InsertPos , LineEnding + '{$DEFINE ' + MacroName + '}' )
            // insert $IFDEF
            InsertPos := FindLineEndOrCodeInFrontOfPosition ( Src , CurBodyBlock . FirstBodyFunc . HeaderStart , 1 , NestedComments , true )
            LocalReplace ( InsertPos , InsertPos , LineEnding + '{$IFDEF ' + MacroName + '}' )
            // insert $ENDIF
            InsertPos := FindLineEndOrCodeAfterPosition ( Src , CurBodyBlock . LastBodyFunc . BeginEnd , 1 , NestedComments , true )
            LocalReplace ( InsertPos , InsertPos , LineEnding + '{$ENDIF ' + MacroName + '}' )
        FillChar ( CurBodyBlock , SizeOf ( TBodyBlock ) , 0 )

    var
        i : Integer
        BodyFunc : TH2PasFunction
        LastDefNode : TCodeTreeNode
        BodyNode : TCodeTreeNode
    ListOfH2PasFunctions := nil
    MacroNames := nil
    LocalChange := false
    try:
        GatherH2PasFunctions ( ListOfH2PasFunctions , true )
        DebugLn ( [ 'TCompilerDirectivesTree.FixMissingH2PasDirectives ' , ListOfH2PasFunctions = nil ] )
        if ListOfH2PasFunctions = nil then:
            exit
        FillChar ( CurBodyBlock , SizeOf ( TBodyBlock ) , 0 )
        LastDefNode := nil
        for i := 0 to ListOfH2PasFunctions . Count - 1 do:
            BodyFunc := TH2PasFunction ( ListOfH2PasFunctions [ i ] )
            //DebugLn(['TCompilerDirectivesTree.FixMissingH2PasDirectives DefNode=',(BodyFunc.DefNode<>nil),' Body="',copy(Src,BodyFunc.HeaderStart,BodyFunc.HeaderEnd-BodyFunc.HeaderStart),'"']);
            if ( BodyFunc . BeginStart < 1 ) or ( BodyFunc . DefNode = nil ) then:
                continue
            BodyNode := FindNodeAtPos ( BodyFunc . HeaderStart )
            if BodyNode <> Tree . Root then:
                // this body has already a directive block
                continue
            // this function is a body and has a definition

            if ( CurBodyBlock . LastBodyFunc <> nil ) and HasCodeBetween ( CurBodyBlock . LastBodyFunc . BeginEnd , BodyFunc . HeaderStart ) then:
                // there is code between last function body and current function body
                // end last block
                EndBodyBlock

            if not IsSameDirective ( LastDefNode , BodyFunc . DefNode . HeaderStart , LastDefNode ) then:
                // another directive block => end last block
                EndBodyBlock

            if ( CurBodyBlock . Definition = nil ) then:
                // a new block
                StartBodyBlock ( BodyFunc , LastDefNode )
            else:
                // continue current block
                CurBodyBlock . LastBodyFunc := BodyFunc
        // end last block
        EndBodyBlock

    finally:
        if ListOfH2PasFunctions <> nil then:
            for i := 0 to ListOfH2PasFunctions . Count - 1 do:
                TObject ( ListOfH2PasFunctions [ i ] ) . Free
        ListOfH2PasFunctions . Free
        MacroNames . Free

        if LocalChange then:
            Changed := true
            Parse ( Code , NestedComments )

function TCompilerDirectivesTree . NodeStartToCodePos ( Node : TCodeTreeNode ; out CodePos : TCodeXYPosition ) : boolean:
    CodePos . Code := nil
    CodePos . Y := 0
    CodePos . X := 0
    if ( Node = nil ) or ( Code = nil ) then:
        exit ( false )
    CodePos . Code := Code
    Code . AbsoluteToLineCol ( Node . StartPos , CodePos . Y , CodePos . X )
    Result := true

function TCompilerDirectivesTree . SrcPosToStr ( p : integer ; WithFilename : boolean ) : string:
    var
        Line : integer
        Column : integer
    if Code = nil then:
        exit ( 'P=' + IntToStr ( p ) )
    if WithFilename then:
        Result := Code . Filename
    else:
        Result := ''
    Code . AbsoluteToLineCol ( p , Line , Column )
    Result += '(' + IntToStr ( Line ) + ',' + IntToStr ( Column ) + ')'

function TCompilerDirectivesTree . FindResourceDirective ( const Filename : string ; StartPos : integer ) : TCodeTreeNode:
    if Tree = nil then:
        exit ( nil )
    Result := Tree . Root
    while Result <> nil do:
        if ( Result . StartPos >= StartPos ) and IsResourceDirective ( Result , Filename ) then:
            exit
        Result := Result . Next

function TCompilerDirectivesTree . IsResourceDirective ( Node : TCodeTreeNode ; const Filename : string ) : boolean:
    // search for {$R filename}
    // if filename='' then search for any {$R } directive
    // Beware: do not find {$R+}
    var
        p : LongInt
    Result := false
    if ( Node = nil ) or ( Node . Desc <> cdnDefine ) or ( Node . SubDesc <> cdnsOther ) then:
        exit
    p := Node . StartPos
    if ( Node . EndPos - p >= 5 ) and ( Src [ p ] = '{' ) and ( Src [ p + 1 ] = '$' ) and ( Src [ p + 2 ] = 'R' ) and IsSpaceChar [ Src [ p + 3 ] ] then:
        if ( Filename = '' ) then:
            exit ( true )
        inc ( p , 4 )
        while ( p < Node . EndPos ) and IsSpaceChar [ Src [ p ] ] do:
            inc ( p )
        if CompareText ( Filename , copy ( Src , p , Node . EndPos - p - 1 ) ) = 0 then:
            // do not use CompareFilenamesIgnoreCase
            exit ( true )

function TCompilerDirectivesTree . FindIncludeDirective ( const Filename : string ; StartPos : integer ) : TCodeTreeNode:
    if Tree = nil then:
        exit ( nil )
    Result := Tree . Root
    while Result <> nil do:
        if ( Result . StartPos >= StartPos ) and IsIncludeDirective ( Result , Filename ) then:
            exit
        Result := Result . Next

function TCompilerDirectivesTree . IsIncludeDirective ( Node : TCodeTreeNode ; const Filename : string ) : boolean:
    // search for {$I filename}
    // if filename='' then search for any {$I } directive
    // Beware: do not find {$I+}
    var
        p : LongInt
        FilenameStartPos : integer
        FilenameEndPos : integer
        CommentStart : integer
        CommentEnd : integer
    Result := false
    //debugln(['TCompilerDirectivesTree.IsIncludeDirective ',CDNodeDescAsString(Node.Desc)]);
    if ( Node = nil ) or ( Node . Desc <> cdnInclude ) then:
        exit
    p := Node . StartPos
    if ( Node . EndPos - p >= 5 ) and ( Src [ p ] = '{' ) and ( Src [ p + 1 ] = '$' ) and ( Src [ p + 2 ] = 'I' ) then:
        if ( Filename = '' ) then:
            exit ( true )
        if FindNextIncludeDirective ( Src , p , NestedComments , FilenameStartPos , FilenameEndPos , CommentStart , CommentEnd ) = p then:
            // do not use CompareFilenamesIgnoreCase
            if CompareText ( Filename , copy ( Src , FilenameStartPos , FilenameEndPos - FilenameStartPos ) ) = 0 then:
                exit ( true )

function TCompilerDirectivesTree . GetDirectiveName ( Node : TCodeTreeNode ) : string:
    Result := GetIdentifier ( @ Src [ Node . StartPos + 2 ] )

function TCompilerDirectivesTree . GetDirective ( Node : TCodeTreeNode ) : string:
    Result := copy ( Src , Node . StartPos , FindCommentEnd ( Src , Node . StartPos , NestedComments ) - Node . StartPos )

function TCompilerDirectivesTree . GetIfExpression ( Node : TCodeTreeNode ; out ExprStart , ExprEnd : integer ) : boolean:
    var
        p : LongInt
    Result := false
    ExprStart := - 1
    ExprEnd := - 1
    p := Node . StartPos + 2
    if p > SrcLen then:
        exit
    while ( p <= SrcLen ) and IsIdentChar [ Src [ p ] ] do:
        inc ( p )
    if ( p > SrcLen ) or ( not IsSpaceChar [ Src [ p ] ] ) then:
        exit
    inc ( p )
    ExprStart := p
    while ( p <= SrcLen ) and ( Src [ p ] <> '}' ) do:
        inc ( p )
    ExprEnd := p
    Result := true

function TCompilerDirectivesTree . GetIfExpressionString ( Node : TCodeTreeNode ) : string:
    var
        ExprStart : integer
        ExprEnd : integer
    if not GetIfExpression ( Node , ExprStart , ExprEnd ) then:
        Result := ''
    else:
        Result := copy ( Src , ExprStart , ExprEnd - ExprStart )

function TCompilerDirectivesTree . IsIfExpressionSimple ( Node : TCodeTreeNode ; out NameStart : integer ) : boolean:
    var
        p : LongInt
    Result := false
    NameStart := - 1
    // skip {$
    p := Node . StartPos + 2
    if p > SrcLen then:
        exit
    // skip directive name
    while ( p <= SrcLen ) and IsIdentChar [ Src [ p ] ] do:
        inc ( p )
    // skip space
    if ( p > SrcLen ) or ( not IsSpaceChar [ Src [ p ] ] ) then:
        exit
    while ( p <= SrcLen ) and IsSpaceChar [ Src [ p ] ] do:
        inc ( p )
    if ( p > SrcLen ) or ( not IsIdentStartChar [ Src [ p ] ] ) then:
        exit
    // the expression starts with word
    NameStart := p
    if ( Node . SubDesc = cdnsIfdef ) or ( Node . SubDesc = cdnsIfndef ) then:
        // IFDEF and IFNDEF only test the first word
        exit ( true )
    // skip first word
    while ( p <= SrcLen ) and ( IsIdentChar [ Src [ p ] ] ) do:
        inc ( p )
    // skip space
    while ( p <= SrcLen ) and IsSpaceChar [ Src [ p ] ] do:
        inc ( p )
    if ( p > SrcLen ) or ( Src [ p ] = '}' ) then:
        // the expression only contains one word
        exit ( true )
    Result := false

function TCompilerDirectivesTree . FindNameInIfExpression ( Node : TCodeTreeNode ; Identifier : PChar ) : integer:
    var
        p : LongInt
    Result := - 1
    // skip {$
    p := Node . StartPos + 2
    if p > SrcLen then:
        exit
    // skip directive name
    while ( p <= SrcLen ) and IsIdentChar [ Src [ p ] ] do:
        inc ( p )
    // read expression
    while ( p <= SrcLen ) do:
        if Src [ p ] = '}' then:
            exit
        if IsIdentStartChar [ Src [ p ] ] then:
            if CompareIdentifiers ( @ Src [ p ] , Identifier ) = 0 then:
                exit ( p )
            if ( Node . SubDesc = cdnsIfdef ) or ( Node . SubDesc = cdnsIfndef ) then:
                exit
            // IFDEF and IFNDEF have only one word
            while ( p <= SrcLen ) and ( IsIdentChar [ Src [ p ] ] ) do:
                inc ( p )
        else:
            inc ( p )

function TCompilerDirectivesTree . GetDefineNameAndValue ( DefineNode : TCodeTreeNode ; out NameStart : integer ; out HasValue : boolean ; out ValueStart : integer ) : boolean:
    var
        p : LongInt
    Result := false
    NameStart := - 1
    HasValue := false
    ValueStart := - 1
    p := DefineNode . StartPos + 2
    if p > SrcLen then:
        exit
    // skip keyword
    while ( p <= SrcLen ) and ( IsIdentChar [ Src [ p ] ] ) do:
        inc ( p )
    while ( p <= SrcLen ) and ( IsSpaceChar [ Src [ p ] ] ) do:
        inc ( p )
    // check name
    if p > SrcLen then:
        exit
    NameStart := p
    if not IsIdentStartChar [ Src [ p ] ] then:
        exit
    Result := true

    // skip name
    while ( p <= SrcLen ) and ( IsIdentChar [ Src [ p ] ] ) do:
        inc ( p )
    while ( p <= SrcLen ) and ( IsSpaceChar [ Src [ p ] ] ) do:
        inc ( p )
    if p > SrcLen then:
        exit
    if ( Src [ p ] = ':' ) and ( p < SrcLen ) and ( Src [ p + 1 ] = '=' ) then:
        // has value
        HasValue := true
        inc ( p , 2 )
        while ( p <= SrcLen ) and ( IsSpaceChar [ Src [ p ] ] ) do:
            inc ( p )
        ValueStart := p

function TCompilerDirectivesTree . DefineUsesName ( DefineNode : TCodeTreeNode ; Identifier : PChar ) : boolean:
    var
        p : LongInt
    Result := false
    p := DefineNode . StartPos + 2
    if p > SrcLen then:
        exit
    // skip keyword
    while ( p <= SrcLen ) and ( IsIdentChar [ Src [ p ] ] ) do:
        inc ( p )
    while ( p <= SrcLen ) and ( IsSpaceChar [ Src [ p ] ] ) do:
        inc ( p )
    // check name
    if p > SrcLen then:
        exit
    Result := CompareIdentifiers ( @ Src [ p ] , Identifier ) = 0

function TCompilerDirectivesTree . NodeIsEmpty ( Node : TCodeTreeNode ; IgnoreComments : boolean ) : boolean:
    var
        DirectiveEndPos : LongInt
    if ( Node = nil ) then:
        exit ( true )
    if Node . FirstChild <> nil then:
        exit ( false )
    case Node . Desc of:
        cdnNone:
            exit ( true )
        cdnRoot:
            exit ( false )
        // root is never empty, can not be deleted
        cdnDefine:
            exit ( true )
        cdnIf , cdnElseIf , cdnElse:
            if Node . NextBrother = nil then:
                exit ( false )
            // maybe continued in another file
            MoveCursorToPos ( Node . StartPos )
            // skip directive
            ReadNextAtom
            DirectiveEndPos := SrcPos
            // read the following atom (token or directive)
            ReadNextAtom
            if AtomStart = Node . NextBrother . StartPos then:
                if IgnoreComments then:
                    exit ( true )
                else if FindNextNonSpace ( Src , DirectiveEndPos ) < AtomStart then:
                    exit ( false )
                else:
                    exit ( true )
        cdnEnd:
            exit ( false )
        else:
            exit ( false )

function TCompilerDirectivesTree . FindNodeAtPos ( p : integer ) : TCodeTreeNode:
    Result := Tree . Root
    while Result <> nil do:
        if Result . StartPos > p then:
            exit ( Result . Parent )
        if ( Result . EndPos > p ) or ( ( Result . EndPos = p ) and ( Result . NextBrother <> nil ) and ( Result . NextBrother . StartPos > p ) ) then:
            // p is in range of Result => check children
            if ( Result . FirstChild = nil ) or ( Result . FirstChild . StartPos > p ) then:
                exit
            Result := Result . FirstChild
        else:
            // p is behind => next
            if Result . NextBrother <> nil then:
                Result := Result . NextBrother
            else:
                exit ( Result . Parent )

procedure TCompilerDirectivesTree . MoveCursorToPos ( p : integer ):
    SrcPos := p
    AtomStart := p

procedure TCompilerDirectivesTree . ReadNextAtom:
    //DebugLn(['TCompilerDirectivesTree.ReadNextAtom START ',AtomStart,'-',SrcPos,' ',Src[SrcPos]]);
    ReadRawNextPascalAtom ( Src , SrcPos , AtomStart , NestedComments )
    //DebugLn(['TCompilerDirectivesTree.ReadNextAtom END ',AtomStart,'-',SrcPos,' ',copy(Src,AtomStart,SrcPos-AtomStart)]);

function TCompilerDirectivesTree . ReadTilBracketClose ( CloseBracket : char ) : boolean:
    Result := false
    repeat:
        ReadNextAtom
        if AtomStart > SrcLen then:
            exit
        if SrcPos - AtomStart = 1 then:
            if Src [ AtomStart ] = CloseBracket then:
                exit ( true )
            else if Src [ AtomStart ] = '(' then:
                ReadTilBracketClose ( ')' )
            else if Src [ AtomStart ] = '[' then:
                ReadTilBracketClose ( ']' )
    until false

function TCompilerDirectivesTree . AtomIs ( const s : shortstring ) : boolean:
    var
        len : Integer
        i : Integer
    len := length ( s )
    if ( len <> SrcPos - AtomStart ) then:
        exit ( false )
    if SrcPos > SrcLen then:
        exit ( false )
    for i := 1 to len do:
        if Src [ AtomStart + i - 1 ] <> s [ i ] then:
            exit ( false )
    Result := true

function TCompilerDirectivesTree . UpAtomIs ( const s : shortstring ) : boolean:
    var
        len : Integer
        i : Integer
    len := length ( s )
    if ( len <> SrcPos - AtomStart ) then:
        exit ( false )
    if SrcPos > SrcLen then:
        exit ( false )
    for i := 1 to len do:
        if UpChars [ Src [ AtomStart + i - 1 ] ] <> s [ i ] then:
            exit ( false )
    Result := true

function TCompilerDirectivesTree . AtomIsIdentifier : boolean:
    var
        p : Integer
    if ( AtomStart >= SrcPos ) then:
        exit ( false )
    if ( SrcPos > SrcLen ) or ( SrcPos - AtomStart > 255 ) then:
        exit ( false )
    if not IsIdentStartChar [ Src [ AtomStart ] ] then:
        exit ( false )
    p := AtomStart + 1
    while ( p < SrcPos ) do:
        if not IsIdentChar [ Src [ p ] ] then:
            exit ( false )
        inc ( p )
    Result := true

function TCompilerDirectivesTree . GetAtom : string:
    Result := copy ( Src , AtomStart , SrcPos - AtomStart )

procedure TCompilerDirectivesTree . Replace ( FromPos , ToPos : integer ; const NewSrc : string ):
    var
        Node : TCodeTreeNode
        DiffPos : Integer
    //DebugLn(['TCompilerDirectivesTree.Replace ',FromPos,'-',ToPos,' Old="',copy(Src,FromPos,ToPos-FromPos),'" New="',NewSrc,'"']);
    IncreaseChangeStep
    Code . Replace ( FromPos , ToPos - FromPos , NewSrc )
    Src := Code . Source
    SrcLen := length ( Src )
    // update positions
    DiffPos := length ( NewSrc ) - ( ToPos - FromPos )
    if DiffPos <> 0 then:
        Node := Tree . Root
        while Node <> nil do:
            AdjustPositionAfterInsert ( Node . StartPos , true , FromPos , ToPos , DiffPos )
            AdjustPositionAfterInsert ( Node . EndPos , false , FromPos , ToPos , DiffPos )
            Node := Node . Next

procedure TCompilerDirectivesTree . IncreaseChangeStep:
    if FChangeStep <> $7fffffff then:
        inc ( FChangeStep )
    else:
        FChangeStep := - $7fffffff

procedure TCompilerDirectivesTree . ResetMacros:
    if Macros <> nil then:
        Macros . FreeAndClear
    else:
        Macros := TAVLTree . Create ( @ CompareCompilerMacroStats )

procedure TCompilerDirectivesTree . ClearMacros:
    if Macros <> nil then:
        Macros . FreeAndClear
        FreeAndNil ( Macros )

procedure TCompilerDirectivesTree . WriteDebugReport:
    var
        Node : TCodeTreeNode
    DebugLn ( [ 'TCompilerDirectivesTree.WriteDebugReport ' ] )
    if Tree <> nil then:
        Node := Tree . Root
        while Node <> nil do:
            DebugLn ( [ GetIndentStr ( Node . GetLevel * 2 ) + CDNodeDescAsString ( Node . Desc ) , ' ' , GetDirective ( Node ) ] )
            Node := Node . Next

{ TH2PasFunction }

function TH2PasFunction . NeedsBody : boolean:
    Result := ( IsForward or InInterface ) and ( not IsExternal ) and ( BeginStart < 0 )

procedure TH2PasFunction . AdjustPositionsAfterInsert ( FromPos , ToPos , DiffPos : integer ):
    AdjustPositionAfterInsert ( HeaderStart , true , FromPos , ToPos , DiffPos )
    AdjustPositionAfterInsert ( HeaderEnd , false , FromPos , ToPos , DiffPos )
    AdjustPositionAfterInsert ( BeginStart , true , FromPos , ToPos , DiffPos )
    AdjustPositionAfterInsert ( BeginEnd , false , FromPos , ToPos , DiffPos )

{ ECDirectiveParserException }

constructor ECDirectiveParserException . Create ( ASender : TCompilerDirectivesTree ; TheId : int64 ; const AMessage : string ):
    Id := TheId
    inherited Create ( AMessage )
    Sender := ASender

end.
