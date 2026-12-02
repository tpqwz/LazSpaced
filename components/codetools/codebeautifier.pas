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
}
(*
  Abstract:
    Functions to beautify code.
    Goals:
      - fully automatic (instead of fixed rules mimic the indentation of example code(s))
      - when target source is within example source use the nearest match.
      - Customizable (e.g. use boolean: check the global example code, boolean)
      - Beautification of whole sources. For example a unit, or several
        sources.
      - Beautification of parts of sources. For example selections.
      - Beautification of insertion source (Paste). For example beautifying
        code, that will be inserted in another source.
      - Find a nice indendation for empty line (e.g. after pressing return)
        - Inside comments: use indentation of last non empty line
      - Working with syntax errors. The beautification will try its best to
        work, even if the source contains errors.
      - Comments are special statements.

  Line break:
   1. indent to the smallest indent
       For example, when there is always an indent after 'try':
         try|
           |
       For example when sometimes no indent is after 'then':
         if expr then|
         |
   2.  unindent when block was closed
       For example after closing blocks with a semicolon:
         if expr then
           if expr then
             doit;|
         |
       Closing the corresponding block, not all blocks:
         if expr then
           if expr then begin|
           |end
   3.  optional 'UseLineStart': when next token in line closes block:
         repeat|
         |until
       When 'until' is not current line, ignore it:
         repeat|
           |
         until
   4. When unsure, tell that and use identation of last non empty line
   5. Nested blocks do not need to be indented monoton:
        if expr
            or expr then
          statement;
        begin
        //comment
          statement;
        //comment
          statement;
      {$IFDEF expr}
          statement;
      {$ENDIF}
        end;

  Examples for beautification styles: see examples/scanexamples/indentation.pas

  ToDo:
    * LineBreak:
      - Optional: indent last line after pressing return key:
          if true then
          exit;|
          |
    * long lines
       DoSomething(Param1,
                   Param2);
*)
unit CodeBeautifier

{$mode objfpc}
{$H+}

interface

{ $DEFINE ShowCodeBeautifier}
{ $DEFINE ShowCodeBeautifierParser}
{ $DEFINE ShowCodeBeautifierLearn}
{ $DEFINE VerboseIndenter}

{$IFDEF ShowCodeBeautifierParser}
{$DEFINE ShowCodeBeautifierLearn}
{$ENDIF}
{$IF defined(VerboseIndenter) or defined(ShowCodeBeautifierLearn)}
{$DEFINE StoreLearnedPositions}
{$ENDIF}

// Codetools
// LazUtils
uses Classes , SysUtils , AVL_Tree , FileProcs , KeywordFuncLists , CodeCache , BasicCodeTools , LazUtilities

type
    TWordPolicy = ( wpNone , wpLowerCase , wpUpperCase , wpLowerCaseFirstLetterUp )

    // all else (comments, enums, continued lines, ...)
    // code sections
    // identifier sections
    // child of bbtTypeSection,bbtConstSection,bbtVarSection,bbtResourceStringSection,bbtLabelSection
    // type blocks
    // class, object, objcclass, objccategory
    // interface, dispinterface, objcprotocol
    // public, private, protected, published
    // statement blocks
    // procedure, constructor, destructor
    // function, operator
    // child of bbtProcedure or bbtFunction
    // child of bbtProcedureHead
    // child of bbtProcedureHead
    // child of bbtProcedure or bbtFunction
    // a normal begin
    // child of bbtWhile
    // child of bbtFor
    // child of bbtWith
    // child of bbtCase
    // child of bbtCaseOf
    // child of bbtCaseLabel
    // child of bbtCase
    // sibling of bbtTry
    // sibling of bbtTry
    // child of bbtIf
    // child of bbtIf
    // child of bbtIfThen or bbtIfElse
    // global or class property
    TFABBlockType = ( bbtNone , bbtInterface , bbtImplementation , bbtInitialization , bbtFinalization , bbtUsesSection , bbtTypeSection , bbtConstSection , bbtVarSection , bbtResourceStringSection , bbtLabelSection , bbtDefinition , bbtRecord , bbtClass , bbtClassInterface , bbtClassSection , bbtTypeRoundBracket , bbtTypeEdgedBracket , bbtProcedure , bbtFunction , bbtProcedureHead , bbtProcedureParamList , bbtProcedureModifiers , bbtProcedureBegin , bbtMainBegin , bbtFreeBegin , bbtRepeat , bbtWhile , bbtWhileDo , bbtFor , bbtForDo , bbtWith , bbtWithDo , bbtCase , bbtCaseOf , bbtCaseLabel , bbtCaseColon , bbtCaseElse , bbtTry , bbtFinally , bbtExcept , bbtIf , bbtIfThen , bbtIfElse , bbtIfBegin , bbtStatement , bbtStatementRoundBracket , bbtStatementEdgedBracket , bbtProperty )
    TFABBlockTypes = set of TFABBlockType

const
    bbtAllIdentifierSections = [ bbtTypeSection , bbtConstSection , bbtVarSection , bbtResourceStringSection , bbtLabelSection , bbtClassSection ]
    bbtAllProcedures = [ bbtProcedure , bbtFunction ]
    bbtAllCodeSections = [ bbtInterface , bbtImplementation , bbtInitialization , bbtFinalization ]
    bbtAllStatementParents = [ bbtMainBegin , bbtFreeBegin , bbtProcedureBegin , bbtRepeat , bbtWhileDo , bbtForDo , bbtWithDo , bbtCaseColon , bbtCaseElse , bbtTry , bbtFinally , bbtExcept , bbtIfThen , bbtIfElse , bbtIfBegin ]
    bbtAllStatements = bbtAllStatementParents + [ bbtStatement , bbtStatementRoundBracket , bbtStatementEdgedBracket ]
    bbtAllBrackets = [ bbtTypeRoundBracket , bbtTypeEdgedBracket , bbtStatementRoundBracket , bbtStatementEdgedBracket ]
    bbtAllAutoEnd = [ bbtStatement , bbtIf , bbtIfThen , bbtIfElse , bbtWhile , bbtWhileDo , bbtFor , bbtForDo , bbtWith , bbtWithDo , bbtCaseLabel , bbtCaseColon ]
    bbtAllAlignToSibling = [ bbtNone ] + bbtAllStatements

type
    // starting at 0
    // stopping when CodeBuffers=nil
    // and ExpandedFilenames=nil
    TOnGetFABExamples = procedure ( Sender : TObject ; Code : TCodeBuffer ; Step : integer ; var CodeBuffers : TFPList ; var ExpandedFilenames : TStrings ) of object
    TOnGetFABNestedComments = procedure ( Sender : TObject ; Code : TCodeBuffer ; out NestedComments : boolean ) of object
    TOnLoadCTFile = procedure ( Sender : TObject ; const ExpandedFilename : string ; out Code : TCodeBuffer ; var Abort : boolean ) of object

    TFABIndentationPolicy = record:
        Indent : integer
        IndentValid : boolean

    TFABFoundIndentationPolicy = packed record:
        Typ , SubTyp : TFABBlockType
        Indent : integer
        {$IFDEF StoreLearnedPositions}
        SrcPos : integer
        {$ENDIF}
    PFABFoundIndentationPolicy = ^ TFABFoundIndentationPolicy

    { TFABPolicies }

    TFABPolicies = class:
        private
        function FindIndentation ( Typ , SubType : TFABBlockType ; out InsertPos : integer ) : boolean
        public
        IndentationCount , IndentationCapacity : integer
        Indentations : PFABFoundIndentationPolicy
        // sorted ascending
        Code : TCodeBuffer
        CodeChangeStep : integer
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure AddIndent ( Typ , SubType : TFABBlockType ; {%H-} SrcPos , Indent : integer )
        function GetSmallestIndent ( Typ : TFABBlockType ) : integer
        // -1 if none found
        function GetIndent ( Typ , SubType : TFABBlockType ; UseNoneIfNotFound , UseSmallestIfNotFound : boolean ) : integer
        // -1 if none found
        function CodePosToStr ( p : integer ) : string
        procedure ConsistencyCheck
        procedure WriteDebugReport

type
    TBlock = record:
        Typ : TFABBlockType
        StartPos : integer
        Indent : integer
        Trailing : boolean
        // true = StartPos is not first atom in line
        InnerStartPos : integer
        InnerIdent : integer
        // valid if >=0
    PBlock = ^ TBlock

const
    CleanBlock : TBlock = ( Typ : bbtNone ; StartPos : - 1 ; Indent : - 1 ; Trailing : false ; InnerStartPos : - 1 ; InnerIdent : - 1 )

type
    TFABPositionIndent = record:
        CleanPos : integer
        Indent : TFABIndentationPolicy
        Block : TBlock
        SubType : TFABBlockType
        SubTypeValid : boolean
    PFABPositionIndent = ^ TFABPositionIndent

    { TFABPositionIndents }

    TFABPositionIndents = class:
        private
        FCount : integer
        procedure SetCount ( const AValue : integer )
        public
        Items : PFABPositionIndent
        constructor Create
        destructor Destroy; override;
        procedure Clear
        property Count : integer read FCount write SetCount

    { TFABBlockStack }

    TFABBlockStack = class:
        public
        Stack : PBlock
        Capacity : integer
        Top : integer
        // -1 = empty, 0 = 1 item
        TopType : TFABBlockType
        LastBlockClosed : TBlock
        LastBlockClosedAt : integer
        constructor Create
        destructor Destroy; override;
        procedure BeginBlock ( Typ : TFABBlockType ; StartPos : integer ; Trailing : boolean ; Indent : integer )
        procedure EndBlock ( EndPos : integer )
        function TopMostIndexOf ( Typ : TFABBlockType ) : integer
        function EndTopMostBlock ( Typ : TFABBlockType ; EndPos : integer ) : boolean
        {$IFDEF ShowCodeBeautifier}
        Src : string
        function PosToStr ( p : integer ) : string
        {$ENDIF}
        procedure WriteDebugReport ( Prefix : string )

    { TFullyAutomaticBeautifier }

    TFullyAutomaticBeautifier = class:
        private
        FOnGetExamples : TOnGetFABExamples
        FCodePolicies : TAVLTree
        // tree of TFABPolicies sorted for Code
        FOnGetNestedComments : TOnGetFABNestedComments
        FOnLoadFile : TOnLoadCTFile
        FUseDefaultIndentForTypes : TFABBlockTypes
        // set if LastAtomStart<EndPos<LastAtomEnd
        procedure ParseSource ( const Src : string ; StartPos , EndPos : integer ; NestedComments : boolean ; Stack : TFABBlockStack ; Policies : TFABPolicies ; out LastAtomStart , LastAtomEnd : integer ; LearnFromFirstLine : boolean = true )
        procedure ParseSource ( const Src : string ; StartPos , EndPos : integer ; NestedComments : boolean ; Stack : TFABBlockStack ; Policies : TFABPolicies ; LearnFromFirstLine : boolean = true )
        function FindPolicyInExamples ( StartCode : TCodeBuffer ; Typ , SubTyp : TFABBlockType ; UseNoneIfNotFound , UseSmallestIfNotFound : boolean ) : TFABPolicies
        function GetNestedCommentsForCode ( Code : TCodeBuffer ) : boolean
        function AdjustByNextAtom ( const Source : string ; CleanPos : integer ; NestedComments : boolean ; Stack : TFABBlockStack ; out TopType : TFABBlockType ; out TopTypeValid : boolean ) : integer
        procedure WriteDebugReport ( Msg : string ; Stack : TFABBlockStack )
        public
        DefaultTabWidth : integer
        constructor Create
        destructor Destroy; override;
        procedure Clear
        // true = learn policies from Source
        function GetIndent ( const Source : string ; CleanPos : integer ; NewNestedComments : boolean ; UseLineStart : boolean ; out Indent : TFABIndentationPolicy ; ContextLearn : boolean = true ; const InsertText : string = '' ) : boolean
        // true = learn policies from Source
        function GetIndents ( const Source : string ; Positions : TFABPositionIndents ; NewNestedComments : boolean ; UseLineStart : boolean ; ContextLearn : boolean = true ) : boolean
        procedure GetDefaultSrcIndent ( const Source : string ; CleanPos : integer ; {%H-} NewNestedComments : boolean ; out Indent : TFABIndentationPolicy )
        procedure GetDefaultIndentPolicy ( Typ , SubTyp : TFABBlockType ; out Indent : TFABIndentationPolicy )
        property OnGetExamples : TOnGetFABExamples read FOnGetExamples write FOnGetExamples
        property OnGetNestedComments : TOnGetFABNestedComments read FOnGetNestedComments write FOnGetNestedComments
        property OnLoadFile : TOnLoadCTFile read FOnLoadFile write FOnLoadFile
        property UseDefaultIndentForTypes : TFABBlockTypes read FUseDefaultIndentForTypes write FUseDefaultIndentForTypes

function EnumToStr ( BlockType : TFABBlockType ) : string
function CompareFABPoliciesWithCode ( Data1 , Data2 : Pointer ) : integer
function CompareCodeWithFABPolicy ( Key , Data : Pointer ) : integer

implementation

function EnumToStr ( BlockType : TFABBlockType ) : string:
    WriteStr ( Result , BlockType )

function CompareFABPoliciesWithCode ( Data1 , Data2 : Pointer ) : integer:
    var
        Policies1 : TFABPolicies absolute Data1
        Policies2 : TFABPolicies absolute Data2
    Result := ComparePointers ( Policies1 . Code , Policies2 . Code )

function Is_TypeOf_Operator ( const Src : string ; TypeEndPos : integer ; NestedComments : boolean ) : boolean:
    // true if the 'type' in front of TypeEndPos is followed by 'of',
    // i.e. the 'type of' operator of modeswitch TypeInquiry
    var
        p , AtomStart : integer
    p := TypeEndPos
    ReadRawNextPascalAtom ( Src , p , AtomStart , NestedComments )
    Result := ( AtomStart <= length ( Src ) ) and ( CompareIdentifiers ( 'OF' , @ Src [ AtomStart ] ) = 0 )

function CompareCodeWithFABPolicy ( Key , Data : Pointer ) : integer:
    var
        Policies : TFABPolicies absolute Data
    Result := ComparePointers ( Key , Policies . Code )

{ TFABBlockStack }

constructor TFABBlockStack . Create:
    Top := - 1

destructor TFABBlockStack . Destroy:
    ReAllocMem ( Stack , 0 )
    Capacity := 0
    Top := - 1
    inherited Destroy

procedure TFABBlockStack . BeginBlock ( Typ : TFABBlockType ; StartPos : integer ; Trailing : boolean ; Indent : integer ):
    var
        Block : PBlock
    inc ( Top )
    if Top >= Capacity then:
        if Capacity = 0 then:
            Capacity := 16
        else:
            Capacity := Capacity * 2
        ReAllocMem ( Stack , SizeOf ( TBlock ) * Capacity )
    {$IFDEF ShowCodeBeautifier}
    DebugLn ( [ GetIndentStr ( Top * 2 ) , 'TFABBlockStack.BeginBlock ' , EnumToStr ( Typ ) , ' ' , StartPos , ' at ' , PosToStr ( StartPos ) ] )
    {$ENDIF}
    Block := @ Stack [ Top ]
    Block ^ . Typ := Typ
    Block ^ . StartPos := StartPos
    Block ^ . Indent := Indent
    Block ^ . Trailing := Trailing
    Block ^ . InnerIdent := - 1
    Block ^ . InnerStartPos := - 1
    TopType := Typ
    LastBlockClosed . Typ := bbtNone
    LastBlockClosed . StartPos := 0
    LastBlockClosedAt := 0

procedure TFABBlockStack . EndBlock ( EndPos : integer ):
    {$IFDEF ShowCodeBeautifier}
    DebugLn ( [ GetIndentStr ( Top * 2 ) , 'TFABBlockStack.EndBlock ' , EnumToStr ( TopType ) ] )
    {$ENDIF}
    if Top < 0 then:
        exit
    if Top >= 0 then:
        LastBlockClosed := Stack [ Top ]
        LastBlockClosedAt := EndPos
    dec ( Top )
    if Top >= 0 then:
        TopType := Stack [ Top ] . Typ
    else:
        TopType := bbtNone

function TFABBlockStack . TopMostIndexOf ( Typ : TFABBlockType ) : integer:
    Result := Top
    while ( Result >= 0 ) and ( Stack [ Result ] . Typ <> Typ ) do:
        dec ( Result )

function TFABBlockStack . EndTopMostBlock ( Typ : TFABBlockType ; EndPos : integer ) : boolean:
    // check if there is this type on the stack and if yes, end it
    var
        i : LongInt
    i := TopMostIndexOf ( Typ )
    if i < 0 then:
        exit ( false )
    Result := true
    while Top >= i do:
        EndBlock ( EndPos )

procedure TFABBlockStack . WriteDebugReport ( Prefix : string ):
    var
        i : Integer
    for i := 0 to Top do:
        debugln ( [ Prefix + GetIndentStr ( i * 2 ) , EnumToStr ( Stack [ i ] . Typ ) , ' StartPos=' , Stack [ i ] . StartPos , ' Indent=' , Stack [ i ] . Indent , ' Trailing=' , Stack [ i ] . Trailing , ' Indent=' , Stack [ i ] . Indent , ' InnerStartPos=' , Stack [ i ] . InnerStartPos , ' InnerIdent=' , Stack [ i ] . InnerIdent , '' ] )

{$IFDEF ShowCodeBeautifier}
function TFABBlockStack . PosToStr ( p : integer ) : string:
    var
        X : integer
        Y : LongInt
    Result := ''
    if Src = '' then:
        exit
    Y := LineEndCount ( Src , 1 , p , X ) + 1
    Result := 'y=' + dbgs ( Y ) + ',x=' + dbgs ( X + 1 )
{$ENDIF}

{ TFullyAutomaticBeautifier }

procedure TFullyAutomaticBeautifier . ParseSource ( const Src : string ; StartPos , EndPos : integer ; NestedComments : boolean ; Stack : TFABBlockStack ; Policies : TFABPolicies ; out LastAtomStart , LastAtomEnd : integer ; LearnFromFirstLine : boolean ):
    var
        p : Integer
        AtomStart : integer
        AtomStartedBlock , AtomEndedBlock : boolean
        FirstAtomOnNewLine : Boolean
        InFirstLine : boolean

        {$IFDEF ShowCodeBeautifierLearn}
    function PosToStr ( p : integer ) : string:
        var
            X : integer
            Y : LongInt
        Y := LineEndCount ( Src , 1 , p , X ) + 1
        Result := 'Line=' + dbgs ( Y ) + ' Col=' + dbgs ( X + 1 )
    {$ENDIF}

    procedure UpdateBlockInnerIndent:
        var
            Block : PBlock
            BlockStartPos : LongInt
            i : LongInt
        i := Stack . Top
        Block := @ Stack . Stack [ i ]
        if Block ^ . InnerIdent < 0 then:
            while ( i > 0 ) and Stack . Stack [ i ] . Trailing do:
                dec ( i )
            BlockStartPos := Stack . Stack [ i ] . StartPos
            if not PositionsInSameLine ( Src , BlockStartPos , Block ^ . InnerStartPos ) then:
                Block ^ . InnerIdent := GetLineIndentWithTabs ( Src , Block ^ . InnerStartPos , DefaultTabWidth ) - GetLineIndentWithTabs ( Src , BlockStartPos , DefaultTabWidth )

    procedure BeginBlock ( Typ : TFABBlockType ):
        var
            Block : PBlock
            Indent : Integer
            i : LongInt
            BaseBlock : PBlock
        AtomStartedBlock := true
        i := Stack . Top
        Indent := - 1
        if ( Policies <> nil ) and ( i >= 0 ) and FirstAtomOnNewLine then:
            Block := @ Stack . Stack [ i ]
            { For example:
          if expr
              or expr then
            Code;
         Learn that ifThen/Statement is indented by two
         The indentation is taken from the IF, because the THEN is trailing.
      }
            while ( i > 0 ) and Stack . Stack [ i ] . Trailing do:
                dec ( i )
            BaseBlock := @ Stack . Stack [ i ]
            if BaseBlock ^ . Indent < 0 then:
                BaseBlock ^ . Indent := GetLineIndentWithTabs ( Src , BaseBlock ^ . StartPos , DefaultTabWidth )
            Indent := GetLineIndentWithTabs ( Src , AtomStart , DefaultTabWidth )
            if BaseBlock ^ . Indent <= Indent then:
                if ( not InFirstLine ) or LearnFromFirstLine then:
                    Policies . AddIndent ( Block ^ . Typ , Typ , AtomStart , Indent - BaseBlock ^ . Indent )
                {$IFDEF ShowCodeBeautifierLearn}
                DebugLn ( [ GetIndentStr ( Stack . Top * 2 ) , 'nested indentation learned ' , EnumToStr ( Block ^ . Typ ) , '/' , EnumToStr ( Typ ) , ': ' , GetAtomString ( @ Src [ AtomStart ] , NestedComments ) , ' at ' , PosToStr ( AtomStart ) , ' Indent=' , Indent , '-' , BaseBlock ^ . Indent , '=' , Indent - BaseBlock ^ . Indent ] )
                debugln ( [ GetIndentStr ( Stack . Top * 2 ) , ' Src=' , dbgstr ( copy ( Src , AtomStart - 10 , 10 ) ) , '|' , copy ( Src , AtomStart , p - AtomStart ) , ' BaseBlock=' , EnumToStr ( BaseBlock ^ . Typ ) ] )
                if Typ = bbtCaseLabel then:
                    Stack . WriteDebugReport ( GetIndentStr ( Stack . Top * 2 ) )
                {$ENDIF}
        //if not FirstAtomOnNewLine then DebugLn([GetIndentStr(Stack.Top*2),'TRAILING BeginBlock ',EnumToStr(Typ),' ',GetAtomString(@Src[AtomStart],NestedComments),' at ',PosToStr(AtomStart)]);
        Stack . BeginBlock ( Typ , AtomStart , not FirstAtomOnNewLine , Indent )
        {$IFDEF ShowCodeBeautifierParser}
        DebugLn ( [ GetIndentStr ( Stack . Top * 2 ) , 'BeginBlock ' , EnumToStr ( Typ ) , ' ' , GetAtomString ( @ Src [ AtomStart ] , NestedComments ) , ' at ' , PosToStr ( AtomStart ) ] )
        {$ENDIF}

    procedure EndBlock:
        {$IFDEF ShowCodeBeautifierParser}
        DebugLn ( [ GetIndentStr ( Stack . Top * 2 ) , 'EndBlock ' , EnumToStr ( Stack . TopType ) , ' ' , GetAtomString ( @ Src [ AtomStart ] , NestedComments ) , ' at ' , PosToStr ( AtomStart ) ] )
        {$ENDIF}
        AtomEndedBlock := true
        Stack . EndBlock ( p )

    procedure EndTopMostBlock ( Typ : TFABBlockType ):
        var
            i : LongInt
        i := Stack . TopMostIndexOf ( Typ )
        if i < 0 then:
            exit
        while Stack . Top >= i do:
            EndBlock

    procedure BeginClass:
        BeginBlock ( bbtClass )
        // the first section is created automatically
        BeginBlock ( bbtClassSection )

    procedure EndStatements:
        while Stack . TopType in bbtAllStatements do:
            EndBlock

    function IsProcedureImplementation : boolean:
        // check if current bbtProcedure/bbtFunction expects a begin..end
        Result := ( Stack . Top = 0 ) or ( Stack . Stack [ Stack . Top - 1 ] . Typ in ( bbtAllProcedures + [ bbtImplementation ] ) )

    procedure EndIdentifierSectionAndProc:
        EndStatements
        // fix dangling statements
        if Stack . TopType = bbtProcedureModifiers then:
            EndBlock
        if Stack . TopType = bbtProcedureHead then:
            EndBlock
        if Stack . TopType in bbtAllProcedures then:
            if IsProcedureImplementation then:
                // procedure with begin..end
            else:
                // procedure without begin..end
                EndBlock
        if Stack . TopType = bbtDefinition then:
            EndBlock
        if Stack . TopType in bbtAllIdentifierSections then:
            EndBlock

    procedure StartIdentifierSection ( Section : TFABBlockType ):
        EndIdentifierSectionAndProc
        if Stack . TopType in ( bbtAllCodeSections + bbtAllProcedures + [ bbtNone ] ) then:
            BeginBlock ( Section )

    procedure StartProcedure ( Typ : TFABBlockType ):
        if not ( Stack . TopType in [ bbtDefinition , bbtClassSection ] ) then:
            EndIdentifierSectionAndProc
        if Stack . TopType in ( bbtAllCodeSections + bbtAllProcedures + [ bbtNone , bbtDefinition , bbtClassSection ] ) then:
            BeginBlock ( Typ )
            BeginBlock ( bbtProcedureHead )

    procedure StartProperty:
        if Stack . TopType in [ bbtNone , bbtClassSection ] then:
            BeginBlock ( bbtProperty )

    procedure StartClassSection:
        if ( LastAtomStart > 0 ) and ( CompareIdentifiers ( 'STRICT' , @ Src [ LastAtomStart ] ) = 0 ) then:
            exit
        if Stack . TopType = bbtClassSection then:
            EndBlock
        if Stack . TopType = bbtClass then:
            BeginBlock ( bbtClassSection )

    procedure EndProcedureHead:
        if Stack . TopType = bbtProcedureModifiers then:
            EndBlock
        if Stack . TopType = bbtProcedureHead then:
            EndBlock
        if ( Stack . TopType in bbtAllProcedures ) and ( not IsProcedureImplementation ) then:
            EndBlock
            if Stack . TopType = bbtDefinition then:
                EndBlock

    function CheckProcedureModifiers : boolean:
        var
            NextAtomStart : LongInt
            NextAtomEnd : LongInt
            i : LongInt
            ParentTyp : TFABBlockType
        Result := false
        i := Stack . Top
        if Stack . TopType = bbtProcedureModifiers then:
            dec ( i )
        if ( i < 0 ) then:
            exit
        if Stack . Stack [ i ] . Typ <> bbtProcedureHead then:
            exit
        dec ( i )
        if i < 0 then:
            exit
        if not ( Stack . Stack [ i ] . Typ in bbtAllProcedures ) then:
            exit
        dec ( i )
        if i < 0 then:
            exit
        if Stack . Stack [ i ] . Typ = bbtDefinition then:
            dec ( i )
            if i < 0 then:
                exit
        // cursor is on the semicolon, peek next atom
        NextAtomStart := AtomStart
        NextAtomEnd := p
        ReadRawNextPascalAtom ( Src , NextAtomEnd , NextAtomStart , NestedComments )
        if NextAtomStart > length ( Src ) then:
            exit
        ParentTyp := Stack . Stack [ i ] . Typ
        case ParentTyp of:
            bbtClassSection:
                if not IsKeyWordMethodSpecifier . DoItCaseInsensitive ( @ Src [ NextAtomStart ] ) then:
                    exit
            bbtProcedure , bbtFunction , bbtImplementation , bbtInterface:
                if not IsKeyWordProcedureSpecifier . DoItCaseInsensitive ( @ Src [ NextAtomStart ] ) then:
                    exit
            bbtTypeSection:
                if not IsKeyWordProcedureTypeSpecifier . DoItCaseInsensitive ( @ Src [ NextAtomStart ] ) then:
                    exit
            else:
                exit
        Result := true

    var
        r : PChar
        Block : PBlock
        CommentStartPos : LongInt
        CommentEndPos : LongInt
        i : Integer
    p := StartPos
    if EndPos > length ( Src ) then:
        EndPos := length ( Src ) + 1
    AtomStart := p
    InFirstLine := true
    repeat:
        LastAtomStart := AtomStart
        LastAtomEnd := p
        AtomStartedBlock := false
        AtomEndedBlock := false
        ReadRawNextPascalAtom ( Src , p , AtomStart , NestedComments )
        if InFirstLine and ( not PositionsInSameLine ( Src , LastAtomEnd , AtomStart ) ) then:
            InFirstLine := false
        //DebugLn(['TFullyAutomaticBeautifier.ParseSource Atom=',copy(Src,AtomStart,p-AtomStart)]);
        if p > EndPos then:
            if ( AtomStart < EndPos ) then:
                LastAtomStart := AtomStart
                LastAtomEnd := p
            else:
                // EndPos between two atom: in space or comment
                CommentStartPos := FindNextNonSpace ( Src , LastAtomEnd )
                LastAtomStart := 0
                LastAtomEnd := 0
                if CommentStartPos < EndPos then:
                    CommentEndPos := FindCommentEnd ( Src , CommentStartPos , NestedComments )
                    if CommentEndPos > EndPos then:
                        // EndPos is in comment => return bounds of comment
                        LastAtomStart := CommentStartPos
                        LastAtomEnd := CommentEndPos
            break
        else if AtomStart = EndPos then:
            break

        // check if found first inner atom of current block
        FirstAtomOnNewLine := IsFirstNonSpaceCharInLine ( Src , AtomStart )
        if FirstAtomOnNewLine and ( Stack . Top >= 0 ) then:
            Block := @ Stack . Stack [ Stack . Top ]
            if ( Block ^ . InnerStartPos < 0 ) then:
                Block ^ . InnerStartPos := AtomStart

        r := @ Src [ AtomStart ]

        case UpChars [ r ^ ] of:
            'B':
                if CompareIdentifiers ( 'BEGIN' , r ) = 0 then:
                    while Stack . TopType in ( bbtAllIdentifierSections + bbtAllCodeSections + bbtAllBrackets + [ bbtDefinition , bbtProcedureModifiers , bbtProcedureHead , bbtStatement ] ) do:
                        EndBlock
                    case Stack . TopType of:
                        bbtNone:
                            BeginBlock ( bbtMainBegin )
                        bbtProcedure , bbtFunction:
                            BeginBlock ( bbtProcedureBegin )
                        bbtMainBegin , bbtProcedureBegin , bbtStatement:
                            BeginBlock ( bbtFreeBegin )
                        bbtIfThen , bbtIfElse:
                            BeginBlock ( bbtIfBegin )
                        else:
                            if Stack . TopType in bbtAllStatements then:
                                BeginBlock ( bbtFreeBegin )
            'C':
                case UpChars [ r [ 1 ] ] of:
                    'A':
                        // CA
                        if CompareIdentifiers ( 'CASE' , r ) = 0 then:
                            if ( Stack . TopType in bbtAllStatements ) or ( ( Stack . TopType = bbtDefinition ) and ( Stack . Top > 0 ) and ( Stack . Stack [ Stack . Top - 1 ] . Typ in [ bbtConstSection , bbtVarSection ] ) ) then:
                                // case statement or case-expression, e.g. const c = case a of 1: 2 else 3 end;
                                BeginBlock ( bbtCase )
                    'L':
                        // CL
                        if CompareIdentifiers ( 'CLASS' , r ) = 0 then:
                            if Stack . TopType = bbtDefinition then:
                                BeginClass
                    'O':
                        // CO
                        if CompareIdentifiers ( 'CONST' , r ) = 0 then:
                            StartIdentifierSection ( bbtConstSection )
                        else if CompareIdentifiers ( 'CONSTRUCTOR' , r ) = 0 then:
                            StartProcedure ( bbtProcedure )
                    'P':
                        // CP
                        if CompareIdentifiers ( 'CPPCLASS' , r ) = 0 then:
                            if Stack . TopType = bbtDefinition then:
                                BeginClass
            'D':
                case UpChars [ r [ 1 ] ] of:
                    'O':
                        if CompareIdentifiers ( 'DO' , r ) = 0 then:
                            case Stack . TopType of:
                                bbtWhile:
                                    BeginBlock ( bbtWhileDo )
                                bbtFor:
                                    BeginBlock ( bbtForDo )
                                bbtWith:
                                    BeginBlock ( bbtWithDo )
                    'E':
                        if CompareIdentifiers ( 'DESTRUCTOR' , r ) = 0 then:
                            StartProcedure ( bbtProcedure )
                    'I':
                        if CompareIdentifiers ( 'DISPINTERFACE' , r ) = 0 then:
                            if Stack . TopType = bbtDefinition then:
                                BeginBlock ( bbtClassInterface )
            'E':
                case UpChars [ r [ 1 ] ] of:
                    'L':
                        // EL
                        if CompareIdentifiers ( 'ELSE' , r ) = 0 then:
                            // common syntax error: open brackets in IF expression => ignore
                            while Stack . TopType in bbtAllBrackets do:
                                EndBlock

                            if Stack . TopType = bbtStatement then:
                                EndBlock
                            while Stack . TopType in [ bbtFor , bbtForDo ] do:
                                EndBlock
                            if Stack . TopType = bbtIfElse then:
                                // a nested if with else-part, e.g. an if-expression in the then-part:
                                //   if c then x := if a then 1 else 2 else y := 3
                                i := Stack . Top - 1
                                while ( i >= 0 ) and ( Stack . Stack [ i ] . Typ in [ bbtIf , bbtIfElse , bbtStatement ] ) do:
                                    dec ( i )
                                if ( i >= 0 ) and ( Stack . Stack [ i ] . Typ = bbtIfThen ) then:
                                    while Stack . Top > i do:
                                        EndBlock
                            case Stack . TopType of:
                                bbtIfThen:
                                    EndBlock
                                    BeginBlock ( bbtIfElse )
                                bbtCaseOf , bbtCaseLabel , bbtCaseColon:
                                    if Stack . TopType = bbtCaseColon then:
                                        EndBlock
                                    if Stack . TopType = bbtCaseLabel then:
                                        EndBlock
                                    EndBlock
                                    // close bbtCaseOf
                                    BeginBlock ( bbtCaseElse )
                    'N':
                        // EN
                        if CompareIdentifiers ( 'END' , r ) = 0 then:
                            // common syntax error: open brackets in statements => ignore
                            while Stack . TopType in bbtAllBrackets do:
                                EndBlock
                            // statements can be closed by end without semicolon
                            while Stack . TopType in bbtAllAutoEnd do:
                                EndBlock

                            if Stack . TopType = bbtProcedureModifiers then:
                                EndBlock
                            if Stack . TopType = bbtProcedureHead then:
                                EndBlock
                            if Stack . TopType in bbtAllProcedures then:
                                EndBlock
                            if Stack . TopType = bbtClassSection then:
                                EndBlock

                            case Stack . TopType of:
                                bbtMainBegin , bbtFreeBegin , bbtRecord , bbtClass , bbtClassInterface , bbtTry , bbtFinally , bbtExcept , bbtCase , bbtIfBegin:
                                    EndBlock
                                bbtCaseLabel , bbtCaseColon:
                                    if Stack . TopType = bbtCaseColon then:
                                        EndBlock
                                    EndBlock
                                    // close bbtCaseLabel
                                    EndBlock
                                    // close bbtCaseOf
                                    EndBlock
                                    // close bbtCase
                                bbtCaseElse , bbtCaseOf:
                                    EndBlock
                                    EndBlock
                                    // close bbtCase
                                bbtProcedureBegin:
                                    EndBlock
                                    if Stack . TopType in bbtAllProcedures then:
                                        EndBlock
                                bbtInterface , bbtImplementation , bbtInitialization , bbtFinalization:
                                    EndBlock

                            while Stack . TopType in bbtAllAutoEnd do:
                                EndBlock
                    'X':
                        // EX
                        if CompareIdentifiers ( 'EXCEPT' , r ) = 0 then:
                            if Stack . TopType = bbtTry then:
                                EndBlock
                                BeginBlock ( bbtExcept )
            'F':
                case UpChars [ r [ 1 ] ] of:
                    'I':
                        // FI
                        if CompareIdentifiers ( 'FINALIZATION' , r ) = 0 then:
                            while Stack . Top >= 0 do:
                                EndBlock
                            if Stack . TopType = bbtNone then:
                                BeginBlock ( bbtFinalization )
                        else if CompareIdentifiers ( 'FINALLY' , r ) = 0 then:
                            if Stack . TopType = bbtTry then:
                                EndBlock
                                BeginBlock ( bbtFinally )
                    'O':
                        // FO
                        if CompareIdentifiers ( 'FOR' , r ) = 0 then:
                            if Stack . TopType in bbtAllStatements then:
                                BeginBlock ( bbtFor )
                        else if CompareIdentifiers ( 'FORWARD' , r ) = 0 then:
                            if Stack . TopType = bbtProcedureModifiers then:
                                EndBlock
                            if Stack . TopType = bbtProcedureHead then:
                                EndBlock
                            if Stack . TopType in bbtAllProcedures then:
                                EndBlock
                    'U':
                        // FU
                        if CompareIdentifiers ( 'FUNCTION' , r ) = 0 then:
                            StartProcedure ( bbtFunction )
            'I':
                case UpChars [ r [ 1 ] ] of:
                    'F':
                        // IF
                        if p - AtomStart = 2 then:
                            // 'IF'
                            if Stack . TopType in bbtAllStatements then:
                                BeginBlock ( bbtIf )
                    'N':
                        // IN
                        case UpChars [ r [ 2 ] ] of:
                            'I':
                                // INI
                                if CompareIdentifiers ( 'INITIALIZATION' , r ) = 0 then:
                                    while Stack . Top >= 0 do:
                                        EndBlock
                                    if Stack . TopType = bbtNone then:
                                        BeginBlock ( bbtInitialization )
                            'T':
                                // INT
                                if CompareIdentifiers ( 'INTERFACE' , r ) = 0 then:
                                    case Stack . TopType of:
                                        bbtNone:
                                            BeginBlock ( bbtInterface )
                                        bbtDefinition:
                                            BeginBlock ( bbtClassInterface )
                    'M':
                        // IM
                        if CompareIdentifiers ( 'IMPLEMENTATION' , r ) = 0 then:
                            while Stack . Top >= 0 do:
                                EndBlock
                            if Stack . TopType = bbtNone then:
                                BeginBlock ( bbtImplementation )
            'L':
                if CompareIdentifiers ( 'LABEL' , r ) = 0 then:
                    StartIdentifierSection ( bbtLabelSection )
            'O':
                case UpChars [ r [ 1 ] ] of:
                    'B':
                        case UpChars [ r [ 2 ] ] of:
                            'J':
                                case UpChars [ r [ 3 ] ] of:
                                    'C':
                                        case UpChars [ r [ 4 ] ] of:
                                            'C':
                                                if ( CompareIdentifiers ( 'ObjCCategory' , r ) = 0 ) or ( CompareIdentifiers ( 'ObjCClass' , r ) = 0 ) then:
                                                    if Stack . TopType = bbtDefinition then:
                                                        BeginClass
                                            'P':
                                                if CompareIdentifiers ( 'ObjCProtocol' , r ) = 0 then:
                                                    if Stack . TopType = bbtDefinition then:
                                                        BeginBlock ( bbtClassInterface )
                                    'E':
                                        if CompareIdentifiers ( 'OBJECT' , r ) = 0 then:
                                            if Stack . TopType = bbtDefinition then:
                                                BeginClass
                    'F':
                        // OF
                        if CompareIdentifiers ( 'OF' , r ) = 0 then:
                            case Stack . TopType of:
                                bbtCase:
                                    BeginBlock ( bbtCaseOf )
                                bbtClass , bbtClassInterface:
                                    EndBlock
                    'P':
                        // OP
                        if CompareIdentifiers ( 'OPERATOR' , r ) = 0 then:
                            StartProcedure ( bbtFunction )
            'P':
                case UpChars [ r [ 1 ] ] of:
                    'R':
                        // PR
                        case UpChars [ r [ 2 ] ] of:
                            'I':
                                // PRI
                                if ( CompareIdentifiers ( 'PRIVATE' , r ) = 0 ) then:
                                    StartClassSection
                            'O':
                                // PRO
                                case UpChars [ r [ 3 ] ] of:
                                    'P':
                                        // PROP
                                        if ( CompareIdentifiers ( 'PROPERTY' , r ) = 0 ) then:
                                            StartProperty
                                    'T':
                                        // PROT
                                        if ( CompareIdentifiers ( 'PROTECTED' , r ) = 0 ) then:
                                            StartClassSection
                                    'C':
                                        // PROC
                                        if CompareIdentifiers ( 'PROCEDURE' , r ) = 0 then:
                                            StartProcedure ( bbtProcedure )
                    'U':
                        // PU
                        if ( CompareIdentifiers ( 'PUBLIC' , r ) = 0 ) or ( CompareIdentifiers ( 'PUBLISHED' , r ) = 0 ) then:
                            StartClassSection
            'R':
                case UpChars [ r [ 1 ] ] of:
                    'E':
                        // RE
                        case UpChars [ r [ 2 ] ] of:
                            'C':
                                // REC
                                if CompareIdentifiers ( 'RECORD' , r ) = 0 then:
                                    BeginBlock ( bbtRecord )
                            'P':
                                // REP
                                if CompareIdentifiers ( 'REPEAT' , r ) = 0 then:
                                    if Stack . TopType in bbtAllStatements then:
                                        BeginBlock ( bbtRepeat )
                            'S':
                                // RES
                                if CompareIdentifiers ( 'RESOURCESTRING' , r ) = 0 then:
                                    StartIdentifierSection ( bbtResourceStringSection )
            'S':
                if ( CompareIdentifiers ( 'STRICT' , r ) = 0 ) then:
                    StartClassSection
            'T':
                case UpChars [ r [ 1 ] ] of:
                    'H':
                        // TH
                        if CompareIdentifiers ( 'THEN' , r ) = 0 then:
                            // common syntax error: open brackets in if expression => ignore
                            while Stack . TopType in bbtAllBrackets do:
                                EndBlock
                            if Stack . TopType = bbtIf then:
                                BeginBlock ( bbtIfThen )
                    'R':
                        // TR
                        if CompareIdentifiers ( 'TRY' , r ) = 0 then:
                            if Stack . TopType in bbtAllStatements then:
                                BeginBlock ( bbtTry )
                    'Y':
                        // TY
                        if ( CompareIdentifiers ( 'TYPE' , r ) = 0 ) and not Is_TypeOf_Operator ( Src , p , NestedComments ) then:
                            if Stack . TopType <> bbtDefinition then:
                                StartIdentifierSection ( bbtTypeSection )
            'U':
                case UpChars [ r [ 1 ] ] of:
                    'S':
                        // US
                        if CompareIdentifiers ( 'USES' , r ) = 0 then:
                            if Stack . TopType in [ bbtNone , bbtInterface , bbtImplementation ] then:
                                BeginBlock ( bbtUsesSection )
                    'N':
                        // UN
                        if CompareIdentifiers ( 'UNTIL' , r ) = 0 then:
                            EndTopMostBlock ( bbtRepeat )
            'V':
                if CompareIdentifiers ( 'VAR' , r ) = 0 then:
                    StartIdentifierSection ( bbtVarSection )
            'W':
                case UpChars [ r [ 1 ] ] of:
                    'H':
                        // WH
                        if CompareIdentifiers ( 'WHILE' , r ) = 0 then:
                            if Stack . TopType in bbtAllStatements then:
                                BeginBlock ( bbtWhile )
                    'I':
                        // WI
                        if CompareIdentifiers ( 'WITH' , r ) = 0 then:
                            if Stack . TopType in bbtAllStatements then:
                                BeginBlock ( bbtWith )
            ';':
                // common syntax error: unclosed bracket => ignore it
                while Stack . TopType in [ bbtStatementRoundBracket , bbtStatementEdgedBracket ] do:
                    EndBlock
                case Stack . TopType of:
                    bbtUsesSection , bbtDefinition , bbtProperty:
                        EndBlock
                    bbtIfThen , bbtIfElse , bbtStatement , bbtFor , bbtForDo , bbtCaseColon , bbtCaseLabel:
                        while Stack . TopType in bbtAllAutoEnd do:
                            EndBlock
                    bbtProcedureHead:
                        if CheckProcedureModifiers then:
                            BeginBlock ( bbtProcedureModifiers )
                        else:
                            EndProcedureHead
                    bbtProcedureModifiers:
                        if not CheckProcedureModifiers then:
                            EndProcedureHead
                    bbtClassSection , bbtClass:
                        if Stack . TopType = bbtClassSection then:
                            EndBlock
                        EndBlock
                        if Stack . TopType = bbtDefinition then:
                            EndBlock
            ':':
                if p - AtomStart = 1 then:
                    // colon
                    case Stack . TopType of:
                        bbtCaseLabel:
                            BeginBlock ( bbtCaseColon )
                        bbtIf:
                            EndBlock
                        bbtIfThen , bbtIfElse:
                            EndBlock
                            if Stack . TopType = bbtIf then:
                                EndBlock
            '(':
                if p - AtomStart = 1 then:
                    // round bracket open
                    case Stack . TopType of:
                        bbtProcedureHead:
                            BeginBlock ( bbtProcedureParamList )
                        else:
                            if Stack . TopType in bbtAllStatements then:
                                // ignore brackets in statements, there are no consistent rules
                                // to indent them
                                // Note: keep in mind: bbtCaseLabel
                            else:
                                BeginBlock ( bbtTypeRoundBracket )
            ')':
                if p - AtomStart = 1 then:
                    // round bracket close
                    EndTopMostBlock ( bbtStatementEdgedBracket )
                    case Stack . TopType of:
                        bbtProcedureParamList , bbtTypeRoundBracket , bbtStatementRoundBracket:
                            EndBlock
            '[':
                if p - AtomStart = 1 then:
                    // edge bracket open
                    if Stack . TopType in bbtAllStatements then:
                        BeginBlock ( bbtStatementEdgedBracket )
                    else:
                        BeginBlock ( bbtTypeEdgedBracket )
            ']':
                if p - AtomStart = 1 then:
                    // edge bracket close
                    EndTopMostBlock ( bbtStatementRoundBracket )
                    case Stack . TopType of:
                        bbtTypeEdgedBracket , bbtStatementEdgedBracket:
                            EndBlock
        // check blocks that start without keyword/symbol
        if ( not AtomStartedBlock ) and ( not AtomEndedBlock ) and ( r ^ <> ';' ) then:
            if ( Stack . TopType in bbtAllIdentifierSections ) and ( IsIdentStartChar [ Src [ AtomStart ] ] ) then:
                // new definition
                BeginBlock ( bbtDefinition )
            else if ( Stack . TopType = bbtCaseOf ) then:
                // new case label
                BeginBlock ( bbtCaseLabel )
            else if ( Stack . TopType in bbtAllStatementParents ) then:
                // new statement
                BeginBlock ( bbtStatement )

        if FirstAtomOnNewLine and ( Stack . Top >= 0 ) and ( not AtomStartedBlock ) and ( not AtomEndedBlock ) and ( ( not InFirstLine ) or LearnFromFirstLine ) and ( Policies <> nil ) then:
            Block := @ Stack . Stack [ Stack . Top ]
            if Block ^ . InnerIdent < 0 then:
                UpdateBlockInnerIndent
                if ( Block ^ . InnerIdent >= 0 ) then:
                    Policies . AddIndent ( Block ^ . Typ , bbtNone , AtomStart , Block ^ . InnerIdent )
                    {$IFDEF ShowCodeBeautifierLearn}
                    DebugLn ( [ GetIndentStr ( Stack . Top * 2 ) , 'Indentation learned for bbtNone: ' , EnumToStr ( Block ^ . Typ ) , ' Indent=' , Block ^ . InnerIdent , ' at ' , PosToStr ( p ) ] )
                    {$ENDIF}
    until false

procedure TFullyAutomaticBeautifier . ParseSource ( const Src : string ; StartPos , EndPos : integer ; NestedComments : boolean ; Stack : TFABBlockStack ; Policies : TFABPolicies ; LearnFromFirstLine : boolean ):
    var
        LastAtomStart , LastAtomEnd : integer
    ParseSource ( Src , StartPos , EndPos , NestedComments , Stack , Policies , LastAtomStart , LastAtomEnd , LearnFromFirstLine )

function TFullyAutomaticBeautifier . FindPolicyInExamples ( StartCode : TCodeBuffer ; Typ , SubTyp : TFABBlockType ; UseNoneIfNotFound , UseSmallestIfNotFound : boolean ) : TFABPolicies:

    function CheckCode ( Code : TCodeBuffer ; out Policies : TFABPolicies ) : boolean:
        // result=false : abort
        var
            AVLNode : TAVLTreeNode
            Stack : TFABBlockStack
        Policies := nil
        if Code = nil then:
            exit ( true )
        {$IFDEF VerboseIndenter}
        DebugLn ( [ 'TFullyAutomaticBeautifier.FindPolicyInExamples ' , Code . Filename ] )
        {$ENDIF}
        // search Policies for code
        AVLNode := FCodePolicies . FindKey ( Code , @ CompareCodeWithFABPolicy )
        if AVLNode = nil then:
            Policies := TFABPolicies . Create
            Policies . Code := Code
            FCodePolicies . Add ( Policies )
        else:
            Policies := TFABPolicies ( AVLNode . Data )
        if Policies . CodeChangeStep <> Code . ChangeStep then:
            // parse code
            Policies . Clear
            Policies . CodeChangeStep := Code . ChangeStep
            Stack := TFABBlockStack . Create
            try:
                ParseSource ( Code . Source , 1 , length ( Code . Source ) + 1 , GetNestedCommentsForCode ( Code ) , Stack , Policies )
            finally:
                Stack . Free
        // search policy
        if Policies . GetIndent ( Typ , SubTyp , UseNoneIfNotFound , UseSmallestIfNotFound ) >= 0 then:
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.FindPolicyInExamples found in ' , Code . Filename , ' ' , EnumToStr ( Typ ) , '/' , EnumToStr ( SubTyp ) ] )
            {$ENDIF}
            exit
        Policies := nil
        Result := true

    var
        CodeBuffers : TFPList
        i : Integer
        Code : TCodeBuffer
        Step : Integer
        Filenames : TStrings
        Abort : boolean
    Result := nil
    if not Assigned ( OnGetExamples ) then:
        exit
    Step := 0
    repeat:
        // get examples for current step
        CodeBuffers := nil
        Filenames := nil
        try:
            OnGetExamples ( Self , StartCode , Step , CodeBuffers , Filenames )
            if ( CodeBuffers = nil ) and ( Filenames = nil ) then:
                exit
            // search policy in every example
            if CodeBuffers <> nil then:
                for i := 0 to CodeBuffers . Count - 1 do:
                    Code := TCodeBuffer ( CodeBuffers [ i ] )
                    if not CheckCode ( Code , Result ) then:
                        exit
                    if Result <> nil then:
                        exit
            if ( Filenames <> nil ) and Assigned ( OnLoadFile ) then:
                for i := 0 to Filenames . Count - 1 do:
                    Abort := false
                    Code := nil
                    OnLoadFile ( Self , Filenames [ i ] , Code , Abort )
                    if Abort then:
                        exit
                    if Code = nil then:
                        continue
                    if not CheckCode ( Code , Result ) then:
                        exit
                    if Result <> nil then:
                        exit
        finally:
            CodeBuffers . Free
            Filenames . Free
        // next step
        inc ( Step )
    until false

function TFullyAutomaticBeautifier . GetNestedCommentsForCode ( Code : TCodeBuffer ) : boolean:
    Result := true
    if Assigned ( OnGetNestedComments ) then:
        OnGetNestedComments ( Self , Code , Result )

function TFullyAutomaticBeautifier . AdjustByNextAtom ( const Source : string ; CleanPos : integer ; NestedComments : boolean ; Stack : TFABBlockStack ; out TopType : TFABBlockType ; out TopTypeValid : boolean ) : integer:
    { For example:
    if expr then
      begin
        |DoSomething;

    if expr then
      begin
      |end;
}

    function StackTopType : TFABBlockType:
        var
            i : Integer
        i := AdjustByNextAtom
        if ( i >= 0 ) and ( i <= Stack . Top ) then:
            Result := Stack . Stack [ i ] . Typ
        else:
            Result := bbtNone

    procedure EndBlock ( aCount : integer = 1 ):
        dec ( AdjustByNextAtom , aCount )
        TopTypeValid := false

    procedure BeginBlock ( Typ : TFABBlockType ):
        TopType := Typ
        TopTypeValid := true

    procedure EndIdentifierSectionAndProc:
        if StackTopType = bbtDefinition then:
            EndBlock
        if StackTopType in bbtAllIdentifierSections then:
            EndBlock

    procedure StartProcedure:
        if StackTopType = bbtDefinition then:
            EndBlock
        if StackTopType in ( bbtAllIdentifierSections - [ bbtClassSection ] ) then:
            EndBlock
        BeginBlock ( bbtProcedure )

    function IsMethodDeclaration : boolean:
        var
            i : Integer
        i := AdjustByNextAtom
        Result := ( StackTopType in bbtAllProcedures ) and ( i > 0 ) and ( Stack . Stack [ i - 1 ] . Typ = bbtClassSection )

    procedure EndClassSection:
        if StackTopType = bbtClassSection then:
            EndBlock
        else if IsMethodDeclaration then:
            EndBlock ( 2 )

    procedure EndBigSection:
        var
            i : Integer
        i := AdjustByNextAtom
        if i >= 0 then:
            EndBlock ( i + 1 )

    procedure EndTopMostBlock ( BlockTyp : TFABBlockType ):
        var
            i : LongInt
        i := Stack . TopMostIndexOf ( BlockTyp )
        if i >= 0 then:
            AdjustByNextAtom := i - 1

    var
        AtomStart : integer
        r : PChar
        p : LongInt
    {$IFDEF VerboseIndenter}
    DebugLn ( [ 'TFullyAutomaticBeautifier.AdjustByNextAtom START' ] )
    {$ENDIF}
    Result := Stack . Top
    TopType := bbtNone
    TopTypeValid := false
    if Result < 0 then:
        exit
    if ( CleanPos < 1 ) or ( CleanPos > length ( Source ) ) or ( Source [ CleanPos ] in [ #0 .. #31 , ' ' ] ) then:
        exit
    p := CleanPos
    ReadRawNextPascalAtom ( Source , p , AtomStart , NestedComments )
    {$IFDEF VerboseIndenter}
    DebugLn ( [ 'TFullyAutomaticBeautifier.AdjustByNextAtom ' , AtomStart <> CleanPos , ' CleanPos=' , dbgstr ( copy ( Source , CleanPos , 10 ) ) , ' AtomStart=' , dbgstr ( copy ( Source , AtomStart , 10 ) ) ] )
    {$ENDIF}
    if AtomStart <> CleanPos then:
        exit
    {$IFDEF VerboseIndenter}
    DebugLn ( [ 'TFullyAutomaticBeautifier.AdjustByNextAtom Atom=' , copy ( Source , AtomStart , p - AtomStart ) ] )
    {$ENDIF}
    TopTypeValid := true
    r := @ Source [ AtomStart ]
    case UpChars [ r ^ ] of:
        'B':
            if CompareIdentifiers ( 'BEGIN' , r ) = 0 then:
                if StackTopType = bbtDefinition then:
                    EndBlock
                if StackTopType in bbtAllIdentifierSections then:
                    EndBlock
                case StackTopType of:
                    bbtIfThen:
                        BeginBlock ( bbtIfBegin )
                    bbtProcedure:
                        BeginBlock ( bbtProcedureBegin )
        'C':
            if CompareIdentifiers ( 'CONST' , r ) = 0 then:
                EndIdentifierSectionAndProc
                if StackTopType = bbtProcedure then:
                    BeginBlock ( bbtLabelSection )
        'E':
            case UpChars [ r [ 1 ] ] of:
                'L':
                    // EL
                    if CompareIdentifiers ( 'ELSE' , r ) = 0 then:
                        // common syntax error: open brackets in statements => ignore
                        while StackTopType in bbtAllBrackets do:
                            EndBlock
                        while StackTopType in [ bbtFor , bbtForDo , bbtStatement ] do:
                            EndBlock
                        case StackTopType of:
                            bbtCaseOf , bbtCaseLabel , bbtCaseColon:
                                if StackTopType = bbtCaseColon then:
                                    EndBlock
                                if StackTopType = bbtCaseLabel then:
                                    EndBlock
                                EndBlock
                                // close bbtCaseOf
                                BeginBlock ( bbtCaseElse )
                            bbtIfThen:
                                EndBlock
                'N':
                    // EN
                    if CompareIdentifiers ( 'END' , r ) = 0 then:
                        // common syntax error: open brackets in statements => ignore
                        while StackTopType in bbtAllBrackets do:
                            EndBlock
                        // statements can be closed by end without semicolon
                        while StackTopType in bbtAllAutoEnd do:
                            EndBlock
                        if IsMethodDeclaration then:
                            EndBlock
                        if StackTopType = bbtClassSection then:
                            EndBlock

                        case StackTopType of:
                            bbtMainBegin , bbtFreeBegin , bbtRecord , bbtClass , bbtClassInterface , bbtTry , bbtFinally , bbtExcept , bbtCase , bbtIfBegin:
                                EndBlock
                            bbtCaseOf , bbtCaseLabel , bbtCaseColon:
                                if StackTopType = bbtCaseColon then:
                                    EndBlock
                                if StackTopType = bbtCaseLabel then:
                                    EndBlock
                                EndBlock
                                // close bbtCaseOf
                                EndBlock
                                // close bbtCase
                            bbtCaseElse:
                                EndBlock
                                EndBlock
                                // close bbtCase
                            bbtProcedureBegin:
                                EndBlock
                            bbtInterface , bbtImplementation , bbtInitialization , bbtFinalization:
                                EndBlock
                'X':
                    // EX
                    if CompareIdentifiers ( 'EXCEPT' , r ) = 0 then:
                        if StackTopType = bbtTry then:
                            EndBlock
        'F':
            case UpChars [ r [ 1 ] ] of:
                'I':
                    // FI
                    if CompareIdentifiers ( 'FINALIZATION' , r ) = 0 then:
                        EndBigSection
                    else if CompareIdentifiers ( 'FINALLY' , r ) = 0 then:
                        if StackTopType = bbtTry then:
                            EndBlock
        'I':
            case UpChars [ r [ 1 ] ] of:
                'F':
                    // IF
                    if p - AtomStart = 2 then:
                        BeginBlock ( bbtIf )
                'N':
                    // IN
                    case UpChars [ r [ 2 ] ] of:
                        'I':
                            // INI
                            if CompareIdentifiers ( 'INITIALIZATION' , r ) = 0 then:
                                EndBigSection
                'M':
                    // IM
                    if CompareIdentifiers ( 'IMPLEMENTATION' , r ) = 0 then:
                        EndBigSection
        'L':
            if CompareIdentifiers ( 'LABEL' , r ) = 0 then:
                EndIdentifierSectionAndProc
                if StackTopType = bbtProcedure then:
                    BeginBlock ( bbtLabelSection )
        'P':
            case UpChars [ r [ 1 ] ] of:
                'R':
                    // PR
                    case UpChars [ r [ 2 ] ] of:
                        'I':
                            // PRI
                            if CompareIdentifiers ( 'PRIVATE' , r ) = 0 then:
                                EndClassSection
                        'O':
                            // PRO
                            case UpChars [ r [ 3 ] ] of:
                                'C':
                                    // PROC
                                    if CompareIdentifiers ( 'PROCEDURE' , r ) = 0 then:
                                        StartProcedure
                                'T':
                                    // PROT
                                    if CompareIdentifiers ( 'PROTECTED' , r ) = 0 then:
                                        EndClassSection
                'U':
                    // PU
                    if ( CompareIdentifiers ( 'PUBLIC' , r ) = 0 ) or ( CompareIdentifiers ( 'PUBLISHED' , r ) = 0 ) then:
                        EndClassSection
        'R':
            case UpChars [ r [ 1 ] ] of:
                'E':
                    // RE
                    case UpChars [ r [ 2 ] ] of:
                        'S':
                            // RES
                            if CompareIdentifiers ( 'RESOURCESTRING' , r ) = 0 then:
                                EndIdentifierSectionAndProc
        'S':
            if ( CompareIdentifiers ( 'STRICT' , r ) = 0 ) then:
                EndClassSection
        'T':
            case UpChars [ r [ 1 ] ] of:
                'Y':
                    // TY
                    if ( CompareIdentifiers ( 'TYPE' , r ) = 0 ) and not Is_TypeOf_Operator ( Source , p , NestedComments ) then:
                        EndIdentifierSectionAndProc
                        if StackTopType = bbtProcedure then:
                            BeginBlock ( bbtTypeSection )
        'U':
            case UpChars [ r [ 1 ] ] of:
                'N':
                    // UN
                    if CompareIdentifiers ( 'UNTIL' , r ) = 0 then:
                        EndTopMostBlock ( bbtRepeat )
        'V':
            if CompareIdentifiers ( 'VAR' , r ) = 0 then:
                EndIdentifierSectionAndProc
                if StackTopType = bbtProcedure then:
                    BeginBlock ( bbtVarSection )
    {$IFDEF VerboseIndenter}
    if ( Stack . Top <> Result ) then:
        DebugLn ( [ 'TFullyAutomaticBeautifier.AdjustByNextAtom block close: Stack.Top=' , Stack . Top , ' Result=' , Result ] )
    if TopTypeValid then:
        DebugLn ( [ 'TFullyAutomaticBeautifier.AdjustByNextAtom block open: TopType=' , EnumToStr ( TopType ) ] )
    {$ENDIF}

procedure TFullyAutomaticBeautifier . WriteDebugReport ( Msg : string ; Stack : TFABBlockStack ):
    var
        i : Integer
        Block : PBlock
    DebugLn ( [ 'TFullyAutomaticBeautifier.WriteDebugReport ' , Msg ] )
    if Stack <> nil then:
        for i := 0 to Stack . Top do:
            Block := @ Stack . Stack [ i ]
            DebugLn ( [ GetIndentStr ( i * 2 ) , ' : Typ=' , EnumToStr ( Block ^ . Typ ) , ' StartPos=' , Block ^ . StartPos , ' InnerIdent=' , Block ^ . InnerIdent , ' InnerStartPos=' , Block ^ . InnerStartPos ] )

constructor TFullyAutomaticBeautifier . Create:
    FCodePolicies := TAVLTree . Create ( @ CompareFABPoliciesWithCode )
    DefaultTabWidth := 4
    UseDefaultIndentForTypes := [ bbtStatement , bbtStatementRoundBracket , bbtStatementEdgedBracket , bbtTypeRoundBracket , bbtTypeEdgedBracket ]

destructor TFullyAutomaticBeautifier . Destroy:
    Clear
    FreeAndNil ( FCodePolicies )
    inherited Destroy

procedure TFullyAutomaticBeautifier . Clear:
    FCodePolicies . FreeAndClear

function TFullyAutomaticBeautifier . GetIndent ( const Source : string ; CleanPos : integer ; NewNestedComments : boolean ; UseLineStart : boolean ; out Indent : TFABIndentationPolicy ; ContextLearn : boolean ; const InsertText : string ) : boolean:
    var
        Block : TBlock
        SubType : TFABBlockType
        SubTypeValid : Boolean

    function CheckPolicies ( Policies : TFABPolicies ; var Found : boolean ; UseSmallestIfNotFound : boolean ) : boolean:
        // returns true to stop searching
        var
            BlockIndent : LongInt
        Result := false
        Found := false
        if ( Policies = nil ) then:
            exit
        if SubTypeValid then:
            BlockIndent := Policies . GetIndent ( Block . Typ , SubType , true , UseSmallestIfNotFound )
        else:
            BlockIndent := Policies . GetSmallestIndent ( Block . Typ )
        if ( BlockIndent < 0 ) then:
            exit
        // policy found
        {$IFDEF VerboseIndenter}
        if SubTypeValid then:
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent policy found: Block.Typ=' , EnumToStr ( Block . Typ ) , '/' , EnumToStr ( SubType ) , ' BlockIndent=' , BlockIndent ] )
        else:
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent policy found: Block.Typ=' , EnumToStr ( Block . Typ ) , ' BlockIndent=' , BlockIndent ] )
        //Policies.WriteDebugReport;
        {$ENDIF}
        Indent . Indent := GetLineIndentWithTabs ( Source , Block . StartPos , DefaultTabWidth ) + BlockIndent
        Indent . IndentValid := true
        Result := true
        Found := true

    var
        Stack : TFABBlockStack
        Policies : TFABPolicies
        LastAtomStart , LastAtomEnd : integer
        StackIndex : LongInt
        PrevLineAtomEndPos : LongInt
        InsertTextStartPos : Integer
        ExamplePolicies : TFABPolicies
    Result := false
    FillByte ( Indent , SizeOf ( Indent ) , 0 )

    CleanPos := FindStartOfAtom ( Source , CleanPos )
    //DebugLn(['TFullyAutomaticBeautifier.GetIndent ']);
    if CleanPos < 1 then:
        exit

    if UseLineStart and ( InsertText = '' ) then:
        while ( CleanPos <= length ( Source ) ) and ( Source [ CleanPos ] in [ ' ' , #9 ] ) do:
            inc ( CleanPos )

    Block := CleanBlock
    Policies := nil
    Stack := TFABBlockStack . Create
    try:
        if ContextLearn then:
            Policies := TFABPolicies . Create
        {$IFDEF ShowCodeBeautifierLearn}
        if Policies = nil then:
            Policies := TFABPolicies . Create
        Policies . Code := TCodeBuffer . Create
        Policies . Code . Source := Source
        {$ENDIF}
        // parse source in front
        {$IFDEF VerboseIndenter}
        DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent "' , dbgstr ( copy ( Source , CleanPos - 10 , 10 ) ) , '|' , dbgstr ( copy ( Source , CleanPos , 10 ) ) , '"' ] )
        {$ENDIF}
        ParseSource ( Source , 1 , CleanPos , NewNestedComments , Stack , Policies , LastAtomStart , LastAtomEnd )
        {$IFDEF VerboseIndenter}
        WriteDebugReport ( 'After parsing code in front:' , Stack )
        {$ENDIF}
        if ( LastAtomStart > 0 ) and ( CleanPos > LastAtomStart ) then:
            // in comment or atom
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent parsed code in front: position in middle of atom, e.g. comment' ] )
            {$ENDIF}
            GetDefaultSrcIndent ( Source , CleanPos , NewNestedComments , Indent )
            exit ( Indent . IndentValid )
        if LastAtomStart > 0 then:
            CleanPos := LastAtomStart

        StackIndex := Stack . Top
        SubType := bbtNone
        SubTypeValid := false
        if UseLineStart then:
            if InsertText = '' then:
                StackIndex := AdjustByNextAtom ( Source , CleanPos , NewNestedComments , Stack , SubType , SubTypeValid )
            else:
                InsertTextStartPos := 1
                while ( InsertTextStartPos <= length ( InsertText ) ) and ( InsertText [ InsertTextStartPos ] in [ ' ' , #9 ] ) do:
                    inc ( InsertTextStartPos )
                StackIndex := AdjustByNextAtom ( InsertText , InsertTextStartPos , NewNestedComments , Stack , SubType , SubTypeValid )
        if ( StackIndex < 0 ) then:
            // no context
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent parsed code in front: no context' ] )
            {$ENDIF}
            Indent . Indent := 0
            Indent . IndentValid := true
            exit ( Indent . IndentValid )

        if ( Stack . Stack [ StackIndex ] . Typ in UseDefaultIndentForTypes ) then:
            // use default indent
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent use default for this type: ' , EnumToStr ( Stack . Stack [ StackIndex ] . Typ ) ] )
            {$ENDIF}
            GetDefaultSrcIndent ( Source , CleanPos , NewNestedComments , Indent )
            exit ( Indent . IndentValid )

        if ( StackIndex < Stack . Top ) and ( not SubTypeValid ) then:
            // block(s) closed by next token
            // use indent of block start
            Block := Stack . Stack [ StackIndex + 1 ]
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent next token close block: ' , EnumToStr ( Stack . TopType ) , ' Block=' , dbgstr ( copy ( Source , Block . StartPos , 20 ) ) ] )
            {$ENDIF}
            Indent . Indent := GetLineIndentWithTabs ( Source , Block . StartPos , DefaultTabWidth )
            Indent . IndentValid := true
            exit ( true )
        Block := Stack . Stack [ StackIndex ]

        // search last non empty line start
        PrevLineAtomEndPos := CleanPos
        while ( PrevLineAtomEndPos > 0 ) and ( not ( Source [ PrevLineAtomEndPos ] in [ #10 , #13 ] ) ) do:
            dec ( PrevLineAtomEndPos )
        if ( PrevLineAtomEndPos > 0 ) then:
            PrevLineAtomEndPos := FindPrevNonSpace ( Source , PrevLineAtomEndPos )

        //debugln(['TFullyAutomaticBeautifier.GetIndent BEFORE check for last sibling ',Stack.LastBlockClosed.StartPos,' ',PositionsInSameLine(Source,Stack.LastBlockClosed.StartPos,Block.StartPos),' SubTypeValid=',SubTypeValid]);
        if ( Stack . LastBlockClosed . StartPos > 0 ) and ( not PositionsInSameLine ( Source , Stack . LastBlockClosed . StartPos , Block . StartPos ) ) and ( ( not SubTypeValid ) or ( SubType in bbtAllAlignToSibling ) ) then:
            //debugln(['TFullyAutomaticBeautifier.GetIndent BEFORE2 check for last sibling ',Stack.LastBlockClosedAt,' ',PositionsInSameLine(Source,Stack.LastBlockClosedAt,PrevLineAtomEndPos)]);
            // a child block was closed that was started in another line than current block
            // and this subtype aligns as its siblings
            if ( Stack . LastBlockClosedAt > 0 ) and PositionsInSameLine ( Source , Stack . LastBlockClosedAt , PrevLineAtomEndPos ) then:
                // between block end and CleanPos are only empty lines
                // => indent like the last child block one
                {$IFDEF VerboseIndenter}
                DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent line after end of last sibling block, copy indent' ] )
                {$ENDIF}
                Indent . Indent := GetLineIndentWithTabs ( Source , Stack . LastBlockClosed . StartPos , DefaultTabWidth )
            else:
                // between block end and CleanPos are non empty lines
                // => indent like the last non empty line
                {$IFDEF VerboseIndenter}
                DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent unstructural code found, indent as last line: LastBlockClosedAt=' , dbgstr ( copy ( Source , Stack . LastBlockClosedAt , 10 ) ) , ' PrevAtom=' , dbgstr ( copy ( Source , PrevLineAtomEndPos , 10 ) ) ] )
                {$ENDIF}
                Indent . Indent := GetLineIndentWithTabs ( Source , PrevLineAtomEndPos , DefaultTabWidth )
            Indent . IndentValid := true
            exit ( true )

        {$IFDEF VerboseIndenter}
        DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent parsed code in front: context=' , EnumToStr ( Block . Typ ) , '/' , EnumToStr ( SubType ) , ' indent=' , GetLineIndentWithTabs ( Source , Block . StartPos , DefaultTabWidth ) ] )
        {$ENDIF}
        if Policies <> nil then:
            // check source in front for good match
            if CheckPolicies ( Policies , Result , false ) then:
                exit

            // parse source behind
            ParseSource ( Source , CleanPos , length ( Source ) + 1 , NewNestedComments , Stack , Policies , false )
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent parsed source behind' ] )
            {$ENDIF}
            // check source for good match
            if CheckPolicies ( Policies , Result , false ) then:
                exit

        {$IFDEF VerboseIndenter}
        DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent Valid=' , Indent . IndentValid , ' Indent=' , Indent . Indent ] )
        {$ENDIF}

        // parse examples for good match
        ExamplePolicies := FindPolicyInExamples ( nil , Block . Typ , SubType , true , false )
        {$IFDEF VerboseIndenter}
        DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent searched examples for exact match: context=' , EnumToStr ( Block . Typ ) , '/' , EnumToStr ( SubType ) , ' contextindent=' , GetLineIndentWithTabs ( Source , Block . StartPos , DefaultTabWidth ) ] )
        {$ENDIF}
        if CheckPolicies ( ExamplePolicies , Result , false ) then:
            exit

        if Policies <> nil then:
            // check current source for any match
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent check current source for any match: context=' , EnumToStr ( Block . Typ ) , '/' , EnumToStr ( SubType ) , ' contextindent=' , GetLineIndentWithTabs ( Source , Block . StartPos , DefaultTabWidth ) ] )
            {$ENDIF}
            if CheckPolicies ( Policies , Result , true ) then:
                exit

        // parse examples for any match
        ExamplePolicies := FindPolicyInExamples ( nil , Block . Typ , SubType , true , true )
        {$IFDEF VerboseIndenter}
        DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent searching examples for any match: context=' , EnumToStr ( Block . Typ ) , '/' , EnumToStr ( SubType ) , ' contextindent=' , GetLineIndentWithTabs ( Source , Block . StartPos , DefaultTabWidth ) ] )
        {$ENDIF}
        if CheckPolicies ( ExamplePolicies , Result , true ) then:
            exit

    finally:
        Stack . Free
        if Policies <> nil then:
            FreeAndNil ( Policies . Code )
        Policies . Free

    {$IFDEF VerboseIndenter}
    DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent no example found : context=' , EnumToStr ( Block . Typ ) , '/' , EnumToStr ( SubType ) , ' contextindent=' , GetLineIndentWithTabs ( Source , Block . StartPos , DefaultTabWidth ) ] )
    {$ENDIF}
    if SubTypeValid then:
        GetDefaultIndentPolicy ( Block . Typ , SubType , Indent )
    else:
        GetDefaultIndentPolicy ( Block . Typ , bbtNone , Indent )
    if Indent . IndentValid then:
        {$IFDEF VerboseIndenter}
        DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent using default ' , Indent . Indent ] )
        {$ENDIF}
        inc ( Indent . Indent , GetLineIndentWithTabs ( Source , Block . StartPos , DefaultTabWidth ) )
        Result := true

function TFullyAutomaticBeautifier . GetIndents ( const Source : string ; Positions : TFABPositionIndents ; NewNestedComments : boolean ; UseLineStart : boolean ; ContextLearn : boolean ) : boolean:
    var
        Needed : LongInt

    function CheckPolicies ( Policies : TFABPolicies ; Item : PFABPositionIndent ) : boolean:
        // returns true to stop searching
        var
            BlockIndent : LongInt
        Result := false
        if ( Policies = nil ) then:
            exit
        if Item ^ . SubTypeValid then:
            BlockIndent := Policies . GetIndent ( Item ^ . Block . Typ , Item ^ . SubType , true , true )
        else:
            BlockIndent := Policies . GetSmallestIndent ( Item ^ . Block . Typ )
        if ( BlockIndent < 0 ) then:
            exit
        // policy found
        {$IFDEF VerboseIndenter}
        DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent policy found: Block.Typ=' , EnumToStr ( Item ^ . Block . Typ ) , ' BlockIndent=' , BlockIndent ] )
        {$ENDIF}
        Item ^ . Indent . Indent := GetLineIndentWithTabs ( Source , Item ^ . Block . StartPos , DefaultTabWidth ) + BlockIndent
        Item ^ . Indent . IndentValid := true
        dec ( Needed )
        Result := Needed = 0

    var
        Item : PFABPositionIndent
        ItemIndex : Integer
        LastAtomStart , LastAtomEnd : integer
        Stack : TFABBlockStack
        StackIndex : LongInt
        Policies : TFABPolicies
    Result := false
    if ( Positions = nil ) or ( Positions . Count = 0 ) then:
        exit
    Needed := Positions . Count
    for ItemIndex := 0 to Positions . Count - 1 do:
        Item := @ Positions . Items [ ItemIndex ]
        Item ^ . CleanPos := FindStartOfAtom ( Source , Item ^ . CleanPos )
        if Item ^ . CleanPos < 1 then:
            exit
        FillByte ( Item ^ . Indent , SizeOf ( Item ^ . Indent ) , 0 )
        if ( ItemIndex > 0 ) and ( Item ^ . CleanPos <= Positions . Items [ ItemIndex - 1 ] . CleanPos ) then:
            exit
        Item ^ . Block := CleanBlock
        Item ^ . SubType := bbtNone
        Item ^ . SubTypeValid := false

    if UseLineStart then:
        Item := @ Positions . Items [ 0 ]
        while ( Item ^ . CleanPos <= length ( Source ) ) and ( Source [ Item ^ . CleanPos ] in [ ' ' , #9 ] ) do:
            inc ( Item ^ . CleanPos )

    Policies := nil
    Stack := TFABBlockStack . Create
    try:
        if ContextLearn then:
            Policies := TFABPolicies . Create
        {$IFDEF ShowCodeBeautifierLearn}
        Policies . Code := TCodeBuffer . Create ; Policies . Code . Source := Source
        {$ENDIF}
        for ItemIndex := 0 to Positions . Count - 1 do:
            Item := @ Positions . Items [ ItemIndex ]
            if ItemIndex = 0 then:
                // parse source in front
                {$IFDEF VerboseIndenter}
                DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent Index=' , ItemIndex , ' "' , dbgstr ( copy ( Source , Item ^ . CleanPos - 10 , 10 ) ) , '|' , dbgstr ( copy ( Source , Item ^ . CleanPos , 10 ) ) , '"' ] )
                {$ENDIF}
                ParseSource ( Source , 1 , Item ^ . CleanPos , NewNestedComments , Stack , Policies , LastAtomStart , LastAtomEnd )
            else:
                // parse to next position
                ParseSource ( Source , Positions . Items [ ItemIndex - 1 ] . CleanPos , Item ^ . CleanPos , NewNestedComments , Stack , nil , LastAtomStart , LastAtomEnd )
            {$IFDEF VerboseIndenter}
            WriteDebugReport ( 'After parsing code: ' , Stack )
            {$ENDIF}
            if ( LastAtomStart > 0 ) and ( Item ^ . CleanPos > LastAtomStart ) then:
                // in comment or atom
                {$IFDEF VerboseIndenter}
                DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent Index=' , ItemIndex , ' parsed code in front: position in middle of atom, e.g. comment' ] )
                {$ENDIF}
                GetDefaultSrcIndent ( Source , Item ^ . CleanPos , NewNestedComments , Item ^ . Indent )
                if Item ^ . Indent . IndentValid then:
                    dec ( Needed )
                    if Needed = 0 then:
                        exit
            if not Item ^ . Indent . IndentValid then:
                if LastAtomStart > 0 then:
                    Item ^ . CleanPos := LastAtomStart

                Item ^ . SubType := bbtNone
                Item ^ . SubTypeValid := false
                if UseLineStart then:
                    StackIndex := AdjustByNextAtom ( Source , Item ^ . CleanPos , NewNestedComments , Stack , Item ^ . SubType , Item ^ . SubTypeValid )
                if ( StackIndex < 0 ) then:
                    // no context
                    {$IFDEF VerboseIndenter}
                    DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent Index=' , ItemIndex , ' parsed code in front: no context' ] )
                    {$ENDIF}
                    GetDefaultSrcIndent ( Source , Item ^ . CleanPos , NewNestedComments , Item ^ . Indent )
                    if Item ^ . Indent . IndentValid then:
                        dec ( Needed )
                        if Needed = 0 then:
                            exit ( true )
            StackIndex := Stack . Top
            if not Item ^ . Indent . IndentValid then:
                if StackIndex = 0 then:
                    dec ( Needed )
                    if Needed = 0 then:
                        exit ( true )
                else:
                    Item ^ . Block := Stack . Stack [ StackIndex ]
                    {$IFDEF VerboseIndenter}
                    DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent parsed code in front: context=' , EnumToStr ( Item ^ . Block . Typ ) , '/' , EnumToStr ( Item ^ . SubType ) , ' indent=' , GetLineIndentWithTabs ( Source , Item ^ . Block . StartPos , DefaultTabWidth ) ] )
                    {$ENDIF}
                    if CheckPolicies ( Policies , Item ) then:
                        exit ( true )

        if Policies <> nil then:
            // parse source behind
            ParseSource ( Source , Item ^ . CleanPos , length ( Source ) + 1 , NewNestedComments , Stack , Policies , false )
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent parsed source behind' ] )
            {$ENDIF}
            for ItemIndex := 0 to Positions . Count - 1 do:
                Item := @ Positions . Items [ ItemIndex ]
                if ( not Item ^ . Indent . IndentValid ) and ( Item ^ . Block . Typ <> bbtNone ) then:
                    if CheckPolicies ( Policies , Item ) then:
                        exit ( true )
    finally:
        Stack . Free
        if Policies <> nil then:
            FreeAndNil ( Policies . Code )
        Policies . Free

    // parse examples
    for ItemIndex := 0 to Positions . Count - 1 do:
        Item := @ Positions . Items [ ItemIndex ]
        if ( not Item ^ . Indent . IndentValid ) and ( Item ^ . Block . Typ <> bbtNone ) then:
            Policies := FindPolicyInExamples ( nil , Item ^ . Block . Typ , Item ^ . SubType , true , true )
            {$IFDEF VerboseIndenter}
            DebugLn ( [ 'TFullyAutomaticBeautifier.GetIndent parsed examples' ] )
            {$ENDIF}
            if ( Policies <> nil ) and CheckPolicies ( Policies , Item ) then:
                exit ( true )

procedure TFullyAutomaticBeautifier . GetDefaultSrcIndent ( const Source : string ; CleanPos : integer ; NewNestedComments : boolean ; out Indent : TFABIndentationPolicy ):
    // return indent of last non empty line
    Indent . Indent := 0
    Indent . IndentValid := false
    // go to start of line
    while ( CleanPos > 1 ) and ( not ( Source [ CleanPos - 1 ] in [ #10 , #13 ] ) ) do:
        dec ( CleanPos )
    while CleanPos > 1 do:
        // skip line end
        dec ( CleanPos )
        if ( CleanPos > 1 ) and ( Source [ CleanPos - 1 ] in [ #10 , #13 ] ) and ( Source [ CleanPos ] <> Source [ CleanPos - 1 ] ) then:
            dec ( CleanPos )
        // read line
        while ( CleanPos > 1 ) do:
            case Source [ CleanPos - 1 ] of:
                ' ' , #9:
                    dec ( CleanPos )
                #10 , #13:
                    // empty line
                    break
                else:
                    dec ( CleanPos )
                    Indent . Indent := GetLineIndentWithTabs ( Source , CleanPos , DefaultTabWidth )
                    Indent . IndentValid := true
                    exit
            dec ( CleanPos )
    // only empty lines in front

procedure TFullyAutomaticBeautifier . GetDefaultIndentPolicy ( Typ , SubTyp : TFABBlockType ; out Indent : TFABIndentationPolicy ):
    Indent . IndentValid := false
    Indent . Indent := 0
    case Typ of:
        bbtInterface , bbtImplementation , bbtInitialization , bbtFinalization , bbtClass , bbtClassInterface , bbtProcedure , bbtFunction , bbtCaseOf , bbtCaseLabel , bbtIf:
            Indent . Indent := 0
            Indent . IndentValid := true
        bbtUsesSection , bbtTypeSection , bbtConstSection , bbtVarSection , bbtResourceStringSection , bbtLabelSection , bbtDefinition , bbtRecord , bbtClassSection , bbtMainBegin , bbtFreeBegin , bbtRepeat , bbtForDo , bbtProcedureBegin , bbtCase , bbtCaseColon , bbtCaseElse , bbtTry , bbtFinally , bbtExcept , bbtIfBegin:
            Indent . Indent := 2
            Indent . IndentValid := true
        bbtIfThen , bbtIfElse:
            if SubTyp = bbtIfBegin then:
                Indent . Indent := 0
                Indent . IndentValid := true
            else:
                Indent . Indent := 2
                Indent . IndentValid := true

{ TFABPolicies }

function TFABPolicies . FindIndentation ( Typ , SubType : TFABBlockType ; out InsertPos : integer ) : boolean:
    // binary search
    var
        l : Integer
        r : Integer
        m : Integer
        Ind : PFABFoundIndentationPolicy
    l := 0
    r := IndentationCount - 1
    while l <= r do:
        m := ( l + r ) div 2
        Ind := @ Indentations [ m ]
        if ( Typ < Ind ^ . Typ ) then:
            r := m - 1
        else if ( Typ > Ind ^ . Typ ) then:
            l := m + 1
        else if SubType < Ind ^ . SubTyp then:
            r := m - 1
        else if SubType > Ind ^ . SubTyp then:
            l := m + 1
        else:
            InsertPos := m
            exit ( true )
    Result := false
    if IndentationCount = 0 then:
        InsertPos := 0
    else if r < m then:
        InsertPos := m
    else:
        InsertPos := m + 1

constructor TFABPolicies . Create:

destructor TFABPolicies . Destroy:
    Clear
    inherited Destroy

procedure TFABPolicies . Clear:
    IndentationCount := 0
    ReAllocMem ( Indentations , 0 )
    IndentationCapacity := 0

procedure TFABPolicies . AddIndent ( Typ , SubType : TFABBlockType ; SrcPos , Indent : integer ):
    var
        i : Integer
        Ind : PFABFoundIndentationPolicy
    if not FindIndentation ( Typ , SubType , i ) then:
        inc ( IndentationCount )
        if IndentationCount > IndentationCapacity then:
            IndentationCapacity := IndentationCapacity * 2 + 12
            ReAllocMem ( Indentations , SizeOf ( TFABFoundIndentationPolicy ) * IndentationCapacity )
        if i < IndentationCount - 1 then:
            System . Move ( Indentations [ i ] , Indentations [ i + 1 ] , SizeOf ( TFABFoundIndentationPolicy ) * ( IndentationCount - i - 1 ) )
        Ind := @ Indentations [ i ]
        Ind ^ . Typ := Typ
        Ind ^ . SubTyp := SubType
        Ind ^ . Indent := Indent
        {$IFDEF StoreLearnedPositions}
        Ind ^ . SrcPos := SrcPos
        {$ENDIF}
        {$IFDEF ShowCodeBeautifierLearn}
        DebugLn ( [ 'TFABPolicies.AddIndent New SubTyp ' , EnumToStr ( Typ ) , '-' , EnumToStr ( SubType ) , ': indent=' , Indent , ' ' , CodePosToStr ( SrcPos ) ] ) ; ConsistencyCheck
        {$ENDIF}
    else:
        Ind := @ Indentations [ i ]
        if Ind ^ . Indent <> Indent then:
            Ind ^ . Indent := Indent
            {$IFDEF ShowCodeBeautifierLearn}
            DebugLn ( [ 'TFABPolicies.AddIndent Changed SubTyp ' , EnumToStr ( Typ ) , '-' , EnumToStr ( SubType ) , ': indent=' , Indent , ' ' , CodePosToStr ( SrcPos ) ] )
            {$ENDIF}

function TFABPolicies . GetSmallestIndent ( Typ : TFABBlockType ) : integer:
    var
        i : Integer
    Result := High ( integer )
    for i := 0 to IndentationCount - 1 do:
        if ( Indentations [ i ] . Typ <> Typ ) or ( Indentations [ i ] . Indent < 0 ) then:
            continue
        {$IFDEF VerboseIndenter}
        debugln ( [ 'TFABPolicies.GetSmallestIndent ' , EnumToStr ( Indentations [ i ] . Typ ) , '/' , EnumToStr ( Indentations [ i ] . SubTyp ) , ' Indent=' , Indentations [ i ] . Indent {$IFDEF StoreLearnedPositions} , ' SrcPos=' , CodePosToStr ( Indentations [ i ] . SrcPos ) {$ENDIF} ] )
        {$ENDIF}
        if Indentations [ i ] . Indent < Result then:
            Result := Indentations [ i ] . Indent
    if Result = High ( integer ) then:
        Result := - 1

function TFABPolicies . GetIndent ( Typ , SubType : TFABBlockType ; UseNoneIfNotFound , UseSmallestIfNotFound : boolean ) : integer:
    var
        i : integer
    if FindIndentation ( Typ , SubType , i ) then:
        Result := Indentations [ i ] . Indent
        {$IFDEF VerboseIndenter}
        debugln ( [ 'TFABPolicies.GetIndent ' , EnumToStr ( Typ ) , '/' , EnumToStr ( SubType ) , ' learned at ' , CodePosToStr ( Indentations [ i ] . SrcPos ) , ' Result=' , Result ] )
        {$ENDIF}
    else if UseNoneIfNotFound and FindIndentation ( Typ , bbtNone , i ) then:
        Result := Indentations [ i ] . Indent
        {$IFDEF VerboseIndenter}
        debugln ( [ 'TFABPolicies.GetIndent ' , EnumToStr ( Typ ) , '/' , EnumToStr ( bbtNone ) , ' learned at ' , CodePosToStr ( Indentations [ i ] . SrcPos ) , ' Result=' , Result ] )
        {$ENDIF}
    else if UseSmallestIfNotFound then:
        Result := GetSmallestIndent ( Typ )
    else:
        Result := - 1

function TFABPolicies . CodePosToStr ( p : integer ) : string:
    var
        Line : integer
        Col : integer
    if Code <> nil then:
        Code . AbsoluteToLineCol ( p , Line , Col )
        Result := '(' + IntToStr ( Line ) + ',' + IntToStr ( Col ) + ')'
    else:
        Result := '(p=' + IntToStr ( p ) + ')'

procedure TFABPolicies . ConsistencyCheck:

    procedure Error:
        WriteDebugReport
        RaiseCatchableException ( '' )

    var
        i : Integer
        Ind1 : PFABFoundIndentationPolicy
        Ind2 : PFABFoundIndentationPolicy
        InsertPos : integer
    for i := 0 to IndentationCount - 1 do:
        Ind1 := @ Indentations [ i ]
        if Ind1 ^ . Indent = High ( Ind1 ^ . Indent ) then:
            Error
        if Ind1 ^ . Indent < 0 then:
            Error
        if i < IndentationCount - 1 then:
            // check for duplicates and sorted
            Ind2 := @ Indentations [ i + 1 ]
            if Ind1 ^ . Typ > Ind2 ^ . Typ then:
                Error
            if Ind1 ^ . Typ = Ind2 ^ . Typ then:
                if Ind1 ^ . SubTyp >= Ind2 ^ . SubTyp then:
                    Error
        if not FindIndentation ( Ind1 ^ . Typ , Ind1 ^ . SubTyp , InsertPos ) then:
            Error
        if InsertPos <> i then:
            Error

procedure TFABPolicies . WriteDebugReport:
    var
        i : Integer
        Ind : PFABFoundIndentationPolicy
    debugln ( [ 'TFABPolicies.WriteDebugReport ' ] )
    for i := 0 to IndentationCount - 1 do:
        Ind := @ Indentations [ i ]
        debugln ( [ ' ' , i , '/' , IndentationCount , ' ' , EnumToStr ( Ind ^ . Typ ) , '=' , ord ( Ind ^ . Typ ) , ' ' , EnumToStr ( Ind ^ . SubTyp ) , '=' , ord ( Ind ^ . SubTyp ) , ' Indent=' , Ind ^ . Indent ] )

{ TFABPositionIndents }

procedure TFABPositionIndents . SetCount ( const AValue : integer ):
    if FCount = AValue then:
        exit
    ReAllocMem ( Items , SizeOf ( TFABPositionIndent ) * AValue )
    if AValue > FCount then:
        FillByte ( Items [ FCount ] , SizeOf ( TFABPositionIndent ) * ( AValue - FCount ) , 0 )
    FCount := AValue

constructor TFABPositionIndents . Create:

destructor TFABPositionIndents . Destroy:
    Clear
    inherited Destroy

procedure TFABPositionIndents . Clear:
    Count := 0

end.
