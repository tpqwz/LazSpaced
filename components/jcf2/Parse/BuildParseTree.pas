unit BuildParseTree
{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code

The Original Code is BuildParseTree, released May 2003.
The Initial Developer of the Original Code is Anthony Steele.
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
All Rights Reserved.
Contributor(s): Anthony Steele, Adem Baba

The contents of this file are subject to the Mozilla Public License Version 1.1
(the "License"). you may not use this file except in compliance with the License.
You may obtain a copy of the License at http://www.mozilla.org/NPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied.
See the License for the specific language governing rights and limitations
under the License.

Alternatively, the contents of this file may be used under the terms of
the GNU General Public License Version 2 or later (the "GPL") 
See http://www.gnu.org/licenses/gpl.html
------------------------------------------------------------------------------*)
{*)}

{ AFS 27 October
 This unit turns a token stream into a full parse tree
 using the Recursive Descent method

 The tokens are then the leaves of a tree structure

 The grammer is 'Appendix A Object Pascal grammar'
 As found on the borland Web site.
 It is much extended via test cases as that is woefully incomplete
}

{$mode delphi}

interface

// local
uses Contnrs , SysUtils , ParseTreeNode , ParseTreeNodeType , ParseError , SourceToken , SourceTokenList , Tokens , TokenUtils , JcfStringUtils

type

    { TBuildParseTree }

    TBuildParseTree = class ( TObject ):
        private
        fbMadeTree : boolean
        fiTokenIndex : integer

        fcIsIncFile : boolean

        fcRoot : TParseTreeNode
        fcStack : TStack
        fcTokenList : TSourceTokenList

        fiTokenCount : integer
        procedure ChangeFirstSolidTokenType ( peNewTokenType : TTokenType )
        function IsEndOfTypeSection : Boolean
        function IsProcedureHintOrDirective ( aExcludeTokens : TTokenTypeSet = [ ] ) : boolean
        procedure RecogniseTypeHelper
        procedure SplitGreaterThanOrEqual
        procedure SplitShr_gg

        procedure RecogniseGoal
        procedure RecogniseUnit
        procedure RecogniseProgram
        procedure RecognisePackage
        procedure RecogniseLibrary
        procedure RecogniseInclude

        procedure RecogniseFileEnd

        procedure RecogniseProgramBlock
        procedure RecogniseUsesClause ( const pbInFiles : boolean )
        procedure RecogniseUsesItem ( const pbInFiles : boolean )
        procedure RecogniseDottedName
        procedure RecogniseDottedNameElement

        procedure RecogniseInterfaceSection
        procedure RecogniseInterfaceDecls
        procedure RecogniseInterfaceDecl
        procedure RecogniseExportedHeading

        procedure RecogniseIdentifier ( const pbCanHaveUnitQualifier : boolean ; const peStrictness : TIdentifierStrictness )
        procedure RecognisePossiblyAmpdIdentifier

        procedure RecogniseImplementationSection
        procedure RecogniseDeclSections
        procedure RecogniseDeclSection
        procedure RecogniseInitSection
        procedure RecogniseBlock ( const CanBeJustEnd : boolean = false )
        procedure RecogniseIdentList ( const pbCanHaveUnitQualifier : boolean ; aVarType : TVarType = vtNormal )
        procedure RecogniseIdentValue
        procedure RecogniseAsCast

        procedure RecogniseLabelDeclSection
        procedure RecogniseLabel
        procedure RecogniseConstSection ( const pbNestedInClass : Boolean )
        procedure RecogniseConstantDecl
        procedure CheckLabelPrefix

        procedure RecogniseTypeSection ( const pbNestedInCLass : Boolean )
        procedure RecogniseVarSection ( const pbClassVars : boolean ; aExternalClass : Boolean = False )
        procedure RecogniseProcedureDeclSection
        procedure RecogniseClassOperator ( const pbHasBody : boolean )
        procedure RecogniseOperator ( const pbHasBody : boolean )

        // set pbAnon = true if the proc has no name
        procedure RecogniseProcedureHeading ( const pbAnon , pbCanInterfaceMap : boolean )
        procedure RecogniseFunctionHeading ( const pbAnon , pbCanInterfaceMap : boolean )
        procedure RecogniseCompoundStmnt
        procedure RecogniseStatementList ( const peEndTokens : TTokenTypeSet )
        procedure RecogniseStatement

        procedure RecogniseTypeId
        procedure RecogniseTypedConstant
        procedure RecogniseArrayConstant
        procedure RecogniseRecordConstant
        procedure RecogniseRecordFieldConstant

        procedure RecogniseTypeDecl

        procedure RecogniseArrayType
        procedure RecogniseClassRefType
        procedure RecogniseEnumeratedType
        procedure RecogniseFieldDecl
        procedure RecogniseFieldList
        procedure RecogniseRecordStaticItem
        procedure RecogniseMethodReferenceType

        procedure RecogniseFileType
        procedure RecogniseOptionalSemicolon
        procedure RecogniseOptionalSemicolonBefore ( aTokenType : TTokenType )
        procedure RecogniseOrdIdent
        procedure RecogniseOrdinalType
        procedure RecognisePointerType
        procedure RecogniseProcedureType
        procedure RecogniseRealType
        procedure RecogniseRecordType
        procedure RecogniseRecordBody
        procedure RecogniseRecVariant
        procedure RecogniseRestrictedType
        procedure RecogniseSpecializeType
        procedure RecogniseSetType
        procedure RecogniseSimpleType
        procedure RecogniseStringType
        procedure RecogniseStrucType
        procedure RecogniseSubrangeType
        procedure RecogniseType
        procedure RecogniseVariantType
        procedure RecogniseClassType
        procedure RecogniseClassBody ( aExternalClass : Boolean )
        procedure RecogniseClassDeclarations ( const pbInterface : boolean ; aExternalClass : boolean = False )

        procedure RecogniseInterfaceType
        procedure RecogniseObjectType
        procedure RecogniseVariantSection
        procedure RecogniseVarDecl ( aVarType : TVarType = vtNormal )
        procedure RecogniseVarExpPubDir
        procedure RecogniseAddOp
        procedure RecogniseDesignator
        procedure RecogniseDesignatorTail
        procedure RecogniseExpr ( const pbAllowRelop : boolean )
        procedure RecogniseExprList
        procedure RecogniseFactor
        procedure RecogniseUnarySymbolFactor
        procedure RecogniseTerm
        procedure RecogniseMulOp
        procedure RecogniseRelOp
        procedure RecogniseSetConstructor
        procedure RecogniseSetElement
        procedure RecogniseQualId
        procedure RecogniseConstantExpression
        procedure RecogniseLiteralString

        procedure RecogniseBracketedStatement
        procedure RecognisePossibleAssign

        procedure RecogniseSimpleExpression
        procedure RecogniseSimpleStmnt

        procedure RecogniseCaseLabel
        procedure RecogniseCaseSelector ( pbInExpression : boolean = false )
        procedure RecogniseCaseStmnt ( pbInExpression : boolean = false )
        procedure RecogniseForStmnt
        procedure RecogniseIfStmnt
        procedure RecogniseIfExpr
        procedure RecogniseRepeatStmnt
        procedure RecogniseStructStmnt
        procedure RecogniseWhileStmnt
        procedure RecogniseWithStmnt
        procedure RecogniseTryStatement
        procedure RecogniseExceptionHandlerBlock
        procedure RecogniseExceptionHandler
        procedure RecogniseTryExpr
        procedure RecogniseExceptionHandlerBlockExpr
        procedure RecogniseExceptionHandlerExpr
        procedure RecogniseRaise

        procedure RecogniseInline
        procedure RecogniseInlineItem

        procedure RecogniseFunctionDecl ( const pbAnon : boolean ; pbIsNamedAnonymous : boolean = false )
        procedure RecogniseProcedureDecl ( const pbAnon : boolean ; pbIsNamedAnonymous : boolean = false )
        procedure RecogniseSquareBracketDir
        procedure RecogniseConstructorDecl
        procedure RecogniseDestructorDecl

        procedure RecogniseFormalParameters
        procedure RecogniseFormalParam
        procedure RecogniseParameter
        procedure RecogniseActualParams
        procedure RecogniseActualParam

        procedure RecogniseDeprecated
        procedure RecogniseProcedureDirectives

        procedure RecogniseExportsSection
        procedure RecogniseExportedProc

        // set pbDeclaration to false if the method body is to be recognised
        procedure RecogniseConstructorHeading ( const pbDeclaration : boolean )
        procedure RecogniseDestructorHeading ( const pbDeclaration : boolean )
        procedure RecogniseObjHeritage

        procedure RecogniseContainsClause
        procedure RecogniseInterfaceHeritage
        procedure RecogniseProperty
        procedure RecognisePropertyInterface
        procedure RecognisePropertyParameterList
        procedure RecognisePropertySpecifiers
        procedure RecognisePropertyAccess
        procedure RecogniseRequiresClause
        procedure RecogniseInterfaceGuid
        procedure RecogniseClassHeritage
        procedure RecogniseClassVisibility
        procedure RecogniseMethodName ( const pbClassNameCompulsory : boolean )

        procedure RecogniseAsmBlock
        procedure RecogniseAsmParam
        procedure RecogniseAsmStatement
        procedure RecogniseAsmExpr
        procedure RecogniseAsmOperator
        procedure RecogniseAsmFactor

        procedure RecogniseAsmIdent
        procedure RecogniseAsmOpcode
        procedure RecogniseAsmLabel ( const pbColon : boolean )
        procedure RecogniseWhiteSpace
        procedure RecogniseNotSolidTokens

        procedure RecogniseHintDirectives ( aExcludeTokens : TTokenTypeSet = [ ] )
        procedure RecognisePropertyDirectives
        procedure RecogniseExternalProcDirective
        function RecognisePublicProcDirective : boolean

        procedure RecogniseAttributes

        function GenericAhead : boolean
        procedure RecogniseGenericType

        procedure Recognise ( const peTokenTypes : TTokenTypeSet ; const pbKeepTrailingWhiteSpace : Boolean = False ); overload;
        procedure Recognise ( const peTokenType : TTokenType ; const pbKeepTrailingWhiteSpace : Boolean = False ); overload;
        function PushNode ( const peNodeType : TParseTreeNodeType ) : TParseTreeNode
        function PopNode : TParseTreeNode
        function TopNode : TParseTreeNode
        function IdentifierNext ( const peStrictness : TIdentifierStrictness ) : boolean
        function ArrayConstantNext : boolean
        function SubrangeTypeNext : boolean
        function TypePastAttributes : boolean
        procedure RecogniseGenericConstraints
        procedure RecogniseGenericConstraint
        procedure RecogniseHeritageList

        procedure RecogniseAnonymousMethod
        function AnonymousMethodNext : boolean
        procedure CheckEnumeratorToken ( aCheckTwoTokens : boolean = false )
        function CheckSpecialize ( aRecogniseIfFound : boolean ) : boolean
        protected
        procedure RaiseParseError ( const aMessage : string ; aSourceToken : TSourceToken )
        public
        constructor Create
        destructor Destroy; override;
        procedure BuildParseTree
        procedure Clear

        property IsIncFile : boolean Read fcIsIncFile Write fcIsIncFile
        property Root : TParseTreeNode Read fcRoot
        property TokenList : TSourceTokenList Read fcTokenList Write fcTokenList

implementation

uses JcfUiTools , jcfbaseConsts

const
    UPDATE_INTERVAL = 512

    {------------------------------------------------------------------------------
    standard overrides }

constructor TBuildParseTree . Create:
    inherited
    fcStack := TStack . Create
    fcRoot := nil
    fiTokenCount := 0
    AllProcDirectives := ProcedureDirectives + [ ttOpenSquareBracket ]

destructor TBuildParseTree . Destroy:
    Clear
    FreeAndNil ( fcStack )

    inherited

procedure TBuildParseTree . Clear:
    while fcStack . Count > 0 do:
        fcStack . Pop

    FreeAndNil ( fcRoot )

procedure TBuildParseTree . RecogniseHeritageList:
    var
        lbMore : boolean
    { heritage of a class or interface
  }

    lbMore := true

    while lbMore do:
        CheckSpecialize ( True )
        RecogniseDottedName
        if fcTokenList . FirstSolidTokenType = ttLessThan then:
            RecogniseGenericType

        lbMore := fcTokenList . FirstSolidTokenType = ttComma

        if lbMore then:
            Recognise ( ttComma )

procedure TBuildParseTree . BuildParseTree:
    procedure JcfRaiseOuterException ( AOuterException : Exception ):
        raise AOuterException at get_caller_addr ( get_frame ) , get_caller_frame ( get_frame )
    var
        lc : TSourceToken
    try:
        Assert ( fcTokenList <> nil )
        Clear
        { read to end of file necessary?
    liIndex := 0;
    while BufferTokens(liIndex).TokenType <> ttEOF do
    begin
      BufferTokens(liIndex);
      inc(liIndex);
    end; }
        fiTokenIndex := 0
        try:
            RecogniseGoal
        except:
            on E : TEParseError do:
                raise
            else:
                // $ (US): 2021-06-29 13:41:03 $
                //  Do not use CheckNilInstance here. We do not want to hide the original exception.
                lc := self . Root . LastLeaf as TSourceToken
            if Assigned ( lc ) then:
                // $ (US): 2021-06-29 12:05:12 $
                //  Try to recover the last valid token before exception is thrown.
                JcfRaiseOuterException ( TEParseError . Create ( lisMsgUnhandledErrorInSourceCode , lc ) )
            else:
                raise

        { should not have any sections started but not finished }
        Assert ( fcStack . Count = 0 )

        { all tokens should have been processed }
        Assert ( fcTokenList . Count = fcTokenList . CurrentTokenIndex )
    finally:
        fcTokenList . OwnsObjects := True
        fcTokenList . Clear
    fbMadeTree := True

{-------------------------------------------------------------------------------
  recogniser support }

procedure TBuildParseTree . Recognise ( const peTokenTypes : TTokenTypeSet ; const pbKeepTrailingWhiteSpace : Boolean ):

    function DescribeTarget : string:
        Result := '"'
        if peTokenTypes <> [ ] then:
            Result := Result + TokenTypesToString ( peTokenTypes )
        Result := Result + '"'

    var
        lcToken : TSourceToken
    // must accept something
    Assert ( peTokenTypes <> [ ] )

    { read tokens up to and including the specified one.
    Add them to the parse tree at the current growing point  }
    while not fcTokenList . EOF do:
        lcToken := fcTokenList . Extract
        Assert ( lcToken <> nil )

        TopNode . AddChild ( lcToken )
        // the the match must be the first solid token
        if lcToken . TokenType in peTokenTypes then:
            // found it
            Break
        // accept any white space until we find it
        else if not ( lcToken . TokenType in NotSolidTokens ) then:
            raise TEParseError . Create ( Format ( lisMsgUnexpectedTokenExpected , [ lcToken . SourceCode , DescribeTarget ] ) , lcToken )

    Inc ( fiTokenCount )
    GetUI . UpdateGUI ( fiTokenCount , UPDATE_INTERVAL )

    { add trailing white space
    fixes some problems, causes others
    problem is that comments are not well-attached }
    // add trailing white space
    if pbKeepTrailingWhiteSpace then:
        RecogniseNotSolidTokens

procedure TBuildParseTree . Recognise ( const peTokenType : TTokenType ; const pbKeepTrailingWhiteSpace : Boolean = False ):
    Recognise ( [ peTokenType ] , pbKeepTrailingWhiteSpace )

function TBuildParseTree . PushNode ( const peNodeType : TParseTreeNodeType ) : TParseTreeNode:
    Result := TParseTreeNode . Create
    Result . NodeType := peNodeType

    if fcStack . Count > 0 then:
        TopNode . AddChild ( Result )
        Result . Parent := TopNode
    else:
        fcRoot := Result

    fcStack . Push ( Result )

function TBuildParseTree . PopNode : TParseTreeNode:
    Result := fcStack . Pop

function TBuildParseTree . TopNode : TParseTreeNode:
    Result := fcStack . Peek

{a unit / type/var name }

function TBuildParseTree . IdentifierNext ( const peStrictness : TIdentifierStrictness ) : boolean:
    var
        lc : TSourceToken
    lc := fcTokenList . FirstSolidToken
    { We have to admit directives and type names as identifiers. see TestBogusDirectives.pas for the reasons why }
    Result := IsIdentifierToken ( lc , peStrictness )

{-------------------------------------------------------------------------------
  recognisers for the parse tree  top to bottom

  These procs are based on the "Appendix A Object Pascal grammar"
  Found on the Borland Web site
  All the productions should be here, in the same order
}

procedure TBuildParseTree . RecogniseGoal:
    var
        lt : TTokenType
        s : string
    // Goal -> (Program | Package  | Library  | Unit)

    if fcTokenList . Count < 1 then:
        raise TEParseError . Create ( lisMsgNoSourceToParse , nil )

    lt := fcTokenList . FirstSolidTokenType
    if lt = ttUnknown then:
        raise TEParseError . Create ( lisMsgNoSourceToParse , nil )

    WriteStr ( s , lt )
    case lt of:
        ttProgram:
            RecogniseProgram
        ttPackage:
            RecognisePackage
        ttLibrary:
            RecogniseLibrary
        ttUnit:
            RecogniseUnit
        else:
            if Self . IsIncFile then:
                RecogniseInclude
            else:
                RaiseParseError ( Format ( lisMsgExpectedProgramPackageLibraryUnit , [ s ] ) , fcTokenList . FirstSolidToken )

procedure TBuildParseTree . RecogniseProgram:
    // Program -> [PROGRAM Ident ['(' IdentList ')'] ';']  ProgramBlock '.'
    PushNode ( nProgram )

    PushNode ( nUnitHeader )
    Recognise ( ttProgram )

    PushNode ( nUnitName )
    RecogniseDottedName
    PopNode

    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        Recognise ( ttOpenBracket )
        RecogniseIdentList ( False )
        Recognise ( ttCloseBracket )

    if fcTokenList . FirstSolidTokenType = ttSemiColon then:
        Recognise ( ttSemicolon )

    PopNode

    RecogniseProgramBlock
    RecogniseFileEnd

    PopNode

procedure TBuildParseTree . RecogniseUnit:
    // Unit -> UNIT Ident ';' InterfaceSection ImplementationSection InitSection '.'
    PushNode ( nUnit )

    PushNode ( nUnitHeader )
    Recognise ( ttUnit )

    PushNode ( nUnitName )
    RecogniseDottedName
    PopNode

    { unit can be "deprecated platform library" }
    if fcTokenList . FirstSolidTokenType in HintDirectives then:
        RecogniseHintDirectives

    Recognise ( ttSemicolon )
    RecogniseNotSolidTokens
    PopNode

    RecogniseInterfaceSection
    RecogniseImplementationSection
    RecogniseInitSection
    RecogniseFileEnd

    PopNode

procedure TBuildParseTree . RecognisePackage:
    // Package -> PACKAGE Ident ';' [RequiresClause] [ContainsClause] END '.'
    PushNode ( nPackage )

    PushNode ( nUnitHeader )
    Recognise ( ttPackage )

    PushNode ( nUnitName )
    RecogniseDottedName
    PopNode
    Recognise ( ttSemicolon )
    PopNode

    if fcTokenList . FirstSolidTokenType = ttRequires then:
        RecogniseRequiresClause

    if fcTokenList . FirstSolidTokenType = ttContains then:
        RecogniseContainsClause

    Recognise ( ttEnd )
    RecogniseFileEnd

    PopNode

procedure TBuildParseTree . RecogniseLibrary:
    // Library -> LIBRARY Ident ';' ProgramBlock '.'
    PushNode ( nLibrary )

    PushNode ( nUnitHeader )
    Recognise ( ttLibrary )

    PushNode ( nUnitName )
    RecogniseDottedName
    PopNode
    Recognise ( ttSemicolon )
    PopNode

    RecogniseProgramBlock
    RecogniseFileEnd

    PopNode

procedure TBuildParseTree . RecogniseInclude:
    PushNode ( nInclude )

    RecogniseDeclSections
    RecogniseFileEnd

    PopNode

procedure TBuildParseTree . RecogniseFileEnd:
    var
        lcCurrentToken : TSourceToken
    Recognise ( ttDot )

    { delphi accepts anything after the final end }
    while not fcTokenList . EOF do:
        lcCurrentToken := fcTokenList . Extract
        CheckNilInstance ( lcCurrentToken , fcRoot . LastLeaf )
        TopNode . AddChild ( lcCurrentToken )

procedure TBuildParseTree . RecogniseProgramBlock:
    var
        lc : TSourceToken
    // ProgramBlock -> [UsesClause] Block
    // also it seems that the block is optional, can just be the "end" for the file

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    if lc . TokenType = ttUses then:
        RecogniseUsesClause ( True )

    if fcTokenList . FirstSolidTokenType = ttOpenSquareBracket then:
        RecogniseAttributes

    RecogniseBlock ( True )

procedure TBuildParseTree . RecogniseUsesClause ( const pbInFiles : boolean ):
    // recognise comments etc before the uses clause
    RecogniseNotSolidTokens

    // UsesClause -> USES IdentList ';'
    PushNode ( nUses )

    Recognise ( ttUses )

    // IdentList -> Ident/','...
    PushNode ( nIdentList )

    RecogniseNotSolidTokens

    RecogniseUsesItem ( pbInFiles )

    while fcTokenList . FirstSolidTokenType = ttComma do:
        Recognise ( ttComma )
        RecogniseNotSolidTokens
        RecogniseUsesItem ( pbInFiles )

    PopNode

    Recognise ( ttSemicolon )
    RecogniseNotSolidTokens
    PopNode

    RecogniseNotSolidTokens

procedure TBuildParseTree . RecogniseUsesItem ( const pbInFiles : boolean ):
    PushNode ( nUsesItem )

    RecogniseDottedName

    if pbInFiles and ( fcTokenList . FirstSolidTokenType = ttIn ) then:
        Recognise ( ttIn )
        Recognise ( ttQuotedLiteralString )

    RecogniseNotSolidTokens

    PopNode

{ elements in a dotted name are usually just identifiers
  but occasionally are reserved words - e.g. "object" and "type"
  as in "var MyType: System.Type; " or "var pElement: System.Object; "
  }
procedure TBuildParseTree . RecogniseDottedNameElement:
    var
        lcNext : TSourceToken
    lcNext := fcTokenList . FirstSolidToken

    if lcNext = nil then:
        exit

    case lcNext . TokenType of:
        ttObject:
            Recognise ( ttObject )
        ttType:
            Recognise ( ttType )
        ttAmpersand:
            RecognisePossiblyAmpdIdentifier
        else:
            // "Label" is valid here as an identifier even though it is a reserved word
            RecogniseIdentifier ( False , idAny )

procedure TBuildParseTree . RecogniseDottedName:
    RecogniseIdentifier ( False , idStrict )

    while fcTokenList . FirstSolidTokenType = ttDot do:
        Recognise ( ttDot )
        RecogniseDottedNameElement

procedure TBuildParseTree . RecogniseInterfaceSection:
    // InterfaceSection -> INTERFACE [UsesClause] [InterfaceDecl]...

    PushNode ( nInterfaceSection )

    Recognise ( ttInterface , True )

    if fcTokenList . FirstSolidTokenType = ttUses then:
        RecogniseUsesClause ( True )

    RecogniseInterfaceDecls
    RecogniseNotSolidTokens
    PopNode

procedure TBuildParseTree . RecogniseInterfaceDecls:
    { a list of InterfaceDecl sections
    e.g.

      var a,b: integer;
      const b = 3;
      type foo = integer;
      procedure fred;

      NB also threadvar

  }
    while fcTokenList . FirstSolidTokenType in [ ttConst , ttResourceString , ttType , ttVar , ttThreadVar , ttOpenSquareBracket , ttExports , ttOperator , ttProperty , ttGeneric ] + ProcedureWords do:
        RecogniseInterfaceDecl

procedure TBuildParseTree . RecogniseInterfaceDecl:
    var
        lt : TTokenType
    {
   InterfaceDecl
        -> ConstSection
       -> TypeSection
       -> VarSection
       -> ExportedHeading
   }
    PushNode ( nDeclSection )

    lt := fcTokenList . FirstSolidTokenType
    case lt of:
        ttConst , ttResourceString:
            RecogniseConstSection ( false )
        ttType:
            RecogniseTypeSection ( false )
        ttVar , ttThreadvar:
            RecogniseVarSection ( false )
        ttProcedure , ttFunction , ttOperator , ttGeneric:
            RecogniseExportedHeading
        ttOpenSquareBracket:
            RecogniseAttributes
        ttExports:
            RecogniseExportsSection
        ttProperty:
            RecogniseProperty
            Recognise ( ttSemicolon )
        else:
            RaiseParseError ( lisMsgExpectedConstTypeVarProcedureOrFunction , fcTokenList . FirstSolidToken )

    PopNode

    RecogniseNotSolidTokens

procedure TBuildParseTree . RecogniseExportedHeading:
    var
        lt : TTokenType
    { ExportedHeading
     -> ProcedureHeading ';' [Directive]
     -> FunctionHeading ';' [Directive] }

    lt := fcTokenList . FirstSolidTokenType
    case lt of:
        ttProcedure:
            RecogniseProcedureHeading ( False , False )
        ttFunction:
            RecogniseFunctionHeading ( False , False )
        ttOperator:
            RecogniseOperator ( false )
        ttGeneric:
            case fcTokenList . SolidTokenType ( 2 ) of:
                ttProcedure:
                    RecogniseProcedureHeading ( False , False )
                ttFunction:
                    RecogniseFunctionHeading ( False , False )
                ttOperator:
                    RecogniseOperator ( false )
                else:
                    RaiseParseError ( lisMsgExpectedProcedureOrFunction , fcTokenList . FirstSolidToken )
        else:
            RaiseParseError ( lisMsgExpectedProcedureOrFunction , fcTokenList . FirstSolidToken )

    { the ';' is ommited by lazy programmers in some rare occasions}
    if fcTokenList . FirstSolidTokenType = ttSemicolon then:
        Recognise ( ttSemicolon )

procedure TBuildParseTree . RecogniseImplementationSection:
    {
    ImplementationSection -> IMPLEMENTATION
         [UsesClause]
         [DeclSection]...
  }
    PushNode ( nImplementationSection )

    Recognise ( ttImplementation , True )

    if fcTokenList . FirstSolidTokenType = ttUses then:
        RecogniseUsesClause ( True )

    RecogniseDeclSections
    RecogniseNotSolidTokens
    PopNode

procedure TBuildParseTree . RecogniseBlock ( const CanBeJustEnd : boolean = false ):
    var
        lt : TTokenType
    { Block -> [DeclSection] CompoundStmt }
    PushNode ( nBlock )

    lt := fcTokenList . FirstSolidTokenType

    // [DeclSection]
    if lt in ( [ ttGeneric ] + Declarations + ProcedureWords ) then:
        RecogniseDeclSections

    lt := fcTokenList . FirstSolidTokenType

    if lt = ttAsm then:
        RecogniseAsmBlock
    else if CanBeJustEnd and ( lt = ttEnd ) then:
        Recognise ( ttEnd )
    else:
        RecogniseCompoundStmnt

    PopNode

procedure TBuildParseTree . RecogniseDeclSections:
    { a list of Decl sections
    e.g.

      label b;
      var a: integer;
      const b = 3;
      type foo = integer;
      procedure fred;
      class procedure TFoo.bar;

  }
    while fcTokenList . FirstSolidTokenType in [ ttClass , ttGeneric ] + Declarations + ProcedureWords do:
        RecogniseDeclSection

procedure TBuildParseTree . RecogniseDeclSection:
    var
        lt : TTokenType
    PushNode ( nDeclSection )
    {
   DeclSection
     -> LabelDeclSection
     -> ConstSection
     -> TypeSection
     -> VarSection
     -> ProcedureDeclSection
   }

    lt := fcTokenList . FirstSolidTokenType
    case lt of:
        ttLabel:
            RecogniseLabelDeclSection
        ttConst , ttResourceString:
            RecogniseConstSection ( false )
        ttType:
            RecogniseTypeSection ( false )
        ttVar , ttThreadvar:
            RecogniseVarSection ( false )
        ttProcedure , ttFunction , ttConstructor , ttDestructor , ttClass , ttOperator , ttGeneric:
            RecogniseProcedureDeclSection
        ttExports:
            RecogniseExportsSection
        ttProperty:
            RecogniseProperty
            Recognise ( ttSemicolon )
        else:
            RaiseParseError ( lisMsgExpectedLabelConstTypeVarProcedureOrFunction , fcTokenList . FirstSolidToken )

    PopNode

    RecogniseNotSolidTokens

procedure TBuildParseTree . RecogniseLabelDeclSection:
    {
    LabelDeclSection -> LABEL LabelId
    this grammer can't be right. Can be mutiple labels and must have semicolon

    e.g.
      Label foo, bar, fish;

    code below is more flexible
  }

    PushNode ( nLabelDeclSection )
    Recognise ( ttLabel )

    // almost a RecogniseIdentList, but not quite. also numbers allowed
    PushNode ( nIdentList )

    RecogniseLabel

    while fcTokenList . FirstSolidTokenType = ttComma do:
        Recognise ( ttComma )
        RecogniseLabel

    PopNode

    Recognise ( ttSemicolon )

    PopNode

procedure TBuildParseTree . RecogniseLabel:
    if fcTokenList . FirstSolidTokenType = ttNumber then:
        Recognise ( ttNumber )
    else:
        // no unit qualifier
        RecogniseIdentifier ( False , idAllowDirectives )

procedure TBuildParseTree . RecogniseConstSection ( const pbNestedInClass : Boolean ):
    var
        leFirstTokenType : TTokenType
    {
    ConstSection -> CONST (ConstantDecl ';')...
  }
    PushNode ( nConstSection )
    Recognise ( [ ttConst , ttResourceString ] )

    while ( fcTokenList . FirstSolidWordType in IdentifierTypes ) do:
        RecogniseConstantDecl
        Recognise ( ttSemicolon )

        // #Trident# If const is nested inside a class, a visibility designator
        // ("private" for exemple) can be written after.
        // So, inside a class, no wtReservedWordDirective allowed
        leFirstTokenType := fcTokenList . FirstSolidTokenType
        if pbNestedInClass then:
            if leFirstTokenType in ( ClassVisibility + [ ttStrict ] ) then:
                break
            if leFirstTokenType in [ ttClass , ttVar , ttThreadVar , ttConst , ttFunction , ttProcedure , ttOperator , ttConstructor , ttDestructor , ttProperty , ttCase ] then:
                break
        else:
            if ( fcTokenList . FirstSolidTokenType = ttGeneric ) and ( fcTokenList . SolidTokenType ( 2 ) in [ ttFunction , ttProcedure , ttOperator ] ) then:
                break

        // can be followed by an operator decl in FreePascal
        if leFirstTokenType = ttOperator then:
            break
    RecogniseNotSolidTokens
    PopNode

procedure TBuildParseTree . RecogniseConstantDecl:
    var
        lt : TTokenType
    {
  ConstantDecl
    -> Ident '=' ConstExpr
    -> Ident ':' TypeId '=' TypedConstant

    TypeID is too simplistic -
    can be, for e.g.

    "const foo: array[1..3] of integer = (1,2,3);"
    or "const recs: array[1..3] of TSomeRecord = ( (... "
  }

    PushNode ( nConstDecl )

    RecogniseIdentifier ( False , idAllowDirectives )

    lt := fcTokenList . FirstSolidTokenType
    if lt = ttEquals then:
        Recognise ( ttEquals )
        RecogniseConstantExpression
    else if lt = ttColon then:
        Recognise ( ttColon )
        //RecogniseTypeId;
        RecogniseType
        Recognise ( ttEquals )
        RecogniseTypedConstant
    else:
        RaiseParseError ( lisMsgExpectedEqualsOrColon , fcTokenList . FirstSolidToken )

    { can be deprecated library platform }
    RecogniseHintDirectives

    PopNode

procedure TBuildParseTree . ChangeFirstSolidTokenType ( peNewTokenType : TTokenType ):
    var
        lc : TSourceToken
    lc := fcTokenList . FirstSolidToken
    if lc <> nil then:
        lc . TokenType := peNewTokenType

function TBuildParseTree . IsEndOfTypeSection : Boolean:
    Result := ( fcTokenList . FirstSolidTokenType in ( ClassVisibility + [ ttStrict , ttClass , ttVar , ttThreadVar , ttConst , ttFunction , ttProcedure , ttOperator , ttConstructor , ttDestructor , ttProperty , ttCase ] ) )

procedure TBuildParseTree . RecogniseTypeSection ( const pbNestedInCLass : Boolean ):
    var
        lc : TSourceToken
    {
  TypeSection -> TYPE (TypeDecl ';')...
  }
    PushNode ( nTypeSection )
    Recognise ( ttType )

    { In Delphi.Net, the type can be preceeded by an attribute in '[ ]' }
    lc := fcTokenList . FirstSolidToken
    while ( lc <> nil ) and ( ( lc . WordType in IdentifierTypes ) or TypePastAttributes ) do:
        { Can be an empty nested type section
     TFoo=class
     public
       type          // empty nested type section
       public
       procedure Bar;
     end;
    }
        if pbNestedInClass and IsEndOfTypeSection then:
            break

        RecogniseTypeDecl

        if pbNestedInClass then:
            if IsEndOfTypeSection then:
                break
        else:
            if ( fcTokenList . FirstSolidTokenType = ttGeneric ) and ( fcTokenList . SolidTokenType ( 2 ) in [ ttFunction , ttProcedure , ttOperator ] ) then:
                break
        lc := fcTokenList . FirstSolidToken
    RecogniseNotSolidTokens
    PopNode

// are there attribute(s) followed by a type name?
function TBuildParseTree . TypePastAttributes : boolean:
    var
        lc : TSourceToken
        i : integer

    procedure AdvanceToSolid:
        while ( lc <> nil ) and ( not lc . IsSolid ) do:
            inc ( i )
            lc := fcTokenList . SourceTokens [ i ]

    i := fcTokenList . CurrentTokenIndex
    repeat:
        lc := fcTokenList . SourceTokens [ i ]
        AdvanceToSolid
        if ( lc = nil ) or ( lc . TokenType <> ttOpenSquareBracket ) then:
            Exit ( False )
        while ( lc <> nil ) and ( lc . TokenType <> ttCloseSquareBracket ) do:
            Inc ( i )
            lc := fcTokenList . SourceTokens [ i ]
        Inc ( i )
        lc := fcTokenList . SourceTokens [ i ]
        if lc = nil then:
            Exit ( False )
        AdvanceToSolid
    until ( lc = nil ) or ( lc . TokenType <> ttOpenSquareBracket )
    Result := ( lc <> nil ) and ( lc . WordType in IdentifierTypes )

procedure TBuildParseTree . RecogniseTypeHelper:
    PushNode ( nClassType )
    Recognise ( [ ttType , ttRecord ] )
    Recognise ( ttHelper )
    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        Recognise ( ttOpenBracket )
        RecogniseIdentifier ( True , idStrict )
        Recognise ( ttCloseBracket )
    Recognise ( ttFor )
    RecogniseIdentifier ( True , idStrict )
    RecogniseClassBody ( False )
    Recognise ( ttEnd )
    RecogniseHintDirectives
    PopNode

procedure TBuildParseTree . RecogniseTypeDecl:
    {
  TypeDecl -> Ident '=' Type
     -> Ident '=' RestrictedType

  Need a semicolon
  }

    PushNode ( nTypeDecl )

    //Recognise generic keyword (for fpc)
    if ( fcTokenList . FirstSolidTokenType = ttGeneric ) then:
        Recognise ( ttGeneric )

    // Delph.Net Attribute?
    if ( fcTokenList . FirstSolidTokenType = ttOpenSquareBracket ) then:
        RecogniseAttributes

    RecogniseIdentifier ( False , idAllowDirectives )
    if fcTokenList . FirstSolidTokenType = ttLessThan then:
        // generic type decl
        RecogniseGenericType

    Recognise ( ttEquals )

    repeat:

        //Recognise type helper (for fpc)
        if ( fcTokenList . FirstSolidTokenType in [ ttType , ttRecord ] ) and ( fcTokenList . SolidToken ( 2 ) . TokenType = ttHelper ) then:
            RecogniseTypeHelper

        // type or restricted type
        else if ( fcTokenList . FirstSolidTokenType in [ ttObject , ttClass , ttInterface , ttDispInterface ] ) then:
            RecogniseRestrictedType
        else:
            RecogniseType

        if fcTokenList . FirstSolidTokenType = ttLessThan then:
            RecogniseGenericType

        if fcTokenList . FirstSolidTokenType = ttIs then:
            Recognise ( ttIs )
            Recognise ( ttNested )

        // the type can be deprecated or another hint directive
        if IsProcedureHintOrDirective then:
            RecogniseHintDirectives

        if fcTokenList . FirstSolidTokenType <> ttDot then:
            break
        Recognise ( ttDot )

    until false

    Recognise ( ttSemicolon )

    PopNode

const
    CONST_GENERIC_TOKENS = [ ttAt , ttOpenBracket , ttOpenSquareBracket , ttIdentifier , ttPlus , ttMinus , ttNot , ttNumber , ttQuotedLiteralString , ttNil , ttTrue , ttFalse ]

function TBuildParseTree . GenericAhead : boolean:
    var
        liTokenIndex : integer
        lcToken : TSourceToken
        lbMustBeCommaOrGreaterThan : boolean
    Result := false
    // generics follow the pattern "< typeid >" or  "< typeid, typeid >"
    if fcTokenList . FirstSolidTokenType <> ttLessThan then:
        exit
    liTokenIndex := 2
    lbMustBeCommaOrGreaterThan := false
    while True do:
        lcToken := fcTokenList . SolidToken ( liTokenIndex )
        if lcToken = nil then:
            exit
        // alternating id and comma
        if not lbMustBeCommaOrGreaterThan then:
            // should be id
            while true do:
                //Unit1.Id1.id2
                if ( lcToken . WordType <> wtBuiltInType ) and ( not IsIdentifierToken ( lcToken , idAny ) ) and ( not ( lcToken . TokenType in CONST_GENERIC_TOKENS ) ) then:
                    break
                lcToken := fcTokenList . SolidToken ( liTokenIndex + 1 )
                if lcToken = nil then:
                    exit
                if lcToken . TokenType = ttDot then:
                    inc ( liTokenIndex , 2 )
                    lcToken := fcTokenList . SolidToken ( liTokenIndex )
                    if lcToken = nil then:
                        exit
                else:
                    break
        else:
            // should be comma or end with ">"
            if lcToken . TokenType = ttGreaterThan then:
                Exit ( true )
            else if lcToken . TokenType = ttLessThan then:
                Exit ( True )
            // looks like a nested generic
            else if lcToken . TokenType <> ttComma then:
                break
        inc ( liTokenIndex )
        lbMustBeCommaOrGreaterThan := not lbMustBeCommaOrGreaterThan
    // while

const
    ConstraintTokens = [ ttClass , ttRecord , ttConstructor , ttInterface , ttObject ]

procedure TBuildParseTree . RecogniseGenericType:
    var
        lbHasConst : boolean
        lbIsGenericType : boolean

    procedure RecogniseP:
        var
            liNestLevel : integer
        if fcTokenList . FirstSolidTokenType = ttConst then:
            Recognise ( ttConst )
            lbHasConst := True
        if lbHasConst = False then:
            //can be a expresion like    h: specialize TNames<[Blaise,Pascal]>;
            lbisGenericType := ( fcTokenList . FirstSolidTokenType = ttIdentifier ) and ( fcTokenList . SolidTokenType ( 2 ) = ttLessThan )
            //is generic type
            if CheckSpecialize ( False ) then:
                lbIsGenericType := true
            if ( fcTokenList . FirstSolidTokenType in CONST_GENERIC_TOKENS ) and ( not lbIsGenericType ) then:
                //hack. recognise tokens until ; , or >
                liNestLevel := 0
                while ( liNestLevel > 0 ) or ( not ( fcTokenList . FirstTokenType in [ ttComma , ttGreaterThan , ttSemiColon , ttGreaterThanOrEqual , ttShr_gg ] ) ) do:
                    if fcTokenList . FirstTokenType in [ ttOpenSquareBracket , ttOpenBracket ] then:
                        Inc ( liNestLevel )
                    if fcTokenList . FirstTokenType in [ ttCloseSquareBracket , ttCloseBracket ] then:
                        Dec ( liNestLevel )
                    Recognise ( fcTokenList . FirstTokenType )
                    if fcTokenList . EOF then:
                        raise TEParseError . Create ( lisMsgUnexpectedEOF , nil )
            else:
                RecogniseType
        else:
            // generic procedure Test4<T, const F:specialize TTest<T>>(A: T);
            if ( fcTokenList . FirstSolidTokenType = ttIdentifier ) and ( fcTokenList . SolidTokenType ( 2 ) = ttColon ) then:
                recognise ( ttIdentifier )
                recognise ( ttColon )
            RecogniseType
            if fcTokenList . FirstSolidTokenType = ttColon then:
                RecogniseGenericConstraints

    PushNode ( nGeneric )

    // angle brackets
    Recognise ( ttLessThan )

    while True do:
        lbHasConst := False
        PushNode ( nType )
        RecogniseP
        // more types after commas
        while fcTokenList . FirstSolidTokenType = ttComma do:
            Recognise ( ttComma )
            RecogniseP

        if fcTokenList . FirstSolidTokenType = ttColon then:
            RecogniseGenericConstraints
        if fcTokenList . FirstSolidTokenType <> ttSemiColon then:
            PopNode
            break
        Recognise ( ttSemiColon )
        PopNode

    if fcTokenList . FirstSolidTokenType = ttGreaterThanOrEqual then:
        // the tokenizer got it wrong - e.g "TTestNullable<T:Record>=Class"
        // this is the same as TTestNullable<T:Record> =Class
        RecogniseWhiteSpace
        SplitGreaterThanOrEqual

    if fcTokenList . FirstSolidTokenType = ttShr_gg then:
        // >> operator
        RecogniseWhiteSpace
        SplitShr_gg

    Recognise ( ttGreaterThan )

    PopNode

procedure TBuildParseTree . RecogniseGenericConstraints:
    // restriction on the generic type. Colon followed by the constraint
    Recognise ( ttColon )

    RecogniseGenericConstraint

    // optionally more constraints seperated by commas
    while fcTokenList . FirstSolidTokenType = ttComma do:
        Recognise ( ttComma )
        RecogniseGenericConstraint

procedure TBuildParseTree . RecogniseGenericConstraint:
    // one of a small set of constraints - class, record, constructor
    if fcTokenList . FirstSolidTokenType in ConstraintTokens then:
        Recognise ( ConstraintTokens )
    else:
        // can be a class name
        RecogniseIdentifier ( true , idAny )
        // and the class can be generic
        if fcTokenList . FirstSolidTokenType = ttLessThan then:
            RecogniseGenericType

procedure TBuildParseTree . SplitGreaterThanOrEqual:
    var
        liIndex : integer
        lcNewToken : TSourceToken
        fsFileName : string
    if fcTokenList . FirstTokenType = ttGreaterThanOrEqual then:
        liIndex := fcTokenList . CurrentTokenIndex
        fsFileName := fcTokenList . SourceTokens [ liIndex ] . FileName

        fcTokenList [ liIndex ] . Free
        //the list not owns the objects
        fcTokenList . Delete ( liIndex )

        lcNewToken := TSourceToken . Create ( )
        lcNewToken . FileName := fsFileName
        lcNewToken . SourceCode := '>'
        lcNewToken . TokenType := ttGreaterThan

        fcTokenList . Insert ( liIndex , lcNewToken )

        lcNewToken := TSourceToken . Create ( )
        lcNewToken . FileName := fsFileName
        lcNewToken . SourceCode := '='
        lcNewToken . TokenType := ttEquals

        fcTokenList . Insert ( liIndex + 1 , lcNewToken )

procedure TBuildParseTree . SplitShr_gg:
    var
        liIndex : integer
        lcNewToken : TSourceToken
        fsFileName : string
    if fcTokenList . FirstTokenType = ttShr_gg then:
        liIndex := fcTokenList . CurrentTokenIndex
        fsFileName := fcTokenList . SourceTokens [ liIndex ] . FileName

        fcTokenList [ liIndex ] . Free
        //the list not owns the objects
        fcTokenList . Delete ( liIndex )

        lcNewToken := TSourceToken . Create ( )
        lcNewToken . FileName := fsFileName
        lcNewToken . SourceCode := '>'
        lcNewToken . TokenType := ttGreaterThan

        fcTokenList . Insert ( liIndex , lcNewToken )

        lcNewToken := TSourceToken . Create ( )
        lcNewToken . FileName := fsFileName
        lcNewToken . SourceCode := '>'
        lcNewToken . TokenType := ttGreaterThan

        fcTokenList . Insert ( liIndex + 1 , lcNewToken )

{ helper proc for RecogniseTypedConstant
  need to distinguish
  "expr" from "(expr, expr)"
  note that expr can -> (expr)
  so we need to notice the comma
  is there a semicolon first or a comma

  Array of records can be "((f: 1), (f: 2))"
    or in Delphi mode     "[(f: 1), (f: 2)]"
  and if it is an array with one element then it is "((f: x))"

  Is  more deeply nested comma valid in non-array expressions?
}

function TBuildParseTree . ArrayConstantNext : boolean:
    var
        liIndex : integer
        liBracketLevel : integer
        liMaxBracketLevel : integer
        tt : TTokenType
    Result := False

    if not ( fcTokenList . FirstSolidTokenType in [ ttOpenBracket , ttOpenSquareBracket ] ) then:
        exit

    liBracketLevel := 0
    liMaxBracketLevel := 0
    liIndex := fcTokenList . CurrentTokenIndex
    // scan past the open brackets
    while fcTokenList . SourceTokens [ liIndex ] . TokenType in [ ttOpenBracket , ttOpenSquareBracket ] do:
        Inc ( liIndex )
        Inc ( liBracketLevel )
        Inc ( liMaxBracketLevel )
    Inc ( liIndex )

    // look forward to find the first comma or semicolon
    while True do:
        if liIndex >= fcTokenList . Count then:
            break

        tt := fcTokenList . SourceTokens [ liIndex ] . TokenType

        if tt in [ ttOpenBracket , ttOpenSquareBracket ] then:
            Inc ( liBracketLevel )
            Inc ( liMaxBracketLevel )
        else if tt in [ ttCloseBracket , ttCloseSquareBracket ] then:
            Dec ( liBracketLevel )
        else if ( tt = ttComma ) then:
            // and (liBracketLevel = 1) then
            Result := True
            break
        else if ( tt = ttSemicolon ) and ( liBracketLevel = 0 ) then:
            Result := False
            break
        { if we get an semicolon at bracket level 2, it means an array of records
        e.g.
          Const MyFooRecArray = ((x: 2; y:3), (x: 5; y: 6)); }
        else if ( tt = ttSemicolon ) and ( liBracketLevel = 2 ) then:
            Result := True
            break

        Inc ( liIndex )

        if ( liBracketLevel = 0 ) then:
            Result := liMaxBracketLevel >= 2
            break

procedure TBuildParseTree . RecogniseTypedConstant:
    { TypedConstant -> (ConstExpr | ArrayConstant | RecordConstant)

   How to tell these apart?

   The record constant must start with open brackets, a field name followed by a colon,
   e.g.   "AREC: TMap = (s1: 'Foo'; i1: 1; i2: 4);"
    No complexity is permitted here. All that can vary is the names

    Array and normal constants are trickier, as both can start with an
    arbitrary number of open brackets
    a normal constant is an expression, and an array constant is a
    bracketed comma-sperated list of them
    You can't look for the word 'array' in the just-parsed text
    as an alias type could be used
   }
    if ( fcTokenList . FirstSolidTokenType in [ ttOpenBracket , ttOpenSquareBracket ] ) and ( fcTokenList . SolidWordType ( 2 ) in IdentifierTypes ) and ( fcTokenList . SolidTokenType ( 3 ) = ttColon ) then:
        RecogniseRecordConstant
    else if ( ArrayConstantNext ) then:
        RecogniseArrayConstant
    else:
        RecogniseConstantExpression

procedure TBuildParseTree . RecogniseArrayConstant:
    // ArrayConstant -> '(' TypedConstant/','... ')'

    PushNode ( nArrayConstant )

    Recognise ( [ ttOpenBracket , ttOpenSquareBracket ] )

    while True do:
        RecogniseTypedConstant
        // range   x..y
        if fcTokenList . FirstSolidTokenType = ttDoubleDot then:
            Recognise ( ttDoubleDot )
            RecogniseTypedConstant
        if ( fcTokenList . FirstSolidTokenType <> ttComma ) then:
            break
        Recognise ( ttComma )

    Recognise ( [ ttCloseBracket , ttCloseSquareBracket ] )

    PopNode

procedure TBuildParseTree . RecogniseRecordConstant:
    // RecordConstant -> '(' RecordFieldConstant/';'... ')'

    PushNode ( nRecordConstant )

    Recognise ( ttOpenBracket )

    RecogniseRecordFieldConstant
    while ( fcTokenList . FirstSolidTokenType = ttSemicolon ) do:
        Recognise ( ttSemicolon )

        if fcTokenList . FirstSolidTokenType = ttCloseBracket then:
            break

        RecogniseRecordFieldConstant

    Recognise ( ttCloseBracket )
    PopNode

procedure TBuildParseTree . RecogniseRecordFieldConstant:
    // RecordFieldConstant -> Ident ':' TypedConstant

    PushNode ( nRecordFieldConstant )

    RecogniseIdentifier ( False , idAllowDirectives )
    Recognise ( ttColon )
    RecogniseTypedConstant

    PopNode

procedure TBuildParseTree . RecogniseType:
    var
        lc , lc2 : TSourceToken
    {
  Type
    -> TypeId
    -> SimpleType
    -> StrucType
    -> PointerType
    -> StringType
    -> ProcedureType
    -> VariantType
    -> ClassRefType

    NB: const can be a psuedo-type in params
    e.g. "procedure fred(foo: const);"
  }

    PushNode ( nType )

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    lc2 := fcTokenList . SolidToken ( 2 )

    if CheckSpecialize ( True ) then:
        RecogniseType
    else:

        if ( lc . TokenType = ttType ) then:
            { this can be a prefix. See help under "Declaring types".
      an e.g. is in TestDeclarations.pas }
            Recognise ( ttType )

        { Adem Baba - used case for speed
      not sure this is faster. But it does avoid mixing tokentypes in the conditionals}
        case lc . TokenType of:
            ttConst:
                Recognise ( ttConst )
            ttReal48 , ttReal , ttSingle , ttDouble , ttExtended , ttCurrency , ttComp , ttShortInt , ttSmallInt , ttInteger , ttByte , ttLongInt , ttInt64 , ttWord , ttBoolean , ttByteBool , ttWordBool , ttLongBool , ttChar , ttWideChar , ttLongWord , ttPChar , ttCardinal , ttNativeInt , ttNativeUInt , ttInt8 , ttInt16 , ttInt32 , ttUInt8 , ttUInt16 , ttUInt32 , ttUInt64 , ttAnsiChar , ttUnicodeChar , ttPAnsiChar , ttPUnicodeChar , ttPWideChar , ttPByte , ttPShortString:
                RecogniseSimpleType
            {RealTypes + OrdTypes}
            ttOpenBracket:
                RecogniseSimpleType
            {enumerated types}
            ttPacked:
                CheckNilInstance ( lc2 , fcRoot . LastLeaf )

                // packed can be applied to class types and to structured types (e.g. records)
                if lc2 . TokenType = ttClass then:
                    RecogniseClassType
                else if lc2 . TokenType = ttObject then:
                    RecogniseObjectType
                else:
                    RecogniseStrucType

            ttArray , ttSet , ttFile , ttRecord:
                RecogniseStrucType
            ttHat:
                RecognisePointerType
            ttString , ttAnsiString , ttWideString , ttShortString , ttUnicodeString , ttUtf8String , ttUtf16String , ttRawByteString:
                RecogniseStringType
            {StringWords}
            ttProcedure , ttFunction:
                RecogniseProcedureType
            ttVariant , ttOleVariant:
                RecogniseVariantType
            {VariantTypes}
            else:
                CheckNilInstance ( lc2 , fcRoot . LastLeaf )

                if ( lc . TokenType = ttClass ) and ( lc2 . TokenType = ttOf ) then:
                    RecogniseClassRefType
                else if ( lc . TokenType = ttReference ) and ( lc2 . TokenType = ttTo ) then:
                    RecogniseMethodReferenceType
                else if ( lc . WordType in IdentifierTypes ) or ( lc . TokenType = ttAmpersand ) then:
                    { could be a subrange on an enum,
        e.g. "clBlue .. clBlack".
        NB: this can also be Low(Integer) .. High(Integer)
        or <expr> .. <expr>
        }
                    if SubrangeTypeNext then:
                        RecogniseSubRangeType
                    else:
                        // some previously declared type that this simple prog does not know of
                        RecogniseTypeId
                else:
                    RecogniseSimpleType
    PopNode

function TBuildParseTree . SubrangeTypeNext : boolean:
    var
        lc : TSourceToken
    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    result := AnsiSameText ( lc . SourceCode , 'Low' ) or ( fcTokenList . SolidTokenType ( 2 ) = ttDoubleDot )

    {

 - not needed
var
  liIndex: integer;
  leType: TTokenType;
begin
  liIndex := fcTokenList.CurrentTokenIndex;

  // which comes first, a ".." or a ";"

  Result := False;


  while True do
  begin
    if liIndex >= fcTokenList.Count then
      break;

    leType := fcTokenList.SourceTokens[liIndex].TokenType;

    if leType = ttSemicolon then
      break;

    if leType = ttDoubleDot then
    begin
      Result := True;
      break;
    end;


    inc(liIndex);
  end;
  }

procedure TBuildParseTree . RecogniseRestrictedType:
    var
        lt : TTokenType
    {
  RestrictedType
    -> ObjectType
    -> ClassType
    -> InterfaceType
  }

    PushNode ( nRestrictedType )

    lt := fcTokenList . FirstSolidTokenType
    case lt of:
        ttObject:
            RecogniseObjectType
        ttClass:
            RecogniseClassType
        ttInterface , ttDispInterface:
            RecogniseInterfaceType
        else:
            RaiseParseError ( lisMsgExpectedObjectClassOrInterface , fcTokenList . FirstSolidToken )

    PopNode

procedure TBuildParseTree . RecogniseClassRefType:
    // ClassRefType -> CLASS OF TypeId

    Recognise ( ttClass )
    Recognise ( ttOf )
    RecogniseTypeId

procedure TBuildParseTree . RecogniseSimpleType:
    var
        lc : TSourceToken
    // SimpleType -> (OrdinalType | RealType)

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    if lc . TokenType in RealTypes then:
        RecogniseRealType
    else:
        RecogniseOrdinalType

procedure TBuildParseTree . RecogniseRealType:
    { RealType
     -> REAL48
     -> REAL
     -> SINGLE
     -> DOUBLE
     -> EXTENDED
     -> CURRENCY
     -> COMP
  }
    Recognise ( RealTypes )

procedure TBuildParseTree . RecogniseOrdinalType:
    var
        lc : TSourceToken
    // OrdinalType -> (SubrangeType | EnumeratedType | OrdIdent)

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    if lc . TokenType = ttOpenBracket then:
        RecogniseEnumeratedType
    else if lc . TokenType in OrdTypes then:
        RecogniseOrdIdent
    else:
        RecogniseSubRangeType

procedure TBuildParseTree . RecogniseOrdIdent:
    {
   OrdIdent
     -> SHORTINT
     -> SMALLINT
     -> INTEGER
     -> BYTE
     -> LONGINT
     -> INT64
     -> WORD
     -> BOOLEAN
     -> CHAR
     -> WIDECHAR
     -> LONGWORD
     -> PCHAR
    }
    Recognise ( OrdTypes )

procedure TBuildParseTree . RecogniseVariantType:
    {
    VariantType
      -> VARIANT
      -> OLEVARIANT
  }

    Recognise ( VariantTypes )

procedure TBuildParseTree . RecogniseSubrangeType:
    { SubrangeType -> ConstExpr '..' ConstExpr
    this fails when an array is indexed on an entire type, eg
    'BoolArray: array[Boolean] of Boolean;'
  }
    PushNode ( nSubrangeType )

    RecogniseConstantExpression
    if fcTokenList . FirstSolidTokenType = ttDoubleDot then:
        Recognise ( ttDoubleDot )

        { recognising any expr is a bad idea here, as "a = 3" is an expression
      and we want this to end with a '='
      this could be "const ValidCharSet: set of 'A'..'z' = ['A'..'Z','a'..'z'];"

       }
        RecogniseExpr ( False )

    PopNode

procedure TBuildParseTree . RecogniseEnumeratedType:
    // EnumeratedType -> '(' IdentList ')'
    PushNode ( nEnumeratedType )

    Recognise ( ttOpenBracket )
    RecogniseIdentList ( False )
    Recognise ( ttCloseBracket )

    PopNode

procedure TBuildParseTree . RecogniseStringType:
    {
    StringType
      -> STRING
       -> ANSISTRING
       -> WIDESTRING
       -> STRING '[' ConstExpr ']'
   }

    if fcTokenList . FirstSolidTokenType = ttString then:
        Recognise ( ttString )
        if fcTokenList . FirstSolidTokenType = ttOpenSquareBracket then:
            // e.g. var f = String[30];
            Recognise ( ttOpenSquareBracket )
            RecogniseConstantExpression
            Recognise ( ttCloseSquareBracket )

    else:
        Recognise ( StringWords )

//Recognise specialize keyword in type definition (for fpc)
procedure TBuildParseTree . RecogniseSpecializeType:
    Recognise ( ttSpecialize )
    RecogniseType

procedure TBuildParseTree . RecogniseStrucType:
    var
        lt : TTokenType
    // StrucType -> [PACKED] (ArrayType | SetType | FileType | RecType)

    if fcTokenList . FirstSolidTokenType = ttPacked then:
        Recognise ( ttPacked )

    lt := fcTokenList . FirstSolidTokenType
    case lt of:
        ttArray:
            RecogniseArrayType
        ttSet:
            RecogniseSetType
        ttFile:
            RecogniseFileType
        ttRecord:
            RecogniseRecordType
        else:
            RaiseParseError ( lisMsgExpectedArraySetFileOrRecordType , fcTokenList . FirstSolidToken )

procedure TBuildParseTree . RecogniseArrayType:
    var
        lcType : TTokenType
    // ArrayType -> ARRAY ['[' OrdinalType/','... ']'] OF Type
    PushNode ( nArrayType )

    Recognise ( ttArray )

    if fcTokenList . FirstSolidTokenType = ttOpenSquarebracket then:
        Recognise ( ttOpenSquareBracket )

        { Maybe just empty bracket with comma inside
      Possible syntaxes for dotNET dynamic array :
       -> array[]
       -> array[,]
       -> array[x,e]
    }
        while fcTokenList . FirstSolidTokenType = ttComma do:
            Recognise ( ttComma )

        lcType := fcTokenList . FirstSolidTokenType
        if lcType = ttCloseSquareBracket then:
            // Delphi.net can have dynamic arrays
        else:
            RecogniseOrdinalType
            while fcTokenList . FirstSolidTokenType = ttComma do:
                Recognise ( ttComma )
                RecogniseOrdinalType

        Recognise ( ttCloseSquareBracket )

    Recognise ( ttOf )
    RecogniseType

    PopNode

procedure TBuildParseTree . RecogniseRecordType:
    var
        lcType : TTokenType
    {
    RecType -> RECORD [FieldList] END

    Also in Delphi.net it can be a forward declaration e.g.
      "TRecord1 = record;"
  }

    PushNode ( nRecordType )

    Recognise ( ttRecord )

    lcType := fcTokenList . FirstSolidTokenType

    if lcType = ttSemiColon then:

    else:
        RecogniseRecordBody
        Recognise ( ttEnd )
        if fcTokenList . FirstSolidTokenType = ttAlign then:
            Recognise ( ttAlign )
            RecogniseConstantExpression

    RecogniseHintDirectives

    PopNode

procedure TBuildParseTree . RecogniseRecordBody:
    var
        lcNextToken : TSourceToken
    lcNextToken := fcTokenList . FirstSolidToken
    CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )

    if lcNextToken . TokenType = ttEnd then:
        exit

    RecogniseFieldList

    lcNextToken := fcTokenList . FirstSolidToken
    CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )

    { delphi.net records can have public and private parts }
    while lcNextToken . TokenType in ClassVisibility + [ ttStrict , ttClass ] do:
        PushNode ( nClassVisibility )
        RecogniseClassVisibility
        RecogniseFieldList
        PopNode

        lcNextToken := fcTokenList . FirstSolidToken
        CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )

{ recognise the fields of a record }
procedure TBuildParseTree . RecogniseFieldList:
    var
        lcNextToken : TSourceToken
        lcVarSection : boolean
    // FieldList ->  FieldDecl/';'... [VariantSection] [';']
    lcNextToken := fcTokenList . FirstSolidToken
    CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )

    while not ( lcNextToken . TokenType in [ ttEnd , ttCase , ttCloseBracket , ttStrict ] + ClassVisibility ) do:
        case lcNextToken . TokenType of:
            ttProcedure:
                RecogniseProcedureHeading ( False , False )
            ttFunction:
                RecogniseFunctionHeading ( False , False )
            ttConstructor:
                RecogniseConstructorHeading ( True )
            ttDestructor:
                RecogniseDestructorHeading ( True )
            ttClass:
                lcVarSection := fcTokenList . SolidTokenType ( 2 ) in [ ttVar , ttThreadVar ]
                RecogniseRecordStaticItem
                if lcVarSection then:
                    lcNextToken := fcTokenList . FirstSolidToken
                    CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )
                    continue
            ttProperty:
                RecogniseProperty
            // nested types.
            ttType:
                RecogniseTypeSection ( true )
                lcNextToken := fcTokenList . FirstSolidToken
                CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )
                continue
            ttVar , ttThreadVar:
                RecogniseVarSection ( True )
                lcNextToken := fcTokenList . FirstSolidToken
                CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )
                continue
            ttConst:
                RecogniseConstSection ( true )
                lcNextToken := fcTokenList . FirstSolidToken
                CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )
                continue
            else:
                RecogniseFieldDecl

        lcNextToken := fcTokenList . FirstSolidToken
        CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )

        if lcNextToken . TokenType = ttSemicolon then:
            Recognise ( ttSemicolon )
            lcNextToken := fcTokenList . FirstSolidToken
            CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )
        else:
            Break

    if lcNextToken . TokenType = ttCase then:
        RecogniseVariantSection
        lcNextToken := fcTokenList . FirstSolidToken
        CheckNilInstance ( lcNextToken , fcRoot . LastLeaf )

    if lcNextToken . TokenType = ttSemicolon then:
        Recognise ( ttSemicolon )

procedure TBuildParseTree . RecogniseRecordStaticItem:
    var
        lcNextItem : TSourceToken
    lcNextItem := fcTokenList . SolidToken ( 2 )
    CheckNilInstance ( lcNextItem , fcRoot . LastLeaf )

    case lcNextItem . TokenType of:
        ttOperator:
            RecogniseClassOperator ( False )
        ttProcedure:
            PushNode ( nProcedureDecl )
            RecogniseProcedureHeading ( false , false )
            PopNode
        ttFunction:
            PushNode ( nFunctionDecl )
            RecogniseFunctionHeading ( false , false )
            PopNode
        ttConstructor:
            PushNode ( nConstructorDecl )
            RecogniseConstructorHeading ( true )
            PopNode
        ttDestructor:
            PushNode ( nDestructorDecl )
            RecogniseDestructorHeading ( true )
            PopNode
        ttProperty:
            PushNode ( nProperty )
            RecogniseProperty
            PopNode
        ttVar , ttThreadVar:
            RecogniseVarSection ( true )

procedure TBuildParseTree . RecogniseFieldDecl:
    // FieldDecl -> IdentList ':' Type
    PushNode ( nFieldDeclaration )

    RecogniseIdentList ( False )
    Recognise ( ttColon )
    RecogniseType

    RecogniseHintDirectives

    PopNode

procedure TBuildParseTree . RecogniseVariantSection:
    PushNode ( nRecordVariantSection )

    // VariantSection -> CASE [Ident ':'] TypeId OF RecVariant/';'...
    Recognise ( ttCase )

    // is there an 'of' 2 tokens hence? If not, must be 'ident:' first
    if not ( fcTokenList . SolidTokenType ( 2 ) = ttOf ) then:
        RecogniseIdentifier ( False , idAllowDirectives )
        Recognise ( ttColon )

    RecogniseTypeId
    Recognise ( ttOf )

    // I have tested and that there must be at least 1 case in a var section
    repeat:
        RecogniseRecVariant

        // semicolon is optional on the last one
        if fcTokenList . FirstSolidTokenType = ttSemicolon then:
            Recognise ( ttSemicolon )
        else:
            break

    until ( fcTokenList . FirstSolidTokenType in [ ttEnd , ttCloseBracket ] )

    PopNode

procedure TBuildParseTree . RecogniseRecVariant:
    // RecVariant -> ConstExpr/','...  ':' '(' [FieldList] ')'

    PushNode ( nRecordVariant )

    RecogniseConstantExpression
    while fcTokenList . FirstSolidTokenType = ttComma do:
        Recognise ( ttComma )
        RecogniseConstantExpression

    Recognise ( ttColon )
    Recognise ( ttOpenBracket )

    if fcTokenList . FirstSolidTokenType <> ttCloseBracket then:
        RecogniseFieldList

    Recognise ( ttCloseBracket )

    PopNode

procedure TBuildParseTree . RecogniseSetType:
    { SetType -> SET OF OrdinalType

  cannot limit it to ord types, as this will not parse the below:

  e.g.
    type
    TFoo = 1..20;
    TBars = (monkey, williamshatnir, soy);

    TFooSet = set of TFoo;
    TBarSet = set of TBar;
  }

    PushNode ( nSetType )

    Recognise ( ttSet )
    Recognise ( ttOf )

    //RecogniseOrdinalType;
    RecogniseType

    PopNode

procedure TBuildParseTree . RecogniseFileType:
    {
   FileType -> FILE OF TypeId

   also just plain 'file'
  }

    Recognise ( ttFile )
    if fcTokenList . FirstSolidTokenType = ttOf then:
        Recognise ( ttOf )
        RecogniseTypeId

procedure TBuildParseTree . RecogniseOptionalSemicolon:
    if fcTokenList . FirstSolidTokenType = ttSemicolon then:
        Recognise ( ttSemiColon )

procedure TBuildParseTree . RecogniseOptionalSemicolonBefore ( aTokenType : TTokenType ):
    if ( fcTokenList . FirstSolidTokenType = ttSemicolon ) and ( fcTokenList . SolidTokenType ( 2 ) = aTokenType ) then:
        Recognise ( ttSemiColon )

procedure TBuildParseTree . RecognisePointerType:
    var
        wTT : TTokenType
    // PointerType -> '^' TypeId
    Recognise ( ttHat )
    RecogniseTypeId

    wTT := fcTokenList . FirstSolidTokenType
    if ( wTT = ttSemiColon ) then:
        if fcTokenList . SolidTokenType ( 2 ) = ttNear then:
            Recognise ( ttSemiColon )
            Recognise ( ttNear )
            // segment  'CS' 'DS' 'ES' 'SS' 'FS' 'GS'
            if fcTokenList . FirstSolidTokenType = ttQuotedLiteralString then:
                Recognise ( ttQuotedLiteralString )
        else if ( fcTokenList . SolidTokenType ( 2 ) = ttFar ) then:
            Recognise ( ttSemiColon )
            Recognise ( ttFar )
        else if ( fcTokenList . SolidTokenType ( 2 ) = ttHuge ) then:
            Recognise ( ttSemiColon )
            Recognise ( ttHuge )

procedure TBuildParseTree . RecogniseProcedureType:
    PushNode ( nProcedureType )

    // ProcedureType -> (ProcedureHeading | FunctionHeading) [OF OBJECT]
    if fcTokenList . FirstSolidTokenType = ttProcedure then:
        RecogniseProcedureHeading ( True , False )
    else if fcTokenList . FirstSolidTokenType = ttFunction then:
        RecogniseFunctionHeading ( True , False )
    else:
        RaiseParseError ( lisMsgExpectedProcedureOrFunctionType , fcTokenList . FirstSolidToken )

    if fcTokenList . FirstSolidTokenType = ttOf then:
        Recognise ( ttOf )
        Recognise ( ttObject )

    if fcTokenList . FirstSolidTokenType = ttIs then:
        Recognise ( ttIs )
        Recognise ( ttNested )

    RecogniseProcedureDirectives

    PopNode

procedure TBuildParseTree . RecogniseVarSection ( const pbClassVars : boolean ; aExternalClass : Boolean ):
    const
        END_VAR_SECTION : TTokenTypeSet = [ ttVar , ttThreadVar , ttConst , ttLabel , ttResourceString , ttType , ttBegin , ttEnd , ttImplementation , ttInitialization , ttProcedure , ttFunction , ttOperator , ttConstructor , ttDestructor , ttClass , ttAsm , ttGeneric , ttCase ]
    var
        leEndVarSection : TTokenTypeSet
        lVarType : TVarType
    leEndVarSection := END_VAR_SECTION
    if pbClassVars then:
        leEndVarSection := leEndVarSection + ClassVisibility + [ ttStrict ]

    if pbClassVars and ( fcTokenList . FirstSolidTokenType = ttClass ) then:
        PushNode ( nClassVars )
        Recognise ( ttClass )
    else:
        PushNode ( nVarSection )

    // VarSection -> VAR (VarDecl ';')...
    Recognise ( [ ttVar , ttThreadvar ] )

    // can be empty
    if pbClassVars then:
        if aExternalClass then:
            lVarType := vtInExternalClassBody
        else:
            lVarType := vtInClassBody
    else:
        lVarType := vtNormal
    while not ( fcTokenList . FirstSolidTokenType in leEndVarSection ) do:
        RecogniseVarDecl ( lVarType )
        if not ( fcTokenList . FirstSolidTokenType in leEndVarSection ) then:
            Recognise ( ttSemicolon )
    RecogniseNotSolidTokens
    PopNode

procedure TBuildParseTree . RecogniseClassOperator ( const pbHasBody : boolean ):
    PushNode ( nFunctionDecl )
    PushNode ( nFunctionHeading )
    Recognise ( ttClass )
    Recognise ( ttOperator )

    RecogniseMethodName ( False )
    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseFormalParameters

    //Managed records have operators without return
    // Initialize, Finalize, Copy, AddRef.
    if fcTokenList . FirstSolidTokenType = ttColon then:
        Recognise ( ttColon )
        PushNode ( nFunctionReturnType )
        RecogniseType
        PopNode
    RecogniseProcedureDirectives
    PopNode
    if pbHasBody then:
        Recognise ( ttSemiColon )
        RecogniseBlock
        Recognise ( ttSemiColon )
    PopNode

{
This is a free-pascal style operator
}
procedure TBuildParseTree . RecogniseOperator ( const pbHasBody : boolean ):
    PushNode ( nFunctionDecl )
    PushNode ( nFunctionHeading )
    Recognise ( ttOperator )

    CheckEnumeratorToken ( )
    RecogniseMethodName ( False )

    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseFormalParameters

    // FreePascal can give a name to "result" here
    if fcTokenList . FirstSolidTokenType <> ttColon then:
        RecogniseIdentifier ( false , idAny )

    Recognise ( ttColon )
    PushNode ( nFunctionReturnType )
    RecogniseType
    PopNode

    RecogniseProcedureDirectives

    PopNode

    if pbHasBody then:
        Recognise ( ttSemiColon )
        RecogniseBlock
        Recognise ( ttSemiColon )

    PopNode

procedure TBuildParseTree . RecogniseVarDecl ( aVarType : TVarType = vtNormal ):
    const
        VariableModifiers : TTokenTypeSet = [ ttExternal , ttExport , ttPublic ]
    var
        lc : TSourceToken
        lct : TTokenType

    procedure RecogniseExternal:
        Recognise ( fcTokenList . FirstSolidTokenType )
        if fcTokenList . FirstSolidTokenType in [ ttIdentifier , ttQuotedLiteralString ] then:
            RecogniseConstantExpression
        //can be a literal string or constant.

    // (* attempted EBNF definition of a variable definition *)
    // named : 'name' var_name
    // exppubl : ( 'export' | 'public' ) [named] ';'
    // external : ( 'external' [[lib_name] [named]] ';'
    // absolute : 'absolute' var_name
    // absolute : 'absolute' expression
    // initvalue : '=' ConstExpr
    // hints : [ 'deprecated'
    // | 'experimental'
    // | 'platform'
    // | 'unimplemented' ]
    // identlist : var_name { ',' var_name }
    //
    // vardef : identlist ':' vartype [ absolute ] ';'
    // [( exppubl | external )] [ hints ]

    PushNode ( nVarDecl )

    RecogniseIdentList ( False , aVarType )
    // delphi interfered type   var a=27
    if ( aVarType = vtInline ) and ( fcTokenList . FirstSolidTokenType = ttSemiColon ) then:
        // RecogniseIdentList already taked care of  var a=27;,  var a='text';, ---
    else if ( aVarType = vtInFor ) then:
        if fcTokenList . FirstSolidTokenType = ttColon then:
            Recognise ( ttColon )
            RecogniseType
        PopNode
        exit
    else:
        Recognise ( ttColon )
        RecogniseType

    if ( aVarType = vtInline ) and ( fcTokenList . FirstSolidTokenType = ttAssign ) then:
        Recognise ( ttAssign )
        RecogniseExpr ( True )

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )

    if lc . TokenType = ttAbsolute then:
        PushNode ( nVarAbsolute )
        Recognise ( ttAbsolute )
        RecogniseConstantExpression
        PopNode
    else:
        // External needs special treatment.
        // [ after a var is not a hint directive, instead it is an attribute
        RecogniseHintDirectives ( [ ttExternal , ttOpenSquareBracket ] )
        if ( aVarType in [ vtNormal , vtInExternalClassBody ] ) and ( ( fcTokenList . FirstSolidTokenType in VariableModifiers ) or ( ( fcTokenList . FirstSolidTokenType = ttSemicolon ) and ( fcTokenList . SolidTokenType ( 2 ) in VariableModifiers ) ) ) then:
            RecogniseOptionalSemicolon
            if fcTokenList . FirstSolidTokenType = ttExternal then:
                RecogniseExternal
            else:
                Recognise ( fcTokenList . FirstSolidTokenType )
            if fcTokenList . FirstSolidTokenType = ttName then:
                Recognise ( ttName )
                RecogniseConstantExpression

    { This loop will attempt to recognize HintDirectives and special directives }
    lct := fcTokenList . FirstSolidTokenType
    if lct = ttSemicolon then:
        // need to look ahead
        lct := fcTokenList . SolidTokenType ( 2 )
    repeat:
        if IsProcedureHintOrDirective ( [ ttExternal , ttOpenSquareBracket ] ) then:
            RecogniseHintDirectives ( [ ttExternal , ttOpenSquareBracket ] )
        else if lct = ttEXternal then:
            RecogniseExternal
        else if lct = ttExport then:
            RecogniseVarExpPubDir
        else if ( lct = ttPublic ) and ( Not ( aVarType in [ vtInClassBody , vtInExternalClassBody ] ) ) then:
            RecogniseVarExpPubDir
        else:
            break
        lct := fcTokenList . FirstSolidTokenType
    until False

    if ( fcTokenList . FirstSolidTokenType = ttEquals ) or ( ( fcTokenList . FirstSolidTokenType = ttSemicolon ) and ( fcTokenList . SolidTokenType ( 2 ) = ttEquals ) ) then:
        RecogniseOptionalSemicolon
        PushNode ( nVariableInit )
        Recognise ( ttEquals )
        { not just an expr - can be an array, record or the like
      reuse the code from typed constant declaration as it works the same }
        RecogniseTypedConstant
        PopNode

    PopNode

procedure TBuildParseTree . RecogniseVarExpPubDir:
    var
        lTokenType : TTokenType
    PushNode ( nVarExpPubl )

    Recognise ( ttSemicolon )
    // close previous term
    { Skip checking anything until ';' }
    while not fcTokenList . EOF do:
        lTokenType := fcTokenList . FirstTokenType
        if lTokenType = ttSemicolon then:
            break
        Recognise ( lTokenType )

    PopNode

procedure TBuildParseTree . RecogniseExpr ( const pbAllowRelop : boolean ):
    { Expression -> SimpleExpression [RelOp SimpleExpression]...

    nb this doesn't parse
    lb := foo.Owner;
  }

    PushNode ( nExpression )

    RecogniseSimpleExpression

    if pbAllowRelop then:
        while fcTokenList . FirstSolidTokenType in RelationalOperators do:
            RecogniseRelop
            RecogniseSimpleExpression

    // added this to cope with real usage - see TestCastSimple
    if fcTokenList . FirstSolidTokenType = ttDot then:
        Recognise ( ttDot )
        RecogniseExpr ( True )

    //likewise need to cope with pchar(foo)^
    if fcTokenList . FirstSolidTokenType = ttHat then:
        Recognise ( ttHat )

    PopNode

procedure TBuildParseTree . RecogniseSimpleExpression:
    {var
  lc: TSourceToken;}
    { SimpleExpression -> ['+' | '-'] Term [AddOp Term]...

    the plus/minus prefix is a red herring
    RecogniseFactor does that with a unary operator
  }

    {
  lc := fcTokenList.FirstSolidToken;

  if lc.TokenType = wMinus then
    Recognise(wMinus)
  else if lc.TokenType = wPlus then
    Recognise(wPlus);
 }
    RecogniseTerm
    while fcTokenList . FirstSolidTokenType in AddOperators do:
        RecogniseAddOp
        RecogniseTerm

procedure TBuildParseTree . RecogniseTerm:
    // Term -> Factor [MulOp Factor]...

    PushNode ( nTerm )

    RecogniseFactor

    while fcTokenList . FirstSolidTokenType in MulOperators do:
        RecogniseMulOp
        RecogniseFactor

    PopNode

procedure TBuildParseTree . RecogniseFactor:
    var
        lt : TTokenType
    {
  Factor
    -> Designator ['(' ExprList ')']
    -> '' Designator
    -> Number
    -> String
    -> NIL
    -> '(' Expression ')'
    -> NOT Factor
    -> SetConstructor
    -> TypeId '(' Expression ')'
    -> Ternary operator 'if' Expression 'then' Expression 'else' Expression

    What is that second line??

    What about unary operators other than not,
    e.g. b := b * -2;
    PossiblyUnarySymbolOperators

    Can also be fn call with no params but with the optional braces,
      e.g. "Foo();"

      or a call to an inherited fucntion, e.g. "inherited foo();
      Note that the function name can be omitted "
   }

    CheckSpecialize ( True )
    lt := fcTokenList . FirstSolidTokenType
    if lt in [ ttProcedure , ttFunction ] then:
        RecogniseAnonymousMethod
    else if lt = ttInherited then:
        Recognise ( ttInherited )

        if not ( fcTokenList . FirstSolidTokenType in Operators + BlockExitWords + [ ttSemicolon , ttCloseBracket , ttCloseSquareBracket , ttComma ] ) then:
            RecogniseDesignator
            if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
                RecogniseActualParams
    else if ( lt = ttNumber ) then:
        Recognise ( ttNumber )
    else if ( lt in LiteralStringStarters ) then:
        RecogniseLiteralString
    else if ( lt in BuiltInConstants ) then:
        // nil, true, false
        Recognise ( BuiltInConstants )
    else if ( lt = ttOpenBracket ) then:
        Recognise ( ttOpenBracket )

        while fcTokenList . FirstSolidTokenType = ttComma do:
            Recognise ( ttComma )

        { can be empty brackets }
        if fcTokenList . FirstSolidTokenType <> ttCloseBracket then:
            RecogniseExpr ( True )

            {  Delphi dotNET : or bracket with initilizer separated by comma
       Example : the New method parameters to initialize a dynamic array}
            while fcTokenList . FirstSolidTokenType = ttComma do:
                Recognise ( ttComma )
                RecogniseExpr ( True )

        Recognise ( ttCloseBracket )
    else if ( lt = ttIf ) then:
        // ternary operator  x:=  if expr then expr else expr
        RecogniseIfExpr
    else if ( lt = ttCase ) then:
        RecogniseCaseStmnt ( true )
        // case in expression  x:= case z of ...
    else if ( lt = ttTry ) then:
        RecogniseTryExpr
        // try in expression x:= try aaaa except bbb; ...
    else if ( lt = ttNot ) then:
        Recognise ( ttNot )
        RecogniseFactor
    else if lt in PossiblyUnarySymbolOperators then:
        RecogniseUnarySymbolFactor
    else if ( lt = ttOpenSquareBracket ) then:
        RecogniseSetConstructor
    // try identifiers last, since liberal identifiers may match text tokens above
    // can prefix with an '&' to force it to be an identifier not a keyword
    else if ( lt = ttAmpersand ) or IsIdentifierToken ( fcTokenList . FirstSolidToken , idAny ) then:
        if lt = ttAmpersand then:
            Recognise ( ttAmpersand )

        RecogniseDesignator
        if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
            RecogniseActualParams
        else if fcTokenList . FirstSolidTokenType = ttLessThan then:
            // check for a generic type
            if GenericAhead then:
                // a type constructor - specifying types for the generic
                RecogniseGenericType ( )

    else:

        RaiseParseError ( lisMsgUnexpectedTokenInFactor , fcTokenList . FirstSolidToken )

    { can't use lc for FirstSolidToken any more, have moved on }
    if fcTokenList . FirstSolidTokenType in [ ttHat , ttDot , ttOpenSquareBracket ] then:
        RecogniseDesignatorTail
    else if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        // following an anonymous method
        RecogniseActualParams

procedure TBuildParseTree . RecogniseUnarySymbolFactor:
    var
        lc2 : TSourceToken
        lbOldStyleCharEscape : boolean
    {!!! special undocumented syntax held from Turbopascal
   A char constant can be represented by '^G' for a ctrl-g char etc
   This caused problems when it is the likes of '^@' or '^]'

   see Sourceforge bugs #888862, #913439
   and test case code in TestCharLiterals.pas
   }
    lbOldStyleCharEscape := False
    if fcTokenList . FirstSolidTokenType = ttHat then:
        lc2 := fcTokenList . SolidToken ( 2 )
        lbOldStyleCharEscape := ( lc2 <> nil ) and ( Length ( lc2 . Sourcecode ) = 1 ) and not ( CharIsAlpha ( lc2 . Sourcecode [ 1 ] ) )
    else:
        lc2 := nil

    if lbOldStyleCharEscape then:
        { bizarre char constant }
        Recognise ( ttHat )
        Recognise ( lc2 . TokenType )
    else:
        { normal path }
        PushNode ( nUnaryOp )
        Recognise ( PossiblyUnarySymbolOperators )
        RecogniseFactor
        PopNode

procedure TBuildParseTree . RecogniseRelOp:
    var
        lt : TTokenType
    {RelOp
  -> '>'
  -> '<'
  -> '<='
  -> '>='
  -> '<>'
  -> IN
  -> IS
  -> AS
  }

    lt := fcTokenList . FirstSolidTokenType
    if lt in RelationalOperators then:
        Recognise ( RelationalOperators )
    else:
        RaiseParseError ( lisMsgUnexpectedTokenInRelOp , fcTokenList . FirstSolidToken )

procedure TBuildParseTree . RecogniseAddOp:
    var
        lt : TTokenType
    lt := fcTokenList . FirstSolidTokenType
    if lt in AddOperators then:
        Recognise ( AddOperators )
    else:
        RaiseParseError ( lisMsgUnexpectedTokenInAddOp , fcTokenList . FirstSolidToken )

procedure TBuildParseTree . RecogniseAnonymousMethod:
    var
        lt : TTokenType
        lIsNamedAnonymous : boolean
    {// this code compiles without error (anonymous Method with name?? )
   i := function foo:integer
      begin
         foo:= 4711;
      end;
  }
    lIsNamedAnonymous := not AnonymousMethodNext

    lt := fcTokenList . FirstSolidTokenType

    PushNode ( nAnonymousMethod )

    case lt of:
        ttProcedure:
            RecogniseProcedureDecl ( true , lIsNamedAnonymous )
        ttFunction:
            RecogniseFunctionDecl ( true , lIsNamedAnonymous )
        else:
            RaiseParseError ( lisMsgUnexpectedTokenInRecogniseAnonymousMethod , fcTokenList . FirstSolidToken )

    PopNode

procedure TBuildParseTree . RecogniseMulOp:
    var
        lt : TTokenType
    {
  MulOp
    -> '*'
    -> '/'
    -> DIV
    -> MOD
    -> AND
    -> SHL
    -> SHR

  }
    lt := fcTokenList . FirstSolidTokenType
    if lt in MulOperators then:
        Recognise ( MulOperators )
    else:
        RaiseParseError ( lisMsgUnexpectedTokenInMulOp , fcTokenList . FirstSolidToken )

procedure TBuildParseTree . RecogniseDesignator:
    var
        lc : TSourceToken
    { Designator -> QualId ['.' Ident | '[' ExprList ']' | '^']...

    Need brackets here too for hard typecasts like
      pointer(foo)

    And can be an anonymous function/procedure
  }
    PushNode ( nDesignator )

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    if lc . TokenType = ttAtSign then:
        Recognise ( ttAtSign )

    RecogniseQualId

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    if ( lc . TokenType = ttLessThan ) and GenericAhead then:
        RecogniseGenericType

    RecogniseDesignatorTail

    PopNode

{ Delphi.Net uses '&' to signal that the next token
  is not a reserved word,
  but is a CLR method of the same name
}
procedure TBuildParseTree . RecognisePossiblyAmpdIdentifier:
    if fcTokenList . FirstSolidTokenType = ttAmpersand then:
        Recognise ( ttAmpersand )
        RecogniseIdentifier ( False , idAny )
    else:
        RecogniseIdentifier ( False , idAny )

procedure TBuildParseTree . RecogniseDesignatorTail:
    const
        DESIGNATOR_TAIL_TOKENS = [ ttDot , ttOpenBracket , ttOpenSquareBracket , ttHat , ttPlus , ttMinus , ttAs ]

    while ( fcTokenList . FirstSolidTokenType in DESIGNATOR_TAIL_TOKENS ) do:
        case fcTokenList . FirstSolidTokenType of:
            ttDot:
                Recognise ( ttDot )

                RecognisePossiblyAmpdIdentifier

                if GenericAhead then:
                    RecogniseGenericType

            ttHat:
                Recognise ( ttHat )
                // and after the deref operator ?
            ttOpenSquareBracket:
                Recognise ( ttOpenSquareBracket )
                RecogniseExprList
                // partial array pass  Test(A[2..5]);
                if fcTokenList . FirstSolidTokenType = ttDoubleDot then:
                    Recognise ( ttDoubleDot )
                    RecogniseExprList
                Recognise ( ttCloseSquareBracket )
            ttOpenBracket:
                RecogniseActualParams
            ttPlus , ttMinus:
                Recognise ( [ ttPlus , ttMinus ] )
                RecogniseExpr ( True )
            ttAs:
                RecogniseAsCast
            else:
                Assert ( False , 'Should not be here - bad token type' )

procedure TBuildParseTree . RecogniseSetConstructor:
    // SetConstructor -> '[' [SetElement/','...] ']'

    Recognise ( ttOpenSquareBracket )

    while fcTokenList . FirstSolidTokenType <> ttCloseSquareBracket do:
        RecogniseSetElement
        if fcTokenList . FirstSolidTokenType = ttComma then:
            Recognise ( ttComma )
        else:
            break
        // no comma -> no more items

    Recognise ( ttCloseSquareBracket )

procedure TBuildParseTree . RecogniseSetElement:
    // SetElement -> Expression ['..' Expression]

    RecogniseExpr ( True )
    if fcTokenList . FirstSolidTokenType = ttDoubleDot then:
        Recognise ( ttDoubleDot )
        RecogniseExpr ( False )

function TBuildParseTree . CheckSpecialize ( aRecogniseIfFound : boolean ) : boolean:
    var
        lIndex : integer
        lt : TTokenType
        lCount : integer
    Result := false
    if fcTokenList . FirstSolidTokenType = ttSpecialize then:
        if aRecogniseIfFound then:
            Recognise ( ttSpecialize )
        result := true
    else:
        //check for dotted unit prefix   Unit2.Unit1.specialize Test<Unit1.TTestType>(1);
        lIndex := 2
        lCount := 1
        lt := fcTokenList . SolidTokenType ( lIndex )
        while lt = ttDot do:
            inc ( lIndex )
            inc ( lCount , 2 )
            lt := fcTokenList . SolidTokenType ( lIndex )
            if lt = ttSpecialize then:
                result := true
                break
            inc ( lIndex )
            lt := fcTokenList . SolidTokenType ( lIndex )
        if aRecogniseIfFound and result then:
            while lCount > 0 do:
                Recognise ( fcTokenList . FirstSolidTokenType )
                dec ( lCount )

procedure TBuildParseTree . RecogniseExprList:
    // ExprList -> Expression/','...

    RecogniseExpr ( True )
    while fcTokenList . FirstSolidTokenType = ttComma do:
        Recognise ( ttComma )
        RecogniseExpr ( True )

procedure TBuildParseTree . RecogniseStatement:
    const
        BLOCK_END : TTokenTypeSet = [ ttEnd , ttFinally , ttExcept , ttUntil ]
    var
        lc : TSourceToken
        lt : TTokenType
    RecogniseNotSolidTokens

    // Statement -> [LabelId ':'] [SimpleStatement | StructStmt]

    PushNode ( nStatement )
    CheckSpecialize ( True )
    lt := fcTokenList . FirstSolidTokenType

    if lt = ttSemicolon then:
        // empty statement
        PopNode
        Exit
    else if lt = ttEnd then:
        PopNode
        Exit

    CheckLabelPrefix

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )

    { anything more? can just be a label at the end of the proc/block }
    if not ( lc . TokenType in BLOCK_END ) then:

        if lc . TokenType in StructStatementWords then:
            RecogniseStructStmnt
        else:
            RecogniseSimpleStmnt

    PopNode

procedure TBuildParseTree . CheckLabelPrefix:
    var
        lc2 : TSourceToken
        lbColonSecond : boolean
    lc2 := fcTokenList . SolidToken ( 2 )
    CheckNilInstance ( lc2 , fcRoot . LastLeaf )

    lbColonSecond := ( lc2 . TokenType = ttColon )
    if lbColonSecond then:
        PushNode ( nStatementLabel )
        RecogniseLabel
        Recognise ( ttColon )
        PopNode

        { can be followed by another label  }
        CheckLabelPrefix

procedure TBuildParseTree . RecogniseStatementList ( const peEndTokens : TTokenTypeSet ):
    // StmtList -> Statement/';'...
    PushNode ( nStatementList )

    while not ( fcTokenList . FirstSolidTokenType in peEndTokens ) do:
        RecogniseStatement

        // last semicolon is optional
        if fcTokenList . FirstSolidTokenType = ttSemicolon then:
            Recognise ( ttSemicolon )
        else:
            break

        RecogniseNotSolidTokens

    PopNode

procedure TBuildParseTree . RecogniseSimpleStmnt:
    var
        lt : TTokenType
    {
  SimpleStatement
    -> Designator ['(' ExprList ')']
    -> Designator ':=' Expression
    -> INHERITED
    -> GOTO LabelId
    -> inline ()

    argh this doesn't take brackets into account
    as far as I can tell, typecasts like "(lcFoo as TComponent)" is a designator

    so is "Pointer(lcFoo)" so that you can do
    " Pointer(lcFoo) := Pointer(lcFoo) + 1;

    Niether does it take into account using property on returned object, e.g.
    qry.fieldbyname('line').AsInteger := 1;

    These can be chained indefinitely, as in
   foo.GetBar(1).Stuff['fish'].MyFudgeFactor.Default(2).Name := 'Jiim';

   you can also bracket the whole expression, as in
   "(CheckBox1.Checked := not CheckBox1.Checked);"
}

    lt := fcTokenList . FirstSolidTokenType
    if lt = ttOpenBracket then:
        RecogniseBracketedStatement
        RecogniseDesignatorTail

        if fcTokenList . FirstSolidTokenType in AssignmentDirectives then:
            PushNode ( nAssignment )

            Recognise ( fcTokenList . FirstSolidTokenType )
            RecogniseExpr ( True )

            PopNode
    else if ( IdentifierNext ( idAllowDirectives ) ) or ( lt = ttAtSign ) then:
        RecognisePossibleAssign
        // else nothing at all is also ok. i.e. procedure call with no params
    else if lt = ttInherited then:
        { can be one of
      "inherited;
      inherited Foo;
      inherited Foo(bar);
      inherited FooProp := bar;
      inherited FooProp[Bar] := Fish;
      bar :=  inherited FooProp[Bar];
      }

        Recognise ( ttInherited )
        if IdentifierNext ( idAllowDirectives ) then:
            RecogniseSimpleStmnt
    else if lt = ttGoto then:
        Recognise ( ttGoto )
        RecogniseLabel
    else if lt = ttRaise then:
        RecogniseRaise
    else if lt = ttInline then:
        RecogniseInline
    else if lt = ttSemicolon then:
        // empty statement
        // this gets doen later in common code Recognise(ttSemicolon);
    else if lt in [ ttProcedure , ttFunction ] then:
        //anonymous function or procedure
        RecogniseExpr ( True )
    else if lt = ttVar then:
        //delphi inline var
        Recognise ( [ ttVar ] )
        RecogniseVarDecl ( vtInline )
    else if lt = ttConst then:
        //delphi inline const.
        Recognise ( [ ttConst ] )
        RecogniseConstantDecl
    else:
        RaiseParseError ( lisMsgExpectedSimpleStatement , fcTokenList . FirstSolidToken )

procedure TBuildParseTree . RecogniseBracketedStatement:
    Recognise ( ttOpenBracket )

    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseBracketedStatement
    else:
        RecognisePossibleAssign

    Recognise ( ttCloseBracket )
    RecogniseDesignatorTail

procedure TBuildParseTree . RecognisePossibleAssign:
    // should be fullblown expression?
    RecogniseDesignator

    RecogniseDesignatorTail

    if TokenList . FirstSolidTokenType in AssignmentDirectives then:
        PushNode ( nAssignment )

        Recognise ( TokenList . FirstSolidTokenType )
        RecogniseExpr ( True )

        PopNode

    if ( fcTokenList . FirstSolidTokenType = ttAs ) then:
        RecogniseAsCast

procedure TBuildParseTree . RecogniseRaise:
    // another omission - raise expr  or just raise (in except block)
    Recognise ( ttRaise )
    if not ( fcTokenList . FirstSolidTokenType in [ ttSemicolon , ttEnd , ttElse ] ) then:
        RecogniseExpr ( True )

    // can be at addr
    if fcTokenList . FirstSolidTokenType = ttAt then:
        Recognise ( ttAt )
        RecogniseExpr ( True )
        if fcTokenList . FirstSolidTokenType = ttComma then:
            Recognise ( ttComma )
            RecogniseExpr ( True )

procedure TBuildParseTree . RecogniseIfExpr:
    // ternary operator  x:=  if expr then expr else expr
    ChangeFirstSolidTokenType ( ttMultiWordOperator )
    Recognise ( ttMultiWordOperator )
    RecogniseExpr ( True )
    if fcTokenList . FirstSolidTokenType <> ttThen then:
        RaiseParseError ( lisMsgUnexpectedTokenInFactor , fcTokenList . FirstSolidToken )
    ChangeFirstSolidTokenType ( ttMultiWordOperator )
    Recognise ( ttMultiWordOperator )
    RecogniseExpr ( True )
    if fcTokenList . FirstSolidTokenType <> ttElse then:
        RaiseParseError ( lisMsgUnexpectedTokenInFactor , fcTokenList . FirstSolidToken )
    ChangeFirstSolidTokenType ( ttMultiWordOperator )
    Recognise ( ttMultiWordOperator )
    RecogniseExpr ( True )

procedure TBuildParseTree . RecogniseInline:
    { inline is not supported in Delphi,
    but occurs in some Turbo Pascal code.

    It is a primitive way to do inline machine code,
    by wedging in some literal bytes into the exe
  }

    PushNode ( nInline )

    Recognise ( ttInline )
    Recognise ( ttOpenBracket )

    // inline body is some inline constants separated by '/'
    while fcTokenList . FirstSolidTokenType <> ttCloseBracket do:
        RecogniseInlineItem

        // floatdiv is the '/' char here
        if fcTokenList . FirstSolidTokenType = ttFloatDiv then:
            Recognise ( ttFloatDiv )

    Recognise ( ttCloseBracket )

    PopNode

procedure TBuildParseTree . RecogniseInlineItem:
    PushNode ( nInlineItem )

    // for not, accept anything up to the '/' or ')'

    while not ( fcTokenList . FirstSolidTokenType in [ ttFloatDiv , ttCloseBracket ] ) do:
        Recognise ( fcTokenList . FirstSolidTokenType )

    PopNode

procedure TBuildParseTree . RecogniseStructStmnt:
    var
        lt : TTokenType
    {
    StructStmt
      -> CompoundStmt
       -> ConditionalStmt
       -> LoopStmt
       -> WithStmt
    }

    { ConditionalStmt
        -> IfStmt
        -> CaseStmt
    }

    {
    LoopStmt
      -> RepeatStmt
     -> WhileStmt
     -> ForStmt
    }

    { they completely left out try blocks !}

    lt := fcTokenList . FirstSolidTokenType
    case lt of:
        ttBegin:
            RecogniseCompoundStmnt
        ttAsm:
            RecogniseAsmBlock
        ttIf:
            RecogniseIfStmnt
        ttCase:
            RecogniseCaseStmnt
        ttRepeat:
            RecogniseRepeatStmnt
        ttWhile:
            RecogniseWhileStmnt
        ttFor:
            RecogniseForStmnt
        ttWith:
            RecogniseWithStmnt
        ttTry:
            RecogniseTryStatement
        else:
            RaiseParseError ( lisMsgExpectedStructuredStatement , fcTokenList . FirstSolidToken )

procedure TBuildParseTree . RecogniseCompoundStmnt:
    { CompoundStmt -> BEGIN StmtList END }
    PushNode ( nCompoundStatement )
    Recognise ( ttBegin )
    RecogniseStatementList ( [ ttEnd ] )
    Recognise ( ttEnd )
    PopNode

procedure TBuildParseTree . RecogniseIfStmnt:
    // IfStmt -> IF Expression THEN Statement [ELSE Statement]

    Recognise ( ttIf )

    PushNode ( nIfCondition )
    RecogniseExpr ( True )
    PopNode

    Recognise ( ttThen )

    PushNode ( nIfBlock )

    { if body can be completely missing - go straight to else }
    if fcTokenList . FirstSolidTokenType <> ttElse then:
        RecogniseStatement
    PopNode

    if fcTokenList . FirstSolidTokenType = ttElse then:
        Recognise ( ttElse )
        PushNode ( nElseBlock )
        if not ( fcTokenList . FirstSolidTokenType in [ ttElse , ttEnd ] ) then:
            RecogniseStatement
        PopNode

procedure TBuildParseTree . RecogniseCaseStmnt ( pbInExpression : boolean ):
    // CaseStmt -> CASE Expression OF CaseSelector/';'... [ELSE / OTHERWISE Statement] [';'] END
    PushNode ( nCaseStatement )

    Recognise ( ttCase )

    PushNode ( nBlockHeaderExpr )
    RecogniseExpr ( True )
    PopNode

    Recognise ( ttOf )

    while not ( fcTokenList . FirstSolidTokenType in [ ttElse , ttOtherwise , ttEnd ] ) do:
        RecogniseCaseSelector ( pbInExpression )

    if fcTokenList . FirstSolidTokenType in [ ttElse , ttOtherwise ] then:
        PushNode ( nElseCase )
        Recognise ( fcTokenList . FirstSolidTokenType )
        if pbInExpression then:
            RecogniseExpr ( true )
            RecogniseOptionalSemicolonBefore ( ttEnd )
        else:
            RecogniseStatementList ( [ ttEnd ] )
        PopNode

    if pbInExpression then:
        Recognise ( ttEnd )
    else:
        RecogniseOptionalSemicolon
        Recognise ( ttEnd )

    PopNode

procedure TBuildParseTree . RecogniseCaseSelector ( pbInExpression : boolean ):
    // CaseSelector -> CaseLabel/','... ':' Statement ';'

    PushNode ( nCaseSelector )

    PushNode ( nCaseLabels )
    RecogniseCaseLabel

    while ( fcTokenList . FirstSolidTokenType = ttComma ) do:
        Recognise ( ttComma )
        RecogniseCaseLabel

    Recognise ( ttColon )
    PopNode

    { semicolon is optional in the last case before the else }
    if not ( fcTokenList . FirstSolidTokenType in [ ttElse , ttEnd , ttOtherwise ] ) then:
        if pbInExpression then:
            RecogniseExpr ( true )
        else:
            RecogniseStatement

        if fcTokenList . FirstSolidTokenType = ttSemicolon then:
            Recognise ( ttSemicolon )

    PopNode

procedure TBuildParseTree . RecogniseCaseLabel:
    // CaseLabel -> ConstExpr ['..' ConstExpr]

    PushNode ( nCaseLabel )

    RecogniseConstantExpression
    if ( fcTokenList . FirstSolidTokenType = ttDoubleDot ) then:
        Recognise ( ttDoubleDot )
        RecogniseConstantExpression

    PopNode

procedure TBuildParseTree . RecogniseRepeatStmnt:
    { RepeatStmt -> REPEAT Statement UNTIL Expression

   Incorect - it is a statement list
  }
    PushNode ( nRepeatStatement )

    Recognise ( ttRepeat )
    RecogniseStatementList ( [ ttUntil ] )
    Recognise ( ttUntil )

    PushNode ( nLoopHeaderExpr )
    RecogniseExpr ( True )
    PopNode

    PopNode

procedure TBuildParseTree . RecogniseWhileStmnt:
    // WhileStmt -> WHILE Expression DO Statement
    PushNode ( nWhileStatement )

    Recognise ( ttWhile )

    PushNode ( nLoopHeaderExpr )
    RecogniseExpr ( True )
    PopNode

    Recognise ( ttDo )
    RecogniseStatement

    PopNode

procedure TBuildParseTree . RecogniseForStmnt:
    var
        lc : TSourceToken
        lCountBrackets : integer
    { ForStmt -> FOR QualId ':=' Expression (TO | DOWNTO) Expression DO Statement

    or Delphi 2005 syntax:
    ForStmt ->  FOR QualId 'in' Expression DO Statement

  }
    PushNode ( nForStatement )

    Recognise ( ttFor )

    if fcTokenList . FirstSolidTokenType = ttVar then:
        Recognise ( ttVar )
        RecogniseVarDecl ( vtInFor )
    else:
        RecogniseQualId

    //type cast    for TCollectionItem(item) in ItemList do
    // TypeCast1(TypeCast2(TypeCast3(item)))
    lCountBrackets := 0
    while fcTokenList . FirstSolidTokenType = ttOpenBracket do:
        Recognise ( ttOpenBracket )
        RecogniseQualId
        Inc ( lCountBrackets )
    while lCountBrackets > 0 do:
        Recognise ( ttCloseBracket )
        Dec ( lCountBrackets )

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )

    if lc . TokenType = ttIn then:
        // Delphi 2005 syntax
        Recognise ( ttIn )
        RecogniseExpr ( True )
    else:
        Recognise ( ttAssign )

        PushNode ( nLoopHeaderExpr )
        RecogniseExpr ( True )
        PopNode

        Recognise ( [ ttTo , ttDownto ] )

        PushNode ( nLoopHeaderExpr )
        RecogniseExpr ( True )
        PopNode

    Recognise ( ttDo )
    RecogniseStatement

    PopNode

procedure TBuildParseTree . RecogniseWithStmnt:
    { WithStmt -> WITH IdentList DO Statement

   it's not an identlist, but an expression list
  }
    PushNode ( nWithStatement )

    Recognise ( ttWith )

    //RecogniseIdentList;
    PushNode ( nBlockHeaderExpr )
    RecogniseExprList
    PopNode

    Recognise ( ttDo )
    RecogniseStatement

    PopNode

procedure TBuildParseTree . RecogniseTryStatement:
    var
        lt : TTokenType
    { um. right, I'll have to wing this one
    as borland neglected to mention it at all

    TryStatement -> 'try' StatementList TryEnd

    TryEnd
      -> 'finally' StatementList 'end'
      -> except ExceptionHandlers 'end'
  }

    PushNode ( nTryAndHandlerBlock )

    PushNode ( nTryBlock )

    Recognise ( ttTry )
    RecogniseStatementList ( [ ttEnd , ttFinally , ttExcept ] )

    PopNode

    lt := fcTokenList . FirstSolidTokenType
    case lt of:
        ttFinally:
            PushNode ( nFinallyBlock )

            Recognise ( ttFinally )
            RecogniseStatementList ( [ ttEnd ] )
            Recognise ( ttEnd )

            PopNode
        ttExcept:
            PushNode ( nExceptBlock )

            Recognise ( ttExcept )
            RecogniseExceptionHandlerBlock

            // can be statements here - see SF bug 1314607
            if fcTokenList . FirstSolidTokenType <> ttEnd then:
                RecogniseStatementList ( [ ttEnd ] )

            Recognise ( ttEnd )

            PopNode
        else:
            RaiseParseError ( lisMsgExpectedExceptOrFinally , fcTokenList . FirstSolidToken )

    PopNode

procedure TBuildParseTree . RecogniseExceptionHandlerBlock:
    { um. Double-um
    can be a statement list
     or those 'on Excepttype' thingies
    ie

    try
      ...
    except
      ShowMessage('Foo');
    end

    or

    try
      ...
    except
      on TFooException do
        ShowMessage('Foo');
      on E: TBarException do
        ShowMessage('Bar');
      else
        ShowMessage('Else');
    end;

    here's the grammar

    ExceptionHandlers -> Statement
    ExceptionHandlers -> ExceptionSpecifier

  }
    RecogniseNotSolidTokens

    PushNode ( nExceptionHandlers )

    if fcTokenList . FirstSolidTokenType in [ ttOn , ttElse ] then:
        while fcTokenList . FirstSolidTokenType in [ ttOn , ttElse ] do:
            RecogniseExceptionHandler
    else:
        // can be 0 or more statements
        RecogniseStatementList ( [ ttEnd ] )

    PopNode

procedure TBuildParseTree . RecogniseExceptionHandler:
    {
    ExceptionSpecifier
        -> 'on' [ident ':'] ExceptType 'do' Statement
        -> 'else' Statement
  }
    PushNode ( nOnExceptionHandler )

    if fcTokenList . FirstSolidTokenType = ttElse then:
        Recognise ( ttElse )
        RecogniseStatement
    else if fcTokenList . FirstSolidTokenType = ttOn then:
        Recognise ( ttOn )
        if fcTokenList . SolidTokenType ( 2 ) = ttColon then:
            RecogniseIdentifier ( False , idAllowDirectives )
            Recognise ( ttColon )

        RecogniseDottedName
        Recognise ( ttDo )

        RecogniseNotSolidTokens

        { special case - empty statement block, go straight on to the else }
        if fcTokenList . FirstSolidTokenType <> ttElse then:
            RecogniseStatement
    else:
        RecogniseStatement

    if fcTokenList . FirstSolidTokenType = ttSemicolon then:
        Recognise ( ttSemicolon )

    PopNode

    RecogniseNotSolidTokens

procedure TBuildParseTree . RecogniseTryExpr:
    var
        lt : TTokenType
    {
    try expression
    s:= try expr1 except expr2; end;
    s:= try expr1 except on a:TType expr2; on b:TType2:expr3 [else expr4; ] end];
  }

    PushNode ( nTryAndHandlerBlock )

    PushNode ( nTryBlock )

    ChangeFirstSolidTokenType ( ttMultiWordOperator )
    Recognise ( ttMultiWordOperator )
    RecogniseExpr ( True )

    PopNode

    lt := fcTokenList . FirstSolidTokenType
    if lt = ttExcept then:
        PushNode ( nExceptBlock )
        ChangeFirstSolidTokenType ( ttMultiWordOperator )
        Recognise ( ttMultiWordOperator )
        PushNode ( nExceptionHandlers )
        if fcTokenList . FirstSolidTokenType = ttOn then:
            RecogniseExceptionHandlerBlockExpr
            RecogniseOptionalSemicolon
            if fcTokenList . FirstSolidTokenType = ttEnd then:
                ChangeFirstSolidTokenType ( ttMultiWordOperator )
                Recognise ( ttMultiWordOperator )
            else:
                Recognise ( ttEnd )
            //error: expected end;
        else:
            PushNode ( nOnExceptionHandler )
            RecogniseExpr ( True )
            RecogniseOptionalSemicolon
            if fcTokenList . FirstSolidTokenType = ttEnd then:
                ChangeFirstSolidTokenType ( ttMultiWordOperator )
                Recognise ( ttMultiWordOperator )
            else:
                Recognise ( ttEnd )
            //error: expected end;
            PopNode
        PopNode
        PopNode
    else:
        RaiseParseError ( lisMsgExpectedExcept , fcTokenList . FirstSolidToken )
    PopNode

procedure TBuildParseTree . RecogniseExceptionHandlerBlockExpr:
    while fcTokenList . FirstSolidTokenType = ttOn do:
        RecogniseExceptionHandlerExpr
    if fcTokenList . FirstSolidTokenType = ttElse then:
        PushNode ( nOnExceptionHandler )
        ChangeFirstSolidTokenType ( ttMultiWordOperator )
        Recognise ( ttMultiWordOperator )
        RecogniseExpr ( True )
        PopNode
    else if fcTokenList . FirstSolidTokenType = ttEnd then:
        ChangeFirstSolidTokenType ( ttMultiWordOperator )
        Recognise ( ttMultiWordOperator )
    else:
        RaiseParseError ( lisMsgExpectedElseOrEnd , fcTokenList . FirstSolidToken )

procedure TBuildParseTree . RecogniseExceptionHandlerExpr:
    {
    ExceptionSpecifier
        -> 'on' [ident ':'] ExceptType 'do' Statement
        -> 'else' Statement
  }
    PushNode ( nOnExceptionHandler )
    //Recognise(ttOn);
    ChangeFirstSolidTokenType ( ttMultiWordOperator )
    Recognise ( ttMultiWordOperator )
    if fcTokenList . SolidTokenType ( 2 ) = ttColon then:
        RecogniseIdentifier ( False , idAllowDirectives )
        Recognise ( ttColon )
    RecogniseDottedName
    if fcTokenList . FirstSolidTokenType = ttDo then:
        ChangeFirstSolidTokenType ( ttMultiWordOperator )
        Recognise ( ttMultiWordOperator )
    else:
        Recognise ( ttDo )
    // error: do expected
    { special case - empty statement block, go straight on to the else }
    if fcTokenList . FirstSolidTokenType <> ttElse then:
        RecogniseExpr ( True )
    RecogniseOptionalSemicolon
    PopNode

procedure TBuildParseTree . RecogniseProcedureDeclSection:
    var
        lt : TTokenType
    {
  ProcedureDeclSection
    -> ProcedureDecl
    -> FunctionDecl
  }

    lt := fcTokenList . FirstSolidTokenType
    case lt of:
        ttProcedure:
            RecogniseProcedureDecl ( false )
        ttFunction:
            RecogniseFunctionDecl ( false )
        ttConstructor:
            RecogniseConstructorDecl
        ttDestructor:
            RecogniseDestructorDecl
        ttOperator:
            RecogniseOperator ( True )

        ttClass:
            { class proc or class function
        or in delphi.net
        class constructor or operator }
            case fcTokenList . SolidTokenType ( 2 ) of:
                ttProcedure:
                    RecogniseProcedureDecl ( false )
                ttFunction:
                    RecogniseFunctionDecl ( false )
                ttConstructor:
                    RecogniseConstructorDecl
                ttDestructor:
                    RecogniseDestructorDecl
                ttOperator:
                    RecogniseClassOperator ( True )
                else:
                    RaiseParseError ( lisMsgExpectedClassProcedureOrClassFunction , fcTokenList . FirstSolidToken )
        ttGeneric:
            case fcTokenList . SolidTokenType ( 2 ) of:
                ttProcedure:
                    RecogniseProcedureDecl ( false )
                ttFunction:
                    RecogniseFunctionDecl ( false )
                ttClass:
                    case fcTokenList . SolidTokenType ( 3 ) of:
                        ttProcedure:
                            RecogniseProcedureDecl ( false )
                        ttFunction:
                            RecogniseFunctionDecl ( false )
                        else:
                            RaiseParseError ( lisMsgExpectedClassProcedureOrClassFunction , fcTokenList . FirstSolidToken )
                else:
                    RaiseParseError ( lisMsgExpectedClassProcedureOrClassFunction , fcTokenList . FirstSolidToken )
        else:
            RaiseParseError ( lisMsgExpectedProcedureOrFunction , fcTokenList . FirstSolidToken )

{ the proc/function is forward or extern (ie has no body)
  if the word 'forward' or 'extern' is in the directives
  these are also valid param names }

function IsForwardExtern ( pt : TParseTreeNode ) : boolean:
    var
        lpt : TParseTreeNode
    Assert ( pt <> nil )

    { Path to directives : <pt>/nProcedureHeading/nProcedureDirectives }
    if pt . NodeType in ProcedureNodes then:
        lpt := pt . GetImmediateChild ( ProcedureHeadings )

    if Assigned ( lpt ) then:
        lpt := lpt . GetImmediateChild ( nProcedureDirectives )

    if Assigned ( lpt ) then:
        result := lpt . HasChildNode ( [ ttForward , ttExternal ] )
    // This searches all sub nodes !
    else:
        result := False

procedure TBuildParseTree . RecogniseProcedureDecl ( const pbAnon : boolean ; pbIsNamedAnonymous : boolean = false ):
    var
        lcTop : TParseTreeNode
        lbAnon : boolean
    { ProcedureDecl -> ProcedureHeading ';' [Directive] Block ';'

    NB: the block is omitted if there is a 'forward' or external' directive

  }
    PushNode ( nProcedureDecl )

    lbAnon := pbAnon
    if pbIsNamedAnonymous then:
        lbAnon := false
    RecogniseProcedureHeading ( lbAnon , False )

    { the ';' is ommited by lazy programmers in some rare occasions}
    if fcTokenList . FirstSolidTokenType = ttSemicolon then:
        Recognise ( ttSemicolon )

    RecogniseNotSolidTokens

    //opt
    if fcTokenList . FirstSolidTokenType in AllProcDirectives then:
        RecogniseProcedureDirectives

    { if the proc declaration has the directive external or forward,
    it will not have a body
    note that though 'forward' is a spectacularly unfortunate variable name,
    it has happened, e.g. in ActnMenus.pas }
    lcTop := TParseTreeNode ( fcStack . Peek )
    if not IsForwardExtern ( lcTop ) then:
        RecogniseBlock

        if ( not pbAnon ) and ( fcTokenList . FirstSolidTokenType = ttSemiColon ) then:
            Recognise ( ttSemicolon )

    PopNode

procedure TBuildParseTree . RecogniseFunctionDecl ( const pbAnon : boolean ; pbIsNamedAnonymous : boolean = false ):
    var
        lcTop : TParseTreeNode
        lbAnon : boolean
    // ProcedureDecl -> FunctionHeading ';' [Directive] Block ';'

    PushNode ( nFunctionDecl )

    lbAnon := pbAnon
    if pbIsNamedAnonymous then:
        lbAnon := false
    RecogniseFunctionHeading ( lbAnon , False )
    { the ';' is ommited by lazy programmers in some rare occasions}
    if fcTokenList . FirstSolidTokenType = ttSemicolon then:
        Recognise ( ttSemicolon )

    //opt
    CheckEnumeratorToken ( )
    if fcTokenList . FirstSolidTokenType in ProcedureDirectives then:
        RecogniseProcedureDirectives

    { if the proc declaration has the directive external or forward,
    it will not have a body }
    lcTop := TParseTreeNode ( fcStack . Peek )
    if not IsForwardExtern ( lcTop ) then:
        RecogniseBlock
        if ( not pbAnon ) and ( fcTokenList . FirstSolidTokenType = ttSemiColon ) then:
            Recognise ( ttSemicolon )

    PopNode

procedure TBuildParseTree . RecogniseSquareBracketDir:
    var
        lTokenType : TTokenType
        { lNextToken : TSourceToken; }
    { just add all tokens until the ']'  is reached ] }

    PushNode ( nProcedureDirBracket )

    { Skip checking anything until ']' }
    while not fcTokenList . EOF do:
        lTokenType := fcTokenList . FirstSolidTokenType
        Recognise ( lTokenType )
        if lTokenType = ttCloseSquareBracket then:
            break

    PopNode

procedure TBuildParseTree . RecogniseConstructorDecl:
    // ProcedureDecl -> ProcedureHeading ';' [Directive] Block ';'

    PushNode ( nConstructorDecl )

    RecogniseConstructorHeading ( False )
    Recognise ( ttSemicolon )
    CheckEnumeratorToken ( )
    if fcTokenList . FirstSolidTokenType in ProcedureDirectives then:
        RecogniseProcedureDirectives
    RecogniseBlock
    Recognise ( ttSemicolon )

    PopNode

procedure TBuildParseTree . RecogniseDestructorDecl:
    // ProcedureDecl -> ProcedureHeading ';' [Directive] Block ';'

    PushNode ( nDestructorDecl )

    RecogniseDestructorHeading ( False )
    Recognise ( ttSemicolon )
    CheckEnumeratorToken ( )
    if fcTokenList . FirstSolidTokenType in ProcedureDirectives then:
        RecogniseProcedureDirectives
    RecogniseBlock
    Recognise ( ttSemicolon )

    PopNode

procedure TBuildParseTree . RecogniseFunctionHeading ( const pbAnon , pbCanInterfaceMap : boolean ):
    // FunctionHeading -> FUNCTION Ident [FormalParameters] ':' (SimpleType | STRING)
    PushNode ( nFunctionHeading )

    if fcTokenList . FirstSolidTokenType = ttGeneric then:
        Recognise ( ttGeneric )

    // class procs
    if fcTokenList . FirstSolidTokenType = ttClass then:
        Recognise ( ttClass )

    Recognise ( ttFunction )
    if not pbAnon then:
        RecogniseMethodName ( False )

    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseFormalParameters

    { the colon and type is in fact optional in
    - external fns
    - when making good on a forward }
    if fcTokenList . FirstSolidTokenType = ttColon then:
        Recognise ( ttColon )
        PushNode ( nFunctionReturnType )
        RecogniseType
        PopNode

    RecogniseProcedureDirectives

    if pbCanInterfaceMap and ( fcTokenList . FirstSolidTokenType = ttEquals ) then:
        Recognise ( ttEquals )
        RecogniseIdentifier ( False , idAllowDirectives )

    PopNode

    RecogniseNotSolidTokens

procedure TBuildParseTree . RecogniseProcedureHeading ( const pbAnon , pbCanInterfaceMap : boolean ):
    { ProcedureHeading -> PROCEDURE Ident [FormalParameters]

    can also map to an interface name
    e.g.
      type
        TFoo = class(TObject, IFoo)
          public
            procedure IFoo.P1 = MyP1;
            Procedure MyP1;
        end;

        Or a constant
  }

    PushNode ( nProcedureHeading )
    if fcTokenList . FirstSolidTokenType = ttGeneric then:
        Recognise ( ttGeneric )

    if fcTokenList . FirstSolidTokenType = ttClass then:
        Recognise ( ttClass )

    Recognise ( ttProcedure )
    if not pbAnon then:
        RecogniseMethodName ( False )

    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseFormalParameters

    RecogniseProcedureDirectives

    if pbCanInterfaceMap and ( fcTokenList . FirstSolidTokenType = ttEquals ) then:
        Recognise ( ttEquals )
        RecogniseIdentifier ( False , idAllowDirectives )

    PopNode

    RecogniseNotSolidTokens

procedure TBuildParseTree . RecogniseFormalParameters:
    // FormalParameters -> '(' FormalParm/';'... ')'

    PushNode ( nFormalParams )

    Recognise ( ttOpenBracket )

    { funciton Foo(); is accepted so must allow empty brackets }

    if fcTokenList . FirstSolidTokenType <> ttCloseBracket then:
        RecogniseFormalParam
        while fcTokenList . FirstSolidTokenType = ttSemicolon do:
            Recognise ( ttSemicolon )
            RecogniseFormalParam

    Recognise ( ttCloseBracket )

    PopNode

procedure TBuildParseTree . RecogniseFormalParam:
    const
        PARAM_PREFIXES : TTokenTypeSet = [ ttVar , ttConst , ttConstRef ]
    PushNode ( nFormalParam )

    if ( fcTokenList . FirstSolidTokenType = ttOpenSquareBracket ) then:
        RecogniseAttributes

    { FormalParm -> [VAR | CONST | CONSTREF | OUT] Parameter

    'out' is different as it is also a param name so this is legal
    procedure Foo(out out: integer);

    'out' with a comma, colon or ')' directly after is not a prefix, it is a param name
    if another name follows it is a prefix
  }
    if fcTokenList . FirstSolidTokenType in [ ttProcedure , ttFunction ] then:
        RecogniseAnonymousMethod
        //parameters to anonymous procedure/function
        if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
            RecogniseActualParams
    else:
        if fcTokenList . FirstSolidTokenType in PARAM_PREFIXES then:
            Recognise ( PARAM_PREFIXES )
        else if fcTokenList . FirstSolidTokenType = ttOut then:
            if IsIdentifierToken ( fcTokenList . SolidToken ( 2 ) , idAllowDirectives ) then:
                Recognise ( ttOut )

        RecogniseParameter
    PopNode

procedure TBuildParseTree . RecogniseParameter:
    var
        lbArray : boolean
    { Parameter
    -> IdentList  [':' ([ARRAY OF] SimpleType | STRING | FILE)]
    -> Ident ':' SimpleType '=' ConstExpr

    hard to distinguish these two productions
    will go for the superset

    -> IdentList  [':' ([ARRAY OF] Type) ['=' ConstExpr] ]

    Also I think that's broken as the following are legal:

    procedure foo(bar: array of file);
    procedure foo(bar: array of TMyRecord);

  }
    lbArray := False
    RecogniseIdentList ( False )
    if fcTokenList . FirstSolidTokenType = ttColon then:
        Recognise ( ttColon )

        if fcTokenList . FirstSolidTokenType = ttArray then:
            Recognise ( ttArray )
            Recognise ( ttOf )
            lbArray := True
        else if fcTokenList . FirstSolidTokenType in [ ttProcedure , ttFunction ] then:
            RecogniseAnonymousMethod
            //parameters to anonymous procedure/function
            if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
                RecogniseActualParams

        // type is optional in params ie procedure foo(var pp);
        if ( lbArray ) or ( not ( fcTokenList . FirstSolidTokenType in [ ttSemicolon , ttCloseBracket ] ) ) then:
            RecogniseType

        if fcTokenList . FirstSolidTokenType = ttEquals then:
            Recognise ( ttEquals )
            RecogniseConstantExpression

procedure TBuildParseTree . RecogniseDeprecated:
    Recognise ( ttDeprecated )
    if fcTokenList . FirstSolidTokenType in LiteralStringStarters then:
        RecogniseLiteralString

function TBuildParseTree . IsProcedureHintOrDirective ( aExcludeTokens : TTokenTypeSet ) : boolean:
    var
        liIndex : integer
        lDirectives : TTokenTypeSet

    liIndex := 0
    lDirectives := AllProcDirectives
    if ( aExcludeTokens <> [ ] ) then:
        lDirectives := lDirectives - aExcludeTokens

    if fcTokenList . FirstSolidTokenType in lDirectives then:
        liIndex := 1
    else:
        if fcTokenList . FirstSolidTokenType = ttSemiColon then:
            if fcTokenList . SolidTokenType ( 2 ) in lDirectives then:
                liIndex := 2
    // the token can be a identifier instead of hint or directive like:
    // so looking forward.
    // var
    //   pr1:procedure;stdcall;deprecated;
    //   deprecated:boolean;
    // type
    //   pr2=procedure;stdcall;
    //   stdcall=integer;
    if liIndex > 0 then:
        // ttPublic is not a hint inside a record, object or class.
        if ( fcTokenList . SolidTokenType ( liIndex ) = ttPublic ) and TopNode . HasParentNode ( [ nClassType , nRecordType , nObjectType ] ) then:
            liIndex := 0
        else:
            if fcTokenList . SolidTokenType ( liIndex + 1 ) = ttSemicolon then:
                Inc ( liIndex )
            if ( fcTokenList . SolidTokenType ( liIndex + 1 ) = ttEquals ) and TopNode . HasParentNode ( [ nTypeDecl ] ) then:
                liIndex := 0
            else if fcTokenList . SolidTokenType ( liIndex + 1 ) in [ ttComma , ttColon ] then:
                liIndex := 0
    Result := liIndex > 0

procedure TBuildParseTree . RecogniseProcedureDirectives:
    var
        lTokenType : TTokenType
    { these are semi-colon separated

    want to leave 'Function foo;' as is,
    but strip off the '; safecall' off 'Function bar; safecall;'

    external is more complex
  }

    lTokenType := fcTokenList . FirstSolidTokenType
    if IsProcedureHintOrDirective then:
        PushNode ( nProcedureDirectives )
        while IsProcedureHintOrDirective do:
            if ( lTokenType = ttSemiColon ) then:
                Recognise ( ttSemiColon )
            else:
                case lTokenType of:
                    ttOpenSquareBracket:
                        RecogniseSquareBracketDir
                    ttExternal:
                        RecogniseExternalProcDirective
                    ttPublic:
                        { Break the loop if we have found a class visibility "public" }
                        if not RecognisePublicProcDirective then:
                            break
                    ttDispId:
                        Recognise ( ttDispId )
                        RecogniseConstantExpression
                    ttMessage:
                        Recognise ( ttMessage )
                        RecogniseConstantExpression
                    ttEnumerator:
                        Recognise ( ttEnumerator )
                        RecogniseIdentifier ( False , idStrict )
                    ttDeprecated:
                        RecogniseDeprecated
                    else:
                        Recognise ( ProcedureDirectives )
            lTokenType := fcTokenList . FirstSolidTokenType
        //var
        //  proc:procedure;stdcall;=@test;
        //  proc2:procedure;stdcall=@test;
        RecogniseOptionalSemicolonBefore ( ttEquals )
        PopNode

procedure TBuildParseTree . RecogniseExternalProcDirective:
    { right, i'll fake this one

    ExternalProcDirective ->
      External ["'" libname "'"] ["name" "'" procname "'"]

      also allow "index expr"
  }
    PushNode ( nExternalDirective )

    Recognise ( ttExternal )

    if fcTokenList . FirstSolidTokenType = ttName then:
        Recognise ( ttName )
        RecogniseConstantExpression
    else if fcTokenList . FirstSolidTokenType in ( IdentiferTokens + [ ttQuotedLiteralString ] ) then:
        Recognise ( ( IdentiferTokens + [ ttQuotedLiteralString ] ) )

        if fcTokenList . FirstSolidTokenType = ttName then:
            Recognise ( ttName )
            RecogniseConstantExpression

    if fcTokenList . FirstSolidTokenType = ttIndex then:
        Recognise ( ttIndex )
        RecogniseConstantExpression

    PopNode

function TBuildParseTree . RecognisePublicProcDirective : boolean:
    {
    PublicProcDirective ->
      Public ["name" "'" symname "'"]
  }
    result := false
    if TopNode . HasParentNode ( [ nClassBody , nObjectType , nRecordType ] ) then:
        exit

    Recognise ( ttPublic )

    if fcTokenList . FirstSolidTokenType = ttName then:
        Recognise ( ttName )
        RecogniseConstantExpression

    result := true

procedure TBuildParseTree . RecogniseObjectType:
    { ObjectType -> OBJECT [ObjHeritage] [ObjFieldList] [MethodList] END

      arg this is badly broken, need to
  }

    PushNode ( nObjectType )

    // optional "packed" on the oject
    if fcTokenList . FirstSolidTokenType = ttPacked then:
        Recognise ( ttPacked )

    Recognise ( ttObject )

    if fcTokenList . FirstSolidTokenType = ttSealed then:
        Recognise ( ttSealed )

    if fcTokenList . FirstSolidTokenType = ttAbstract then:
        Recognise ( ttAbstract )

    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseObjHeritage

    // swiped this from the delphi object defs
    RecogniseClassBody ( False )

    Recognise ( ttEnd )

    PopNode

procedure TBuildParseTree . RecogniseObjHeritage:
    // ObjHeritage -> '(' IdentList ')'
    PushNode ( nClassHeritage )
    Recognise ( ttOpenBracket )
    RecogniseHeritageList
    Recognise ( ttCloseBracket )
    PopNode

procedure TBuildParseTree . RecogniseConstructorHeading ( const pbDeclaration : boolean ):
    //ConstructorHeading -> CONSTRUCTOR Ident [FormalParameters]
    PushNode ( nConstructorHeading )

    if fcTokenList . FirstSolidTokenType = ttClass then:
        Recognise ( ttClass )

    Recognise ( ttConstructor )
    RecogniseMethodName ( not pbDeclaration )
    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseFormalParameters

    RecogniseProcedureDirectives

    PopNode

procedure TBuildParseTree . RecogniseDestructorHeading ( const pbDeclaration : boolean ):
    //DestructorHeading -> DESTRUCTOR Ident [FormalParameters]
    PushNode ( nDestructorHeading )

    if fcTokenList . FirstSolidTokenType = ttClass then:
        Recognise ( ttClass )

    Recognise ( ttDestructor )
    RecogniseMethodName ( not pbDeclaration )
    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseFormalParameters

    RecogniseProcedureDirectives

    PopNode

procedure TBuildParseTree . RecogniseInitSection:
    var
        lc : TSourceToken
    {
    InitSection
      -> INITIALIZATION StmtList [FINALIZATION StmtList] END
      -> BEGIN StmtList END
      -> END
  }

    lc := fcTokenList . FirstSolidToken

    if lc = nil then:
        exit

    PushNode ( nInitSection )

    case lc . TokenType of:
        ttInitialization:
            Recognise ( ttInitialization , True )
            RecogniseStatementList ( [ ttEnd , ttFinalization ] )

            if fcTokenList . FirstSolidTokenType = ttFinalization then:
                Recognise ( ttFinalization , True )
                RecogniseStatementList ( [ ttEnd ] )

            Recognise ( ttEnd )
        ttFinalization:
            Recognise ( ttFinalization , True )
            RecogniseStatementList ( [ ttEnd ] )
            Recognise ( ttEnd )
        ttBegin:
            Recognise ( ttBegin )
            RecogniseStatementList ( [ ttEnd ] )
            Recognise ( ttEnd )
        ttEnd:
            Recognise ( ttEnd )
        else:
            RaiseParseError ( lisMsgExpectedInitializationBeginOrEnd , lc )
    RecogniseNotSolidTokens
    PopNode

procedure TBuildParseTree . RecogniseClassType:
    var
        lExternalClass : boolean
    {
  ClassType -> CLASS [ClassHeritage]
       [ClassFieldList]
       [ClassMethodList]
       [ClassPropertyList]
       END

  This is not right - these can repeat

  My own take on this is as follows:

  class -> ident '=' 'class' [Classheritage] classbody 'end'
  classbody -> clasdeclarations (ClassVisibility clasdeclarations) ...
  ClassVisibility -> 'private' | 'protected' | 'public' | 'published' | 'automated'
  classdeclarations -> (procheader|fnheader|constructor|destructor|vars|property|) [';'] ...

  can also be a forward declaration, e.g.
    TFred = class;

  or a class ref type
    TFoo = class of TBar;

  or in delphi.net

  TMyClassHelper = class helper for TMyClass
  TMyClassHelper2 = class helper(TMyClassHelper) for TMyClass
  TSealedClass = class sealed (TMaClass)
  TAbstractClass = class abstract (TObject)
  }
    lExternalClass := False

    PushNode ( nClassType )

    // the class can be prefixed with "packed"
    if fcTokenList . FirstSolidTokenType = ttPacked then:
        Recognise ( ttPacked )

    Recognise ( ttClass )

    if fcTokenList . FirstSolidTokenType = ttHelper then:
        Recognise ( ttHelper )

        if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
            RecogniseClassHeritage

        Recognise ( ttFor )
        RecogniseIdentifier ( False , idStrict )
    else:
        // delphi.net sealed class
        if fcTokenList . FirstSolidTokenType = ttSealed then:
            Recognise ( ttSealed )

        // abstract class
        if fcTokenList . FirstSolidTokenType = ttAbstract then:
            Recognise ( ttAbstract )

        // JVM and pas2js: Class external name 'object' ()
        if fcTokenList . FirstSolidTokenType = ttExternal then:
            lExternalClass := true
            Recognise ( ttExternal )
            Recognise ( ttName )
            Recognise ( ttQuotedLiteralString )

        if fcTokenList . FirstSolidTokenType = ttSemicolon then:
            PopNode
            exit

        if fcTokenList . FirstSolidTokenType = ttOf then:
            Recognise ( ttOf )
            RecogniseIdentifier ( True , idStrict )
            PopNode
            exit

        if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
            RecogniseClassHeritage

    // can end here
    if fcTokenList . FirstSolidTokenType = ttSemicolon then:
        PopNode
        exit

    RecogniseClassBody ( lExternalClass )
    Recognise ( ttEnd )

    RecogniseHintDirectives

    PopNode

procedure TBuildParseTree . RecogniseClassHeritage:
    PushNode ( nClassHeritage )

    // ClassHeritage -> '(' IdentList ')'
    Recognise ( ttOpenBracket )
    RecogniseHeritageList
    Recognise ( ttCloseBracket )

    PopNode

procedure TBuildParseTree . RecogniseClassVisibility:
    // ClassVisibility -> [PUBLIC | PROTECTED | PRIVATE | PUBLISHED]

    if fcTokenList . FirstSolidTokenType = ttStrict then:
        // Delphi.net allows "strict private" and "strict protected"
        Recognise ( ttStrict )
        Recognise ( [ ttPrivate , ttProtected ] )
    else:
        Recognise ( ClassVisibility )

procedure TBuildParseTree . RecogniseClassBody ( aExternalClass : Boolean ):
    //ClassBody -> classdeclarations (access classdeclarations) ...
    PushNode ( nClassBody )

    RecogniseClassDeclarations ( False , aExternalClass )

    while ( fcTokenList . FirstSolidTokenType in ClassVisibility + [ ttStrict , ttClass ] ) do:
        PushNode ( nClassVisibility )
        RecogniseClassVisibility
        RecogniseClassDeclarations ( False , aExternalClass )
        PopNode

    PopNode

procedure TBuildParseTree . RecogniseClassDeclarations ( const pbInterface : boolean ; aExternalClass : boolean ):
    const
        // can declare thse things in a class
        CLASS_DECL_WORDS = [ ttProcedure , ttFunction , ttConstructor , ttDestructor , ttProperty , ttClass , ttConst , ttType , ttVar , ttThreadVar ]
    var
        lt : TTokenType
        lbStarted : boolean
        lbHasTrailingSemicolon : Boolean
    { this is a superset of delphi.
    in dcc these must be ordered vars, then fns then properties

    nb this can be empty  as in
      class TFoo(Tobject)
        private
        public
        end;

    or even
      class TBar(TObject) end;

   classdeclarations -> (procheader|fnheader|constructor|destructor|vars|property|) [';'] ...

   This is all the stuff in a class def between different visibility sections

    could a procedure, fuction, constructor, destructor, or property
     all of which start with the requite word
     or it could just be a varaible declaration, which starts with a new var name

     addition: must also do class fns and procs,
     eg
      " class function ClassName: ShortString; "

     Delphi .net allows class types to be declared inside other class types
     also "var" to introduce variables
   }
    lbStarted := False

    while ( fcTokenList . FirstSolidTokenType in ( CLASS_DECL_WORDS + [ ttOpenSquareBracket ] ) ) or ( fcTokenList . FirstSolidWordType in IdentifierTypes ) do:
        // only make this node if it will have children
        if not lbStarted then:
            PushNode ( nClassDeclarations )
        lbStarted := True

        lt := fcTokenList . FirstSolidTokenType

        lbHasTrailingSemicolon := True

        // these end the visibility section
        if lt in ( ClassVisibility + [ ttEnd , ttStrict ] ) then:
            break

        { delphi.net attribute applied to the procedure, property or vars }
        if lt = ttOpenSquareBracket then:
            RecogniseAttributes ( )
            lt := fcTokenList . FirstSolidTokenType

        case lt of:
            ttProcedure:
                RecogniseProcedureHeading ( False , True )
            ttFunction:
                RecogniseFunctionHeading ( False , True )
            ttConst:
                { constant in a class are legal in Delphi.net }
                RecogniseConstSection ( true )
                lbHasTrailingSemicolon := False
            ttClass:
                { 'class' must be followed by 'procedure' or 'function'
         or in Delphi.Net: "var", "property", "constructor" or "operator"
        }

                case fcTokenList . SolidTokenType ( 2 ) of:
                    ttProcedure:
                        RecogniseProcedureHeading ( False , True )
                    ttFunction:
                        RecogniseFunctionHeading ( False , True )
                    ttVar , ttThreadVar:
                        RecogniseVarSection ( True , aExternalClass )
                        lbHasTrailingSemicolon := False
                    ttProperty:
                        RecogniseProperty
                    ttConstructor:
                        RecogniseConstructorHeading ( True )
                    ttDestructor:
                        RecogniseDestructorHeading ( True )
                    ttOperator:
                        RecogniseClassOperator ( False )
                    else:
                        RaiseParseError ( lisMsgExpectedClassProcedureOrClassFunction , fcTokenList . FirstSolidToken )

            ttConstructor:
                // no constructor on interface
                if pbInterface then:
                    RaiseParseError ( lisMsgUnexpectedToken , fcTokenList . FirstSolidToken )
                RecogniseConstructorHeading ( True )
            ttDestructor:
                // no constructor on interface
                if pbInterface then:
                    RaiseParseError ( lisMsgUnexpectedToken , fcTokenList . FirstSolidToken )
                RecogniseDestructorHeading ( True )
            ttProperty:
                RecogniseProperty
            ttType:
                RecogniseTypeSection ( true )
                lbHasTrailingSemicolon := False
            ttVar , ttThreadVar:
                RecogniseVarSection ( True , aExternalClass )
                lbHasTrailingSemicolon := False
            else:
                // end of this list with next visibility section or class end?
                if lt in CLASS_DECL_WORDS + [ ttEnd ] then:
                    break
                // vars start with an identifier
                else if lt in IdentiferTokens then:
                    // no vars on interface
                    if pbInterface then:
                        RaiseParseError ( lisMsgUnexpectedToken , fcTokenList . FirstSolidToken )
                    if aExternalClass then:
                        RecogniseVarDecl ( vtInExternalClassBody )
                    else:
                        RecogniseVarDecl ( vtInClassBody )
                else:
                    RaiseParseError ( lisMsgUnexpectedToken , fcTokenList . FirstSolidToken )

        // semicolon after each def.
        if fcTokenList . FirstSolidTokenType = ttSemicolon then:
            Recognise ( ttSemicolon )
        else if lbHasTrailingSemicolon then:
            { expect a semicolon on all except the last, or a const or type (already parsed therein ) }
            Break

    if lbStarted then:
        PopNode

procedure TBuildParseTree . RecogniseProperty:
    {PropertyList -> PROPERTY  Ident [PropertyInterface]  PropertySpecifiers

  There is also the syntax of reclaring properties to raise visibility
    -> Property Ident;
  }
    PushNode ( nProperty )

    // class property
    if fcTokenList . FirstSolidTokenType = ttClass then:
        Recognise ( ttClass )

    Recognise ( ttProperty )

    RecogniseIdentifier ( False , idAllowDirectives )

    { this is omitted if it is a property redeclaration for visibility raising
    in that case it may still have directives and hints }
    if fcTokenList . FirstSolidTokenType in [ ttColon , ttOpenSquareBracket ] then:
        RecognisePropertyInterface

    RecognisePropertySpecifiers

    RecognisePropertyDirectives
    RecogniseHintDirectives

    PopNode

procedure TBuildParseTree . RecognisePropertyInterface:
    // PropertyInterface -> [PropertyParameterList] ':' Ident

    if fcTokenList . FirstSolidTokenType <> ttColon then:
        RecognisePropertyParameterList

    Recognise ( ttColon )

    // recongising any type is overkill but hey
    RecogniseType

procedure TBuildParseTree . RecognisePropertyParameterList:
    { PropertyParameterList -> '[' (IdentList ':' TypeId)/';'... ']'

   this forgets const and var, e.g.

   property ComplexArrayProp[const piIndex: integer; var pcsString: string]: boolean read GetComplexArrayProp ;

  }
    PushNode ( nPropertyParameterList )

    Recognise ( ttOpenSquareBracket )
    repeat:
        if ( fcTokenList . FirstSolidTokenType in [ ttConst , ttConstref , ttVar , ttOut ] ) then:
            Recognise ( [ ttConst , ttConstref , ttVar , ttOut ] )

        RecogniseIdentList ( False )
        Recognise ( ttColon )
        RecogniseTypeId

        if fcTokenList . FirstSolidTokenType = ttSemicolon then:
            Recognise ( ttSemicolon )
        else:
            break

    until fcTokenList . FirstSolidTokenType = ttCloseSquareBracket

    Recognise ( ttCloseSquareBracket )

    PopNode

procedure TBuildParseTree . RecognisePropertySpecifiers:
    var
        lc : TSourceToken
    const
        PROPERTY_SPECIFIERS : TTokenTypeSet = [ ttIndex , ttRead , ttWrite , ttAdd , ttRemove , ttStored , ttDefault , ttNoDefault , ttImplements , ttDispId , ttReadOnly , ttWriteOnly ]
    {
   PropertySpecifiers ->
     [INDEX ConstExpr]
     [READ Ident]
     [WRITE Ident]
     [STORED (Ident | Constant)]
     [(DEFAULT ConstExpr) | NODEFAULT]
     [IMPLEMENTS TypeId]

     This is broken in that
       - can be more than one of them (and usually are for read and write)
       - left out dispid
       - left out readonly
       - Add and remove for Delphi.net
   }
    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )

    while lc . TokenType in PROPERTY_SPECIFIERS do:
        PushNode ( nPropertySpecifier )

        case lc . TokenType of:
            ttIndex:
                Recognise ( ttIndex )
                RecogniseConstantExpression
            ttRead , ttWrite , ttAdd , ttRemove:
                Recognise ( lc . TokenType )
                RecognisePropertyAccess
            ttStored:
                Recognise ( ttStored )
                RecogniseConstantExpression
            ttDefault:
                Recognise ( ttDefault )
                RecogniseConstantExpression
            ttNoDefault:
                Recognise ( ttNoDefault )
            ttImplements:
                Recognise ( ttImplements )
                RecogniseTypeId

                { can be a lost of them, e.g. "implements foo, bar" }
                while fcTokenList . FirstSolidTokenType = ttComma do:
                    Recognise ( ttComma )
                    RecogniseTypeId
            ttDispId:
                Recognise ( ttDispId )
                RecogniseConstantExpression
            ttReadOnly:
                Recognise ( ttReadOnly )
            ttWriteOnly:
                Recognise ( ttWriteOnly )
            else:
                RaiseParseError ( lisMsgExpectedPropertySpecifier , lc )

        PopNode
        lc := fcTokenList . FirstSolidToken
        CheckNilInstance ( lc , fcRoot . LastLeaf )

procedure TBuildParseTree . RecognisePropertyAccess:
    { property access is the bit after the "read" or "write" in a property declaration
    This is usually just a procedure, function or simple var
    but sometimes it is a record or array field, .. or both e.g. "FDummy[0].ERX" }

    RecogniseIdentifier ( False , idAllowDirectives )

    { array access }
    if fcTokenList . FirstSolidTokenType = ttOpenSquareBracket then:
        Recognise ( ttOpenSquareBracket )
        // this is evaluated at compile-time, so we expect a constant subscript, e.g. "FDummy[0]"
        RecogniseConstantExpression
        Recognise ( ttCloseSquareBracket )

    { record field }
    if fcTokenList . FirstSolidTokenType = ttDot then:
        Recognise ( ttDot )
        // after the dot can be more structure, so recurse
        RecognisePropertyAccess

procedure TBuildParseTree . RecogniseInterfaceType:
    {
    InterfaceType -> INTERFACE [InterfaceHeritage]
         [ClassMethodList]
         [ClassPropertyList]
         END

    This is broken
      - left out Dispinterface
      - left out possible guid
      - left out forward declaration e.g. "IFoo = interface; "
  }
    PushNode ( nInterfaceType )
    Recognise ( InterfaceWords )

    if fcTokenList . FirstSolidTokenType = ttSemicolon then:
        PopNode
        exit

    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseInterfaceHeritage

    if fcTokenList . FirstSolidTokenType = ttOpenSquareBracket then:
        RecogniseInterfaceGuid

    if fcTokenList . FirstSolidTokenType <> ttEnd then:
        PushNode ( nInterfaceBody )
        RecogniseClassDeclarations ( True )
        PopNode

    Recognise ( ttEnd )

    PopNode

procedure TBuildParseTree . RecogniseInterfaceGuid:
    // interface guid can be a litteral string, or occasionally a string constant
    PushNode ( nInterfaceTypeGuid )

    Recognise ( ttOpenSquareBracket )
    if fcTokenList . FirstSolidTokenType = ttQuotedLiteralString then:
        Recognise ( ttQuotedLiteralString )
    else:
        RecogniseIdentifier ( False , idStrict )

    Recognise ( ttCloseSquareBracket )

    PopNode

procedure TBuildParseTree . RecogniseInterfaceHeritage:
    // InterfaceHeritage -> '(' IdentList ')'
    PushNode ( nInterfaceHeritage )

    Recognise ( ttOpenBracket )
    RecogniseHeritageList
    Recognise ( ttCloseBracket )

    PopNode

procedure TBuildParseTree . RecogniseRequiresClause:
    // RequiresClause -> REQUIRES IdentList... ';'

    PushNode ( nRequires )

    Recognise ( ttRequires )
    RecogniseIdentList ( False )
    Recognise ( ttSemicolon )

    PopNode

procedure TBuildParseTree . RecogniseContainsClause:
    // ContainsClause -> CONTAINS IdentList... ';'

    { it's not an ident list it's a unit list can be
  "ident1, indent2" etc

  or more usually
  "ident1 in 'file1.pas',
  ident2 in 'file2.pas' " etc}

    PushNode ( nContains )

    Recognise ( ttContains )

    PushNode ( nIdentList )

    RecogniseUsesItem ( True )
    while fcTokenList . FirstSolidTokenType = ttComma do:
        Recognise ( ttComma )
        RecogniseUsesItem ( True )
    PopNode

    Recognise ( ttSemicolon )

    PopNode

{ worker for RecogniseIdentList }

procedure TBuildParseTree . RecogniseIdentValue:
    if fcTokenList . FirstSolidTokenType in [ ttEquals , ttAssign ] then:
        Recognise ( fcTokenList . FirstSolidTokenType )
        RecogniseExpr ( True )

procedure TBuildParseTree . RecogniseIdentList ( const pbCanHaveUnitQualifier : boolean ; aVarType : TVarType ):
    { IdentList -> Ident/','...

    now in D6 enum types can have numeric values
     e.g. (foo, bar = 3, baz)
  }
    PushNode ( nIdentList )

    RecogniseIdentifier ( pbCanHaveUnitQualifier , idAllowDirectives )
    if aVarType <> vtInFor then:
        RecogniseIdentValue

        while fcTokenList . FirstSolidTokenType = ttComma do:
            Recognise ( ttComma )
            RecogniseIdentifier ( pbCanHaveUnitQualifier , idAllowDirectives )
            RecogniseIdentValue

    PopNode

procedure TBuildParseTree . RecogniseConstantExpression:
    RecogniseExpr ( True )

procedure TBuildParseTree . RecogniseQualId:
    { typecast, e.g. "(x as Ty)"
     or just bracketed, as in (x).y();

     See TestCastSimple.pas for the heinous examples

     QualID ->
      -> (Designator)
      -> (Designator as type)
      -> ident
      ->(pointervar + expr)
  }
    if ( fcTokenList . FirstSolidTokenType = ttOpenBracket ) then:
        PushNode ( nBracketedQual )
        Recognise ( ttOpenBracket )
        RecogniseDesignator

        if ( fcTokenList . FirstSolidTokenType = ttAs ) then:
            RecogniseAsCast

        Recognise ( ttCloseBracket )
        PopNode
    else:
        // a simple ident - e.g. "x"
        RecogniseIdentifier ( True , idAny )

procedure TBuildParseTree . RecogniseIdentifier ( const pbCanHaveUnitQualifier : boolean ; const peStrictness : TIdentifierStrictness ):
    if not IdentifierNext ( peStrictness ) then:
        RaiseParseError ( lisMsgExpectedIdentifier , fcTokenList . FirstSolidToken )

    PushNode ( nIdentifier )
    Recognise ( IdentiferTokens )

    { tokens can be qualified by a unit name }
    { can be nested types }
    if pbCanHaveUnitQualifier and ( fcTokenList . FirstSolidTokenType = ttDot ) then:
        while fcTokenList . FirstSolidTokenType = ttDot do:
            Recognise ( ttDot )

            { delphi.net can preface the identifier with an '&'
        in order to do something obscure with it - make it a literal or something

        e.g. "WebRequest.&Create" is not a constructor,
        but a C# method called "Create", which is not a reserved word in C#
      }

            RecognisePossiblyAmpdIdentifier

    PopNode

{ the name of a procedure/function/constructor can be
  a plain name or classname.methodname
  or class<generic>.typename }
procedure TBuildParseTree . RecogniseMethodName ( const pbClassNameCompulsory : boolean ):
    var
        lbMore : boolean
    if fcTokenList . FirstSolidTokenType = ttAssign then:
        PushNode ( nIdentifier )
        Recognise ( ttAssign )
        PopNode
        exit
    else if fcTokenList . FirstSolidTokenType in operators then:
        PushNode ( nIdentifier )
        Recognise ( Operators )
        PopNode
        exit
    if not ( IdentifierNext ( idAllowDirectives ) ) then:
        RaiseParseError ( lisMsgExpectedIdentifier , fcTokenList . FirstSolidToken )

    // a method name is an identifier
    PushNode ( nIdentifier )

    Recognise ( IdentiferTokens )

    if fcTokenList . FirstSolidTokenType = ttLessThan then:
        // a generic decl on the method or class
        RecogniseGenericType

    if ( fcTokenList . FirstSolidTokenType = ttDot ) or pbClassNameCompulsory then:
        lbMore := true

        while lbMore do:
            Recognise ( ttDot )
            if fcTokenList . FirstSolidTokenType = ttAssign then:
                Recognise ( ttAssign )
            else:
                Recognise ( IdentiferTokens + Operators )

            if fcTokenList . FirstSolidTokenType = ttLessThan then:
                // a generic decl on the method in a class
                RecogniseGenericType

            { delphi.net nested types have more than one dot }
            lbMore := ( fcTokenList . FirstSolidTokenType = ttDot )

    PopNode

procedure TBuildParseTree . RecogniseMethodReferenceType:
    var
        lt : TTokenType
    PushNode ( nMethodReferenceType )

    Recognise ( ttReference )
    Recognise ( ttTo )

    lt := fcTokenList . FirstSolidTokenType
    if lt = ttFunction then:
        RecogniseFunctionHeading ( true , false )
    else if lt = ttProcedure then:
        RecogniseProcedureHeading ( true , false )
    else:
        RaiseParseError ( lisMsgExpectedProcedureOrFunction , fcTokenList . FirstSolidToken )

    PopNode

procedure TBuildParseTree . RecogniseTypeId:
    var
        lc : TSourceToken
    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )

    { a type is an identifier. Or a file or other Reserved word }
    if lc . TokenType in BuiltInTypes then:
        Recognise ( BuiltInTypes )
    else if lc . TokenType = ttFile then:
        Recognise ( ttFile )
    else if lc . TokenType = ttAmpersand then:
        RecognisePossiblyAmpdIdentifier
    {unnamed enumeration in variant record
  rec1=record
    case enum:(one, two, three) of
    one:(F: Integer);
  }
    else if lc . TokenType = ttOpenBracket then:
        RecogniseEnumeratedType
    else:
        { type can be prefixed with a unit name, e.g. Classes.TList;
      or it could be .NET style, e.g. System.Windows.Forms.TextBox }
        RecogniseDottedName

    if fcTokenList . FirstSolidTokenType = ttLessThan then:
        // a use not a decl
        RecogniseGenericType
    if fcTokenList . FirstSolidTokenType = ttDot then:
        Recognise ( ttDot )
        RecogniseTypeId

procedure TBuildParseTree . RecogniseAsmBlock:
    PushNode ( nAsm )

    Recognise ( ttAsm )
    while fcTokenList . FirstSolidTokenType <> ttEnd do:
        RecogniseAsmStatement
    Recognise ( ttEnd )
    // list of used registers
    // end ['EAX','EBX','ECX']
    if fcTokenList . FirstSolidTokenType = ttOpenSquareBracket then:
        PushNode ( nArrayConstant )
        Recognise ( ttOpenSquareBracket )
        // register list can be empty
        if fcTokenList . FirstSolidTokenType = ttQuotedLiteralString then:
            Recognise ( ttQuotedLiteralString )
            while ( fcTokenList . FirstSolidTokenType = ttComma ) do:
                Recognise ( ttComma )
                Recognise ( ttQuotedLiteralString )
        Recognise ( ttCloseSquareBracket )
        PopNode
    PopNode

procedure TBuildParseTree . RecogniseAsmStatement:
    { um.

    AsmStatement
     -> [AsmLabel]
     -> Opcode [AsmParam] [',' AsmParam]...

     NB whitespace is significant, i.e. returns can separate statement
     Help says ' semicolons, end-of-line characters, or Delphi comments.'

     I know that the help claims that a label is a prefix on a statement,
     but a label can be the last thing in an asm block
     so that would require a complete statement to consist of
     an optional label followed by an optional opcode

     Anyway labels are usually placed on a separate line

     RET is opcode with no params
  }

    PushNode ( nAsmStatement )

    if fcTokenList . FirstSolidTokenType = ttAtSign then:
        RecogniseAsmLabel ( True )
    else:
        // apparently you can have a regular colon label in here
        CheckLabelPrefix

        RecogniseAsmOpcode

        RecogniseWhiteSpace

        if fcTokenList . FirstSolidTokenType = ttSemiColon then:
            Recognise ( ttSemiColon )
        else:
            while not ( fcTokenList . FirstTokenType in [ ttSemicolon , ttReturn , ttComment , ttEnd ] ) do:
                if fcTokenList . FirstSolidTokenType = ttComma then:
                    Recognise ( ttComma )
                RecogniseAsmParam

                RecogniseWhiteSpace

                if fcTokenList . FirstSolidTokenType = ttEnd then:
                    Break

                if fcTokenList . FirstSolidTokenType = ttSemiColon then:
                    Recognise ( ttSemiColon )
                    break

    PopNode

{ purpose: to consume white space
  make sure that buffertokens(0)
  contains a return, comment or solid token }

procedure TBuildParseTree . RecogniseWhiteSpace:
    while fcTokenList . FirstTokenType = ttWhiteSpace do:
        Recognise ( ttWhiteSpace )

procedure TBuildParseTree . RecogniseNotSolidTokens:
    while ( fcTokenList . CurrentTokenIndex < fcTokenList . Count ) and ( fcTokenList . FirstTokenType in NotSolidTokens ) do:
        TopNode . AddChild ( fcTokenList . Extract )

procedure TBuildParseTree . RecogniseAsmIdent:
    var
        lc : TSourceToken
    PushNode ( nAsmIdent )

    { can contain '@' signs }
    lc := fcTokenList . FirstSolidToken

    if ( not Assigned ( lc ) ) or ( not ( lc . TokenType in IdentiferTokens + [ ttAtSign ] ) ) then:
        RaiseParseError ( lisMsgExpectedAsmIdentifier , lc )

    while ( lc . TokenType in IdentiferTokens + [ ttAtSign ] ) do:
        Recognise ( IdentiferTokens + [ ttAtSign ] )
        { whitespace ends this so no fcTokenList.FirstSolidToken }
        lc := fcTokenList . First
        CheckNilInstance ( lc , fcRoot . LastLeaf )

    PopNode

procedure TBuildParseTree . RecogniseAsmOpcode:
    { these are all short (3 chars? 4 chars)

    but it's too large a cast and varies from CPU to CPU
    so I will not enumerate them all

    some overlap with Delphi reserved words
    e.g. SHL
   }
    PushNode ( nAsmOpcode )
    if IdentifierNext ( idStrict ) then:
        RecogniseIdentifier ( False , idStrict )
    else if WordTypeOfToken ( fcTokenList . FirstSolidTokenType ) in TextualWordTypes then:
        // match anything
        Recognise ( fcTokenList . FirstSolidTokenType )
    else:
        RaiseParseError ( lisMsgExpectedAsmOpcode , fcTokenList . FirstSolidToken )

    PopNode

function IsAsmLabel ( const pt : TSourceToken ) : boolean:
    Result := False
    if pt = nil then:
        exit
    Result := ( pt . TokenType in [ ttNumber , ttIdentifier , ttAtSign ] ) or ( pt . WordType in [ wtReservedWord , wtReservedWordDirective , wtBuiltInConstant , wtBuiltInType ] )

procedure TBuildParseTree . RecogniseAsmLabel ( const pbColon : boolean ):
    PushNode ( nAsmLabel )

    Recognise ( ttAtSign )
    if fcTokenList . FirstSolidTokenType = ttAtSign then:
        Recognise ( ttAtSign )

    { label can be a number, eg "@@1:"
    or an identifier that starts with a number, eg "@@2a"

    can also be a delphi keyword, e.g. "@@repeat:"
  }

    while IsAsmLabel ( fcTokenList . First ) do:
        Recognise ( fcTokenList . FirstTokenType )

    if pbColon then:
        Recognise ( ttColon )

    PopNode

procedure TBuildParseTree . RecogniseAsmParam:
    const
        ASM_EXPRESSION_START = [ ttOpenBracket , ttOpenSquareBracket , ttNumber , ttNot , ttQuotedLiteralString , ttTrue , ttFalse , ttPlus , ttMinus , ttType , ttOffset , ttVmtOffset , ttDmtOffset ]
    var
        lc , lcNext : TSourceToken
        lbHasLabel : boolean
    { um.  No formal grammar for these

  AsmParam
    -> Ident
    -> Ident(AsmExpr) 
    -> '@' Ident
    -> '&' Ident
    -> '[' AsmExpr ']'
  }

    lbHasLabel := False
    PushNode ( nAsmParam )

    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )

    if lc . TokenType = ttAtSign then:
        RecogniseAsmLabel ( False )
        lbHasLabel := True

        if fcTokenList . FirstSolidTokenType = ttDot then:
            Recognise ( ttDot )

    if lc . TokenType = ttAmpersand then:
        Recognise ( ttAmpersand )

    { only parse trailing expressions if it is on the same line
    Asm is not completely white-space-independant }
    lcNext := fcTokenList . FirstTokenWithExclusion ( [ ttWhiteSpace ] )
    if ( lcNext <> nil ) and ( lcNext . TokenType <> ttReturn ) then:
        if IdentifierNext ( idAllowDirectives ) or ( lc . TokenType in ASM_EXPRESSION_START ) then:
            RecogniseAsmExpr
        else:
            if not lbHasLabel then:
                RaiseParseError ( lisMsgExpectedAsmParam , lc )

    PopNode

const
    ASM_OPERATORS = [ ttPlus , ttMinus , ttAnd , ttOr , ttTimes , ttFloatDiv , ttPtr , ttColon ]

    { having to wing this one. it is like expressions, but different }

procedure TBuildParseTree . RecogniseAsmExpr:
    var
        lc : TSourceToken
    RecogniseAsmFactor

    { can't go past returns }
    lc := fcTokenList . FirstTokenWithExclusion ( [ ttWhiteSpace ] )
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    while lc . TokenType in ASM_OPERATORS do:
        RecogniseAsmOperator
        RecogniseAsmFactor
        lc := fcTokenList . FirstTokenWithExclusion ( [ ttWhiteSpace ] )

procedure TBuildParseTree . RecogniseAsmOperator:
    Recognise ( ASM_OPERATORS )

procedure TBuildParseTree . RecogniseAsmFactor:
    var
        lcNext : TSourceToken
        lcLastChar : Char
    if fcTokenList . FirstSolidTokenType = ttNot then:
        Recognise ( ttNot )

    if fcTokenList . FirstSolidTokenType = ttMinus then:
        Recognise ( ttMinus )

    if fcTokenList . FirstSolidTokenType = ttAt then:
        Recognise ( ttAt )

    if fcTokenList . FirstSolidTokenType = ttType then:
        Recognise ( ttType )

    if fcTokenList . FirstSolidTokenType = ttOffset then:
        Recognise ( ttOffset )

    if fcTokenList . FirstSolidTokenType in AsmOffsets then:
        Recognise ( AsmOffsets )

    case fcTokenList . FirstSolidTokenType of:
        ttNumber:
            Recognise ( ttNumber )

            // numbers in Asm blocks can be suffixed with 'h' for hex
            // there could be unanounced hex digits before the 'h'
            lcNext := fcTokenList . FirstSolidToken
            CheckNilInstance ( lcNext , fcRoot . LastLeaf )
            if ( lcNext . TokenType = ttIdentifier ) then:
                lcLastChar := lcNext . SourceCode [ Length ( lcNext . SourceCode ) ]

                if ( ( lcLastChar = 'h' ) or ( lcLastChar = 'H' ) ) then:
                    Recognise ( ttIdentifier )

        ttQuotedLiteralString:
            Recognise ( ttQuotedLiteralString )
        ttTrue:
            Recognise ( ttTrue )
        ttFalse:
            Recognise ( ttFalse )
        ttOpenBracket:
            Recognise ( ttOpenBracket )
            RecogniseAsmExpr
            Recognise ( ttCloseBracket )
        ttOpenSquareBracket:
            Recognise ( ttOpenSquareBracket )
            RecogniseAsmExpr
            Recognise ( ttCloseSquareBracket )
        ttComma , ttSemicolon:
            // expression over, go home
            // can be caused by bug 1933836 - the unary operator was actually a var name
            ;
        else:
            RecogniseAsmIdent

    while fcTokenList . FirstSolidTokenType in [ ttDot , ttOpenBracket , ttOpenSquareBracket ] do:

        if fcTokenList . FirstSolidTokenType = ttDot then:
            Recognise ( ttDot )

            if fcTokenList . FirstSolidTokenType = ttAtSign then:
                Recognise ( ttAtSign )
            RecogniseAsmIdent

        if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
            Recognise ( ttOpenBracket )
            RecogniseAsmFactor
            Recognise ( ttCloseBracket )

        if fcTokenList . FirstSolidTokenType = ttOpenSquareBracket then:
            Recognise ( ttOpenSquareBracket )
            RecogniseAsmExpr
            Recognise ( ttCloseSquareBracket )

procedure TBuildParseTree . RecogniseHintDirectives ( aExcludeTokens : TTokenTypeSet ):
    if IsProcedureHintOrDirective ( aExcludeTokens ) then:
        RecogniseOptionalSemicolon
        PushNode ( nHintDirectives )
        while IsProcedureHintOrDirective ( aExcludeTokens ) do:
            RecogniseOptionalSemicolon
            if fcTokenList . FirstSolidTokenType = ttDeprecated then:
                RecogniseDeprecated
            else:
                Recognise ( AllProcDirectives )
        //var
        //  proc:procedure;stdcall;deprecated;=@test;
        //  proc2:procedure;stdcall;deprecated=@test;
        RecogniseOptionalSemiColonBefore ( ttEquals )
        PopNode

procedure TBuildParseTree . RecognisePropertyDirectives:
    const
        { this can be specified at the end after a semicolon
  so it's not just in the specifiers

  the default directive works differently for array and not-array properties

  for non-array properties it is followed by an identifier
  }
        PropertyDirectives = [ ttDefault , ttNoDefault , ttStored , ttEnumerator ]
    CheckEnumeratorToken ( fcTokenList . FirstSolidTokenType = ttSemicolon )
    if ( ( fcTokenList . FirstSolidTokenType = ttSemicolon ) and ( fcTokenList . SolidTokenType ( 2 ) in PropertyDirectives ) ) or ( fcTokenList . FirstSolidTokenType in PropertyDirectives ) then:
        if fcTokenList . FirstSolidTokenType = ttSemicolon then:
            Recognise ( ttSemicolon )
        CheckEnumeratorToken ( )
        while fcTokenList . FirstSolidTokenType in PropertyDirectives do:
            PushNode ( nPropertyDirective )

            case fcTokenList . FirstSolidTokenType of:
                ttDefault:
                    Recognise ( ttDefault )
                    if fcTokenList . FirstSolidTokenType <> ttSemicolon then:
                        RecogniseConstantExpression
                ttNoDefault:
                    Recognise ( ttNoDefault )
                ttStored:
                    Recognise ( ttStored )
                    if fcTokenList . FirstSolidTokenType <> ttSemicolon then:
                        RecogniseConstantExpression
                ttEnumerator:
                    Recognise ( ttEnumerator )
                    RecogniseIdentifier ( False , idStrict )
            PopNode
            CheckEnumeratorToken ( )

procedure TBuildParseTree . RecogniseExportsSection:
    PushNode ( nExports )

    Recognise ( ttExports )
    RecogniseExportedProc

    // more to come?
    while fcTokenList . FirstSolidTokenType <> ttSemicolon do:
        Recognise ( ttComma )
        RecogniseExportedProc

    Recognise ( ttSemicolon )

    PopNode

procedure TBuildParseTree . RecogniseExportedProc:
    const
        ExportedDirectives : TTokenTypeSet = [ ttName , ttIndex , ttResident ]
    var
        lt : TTokenType
    PushNode ( nExportedProc )

    RecogniseIdentifier ( True , idAllowDirectives )

    if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
        RecogniseFormalParameters

    lt := fcTokenList . FirstSolidTokenType
    while lt in ExportedDirectives do:
        case lt of:
            ttName:
                Recognise ( ttName )
                Recognise ( IdentiferTokens + [ ttQuotedLiteralString ] )
            ttIndex:
                Recognise ( ttIndex )
                Recognise ( ttNumber )
            ttResident:
                Recognise ( ttResident )
            else:
                RaiseParseError ( lisMsgExpectedExportDirective , fcTokenList . FirstSolidToken )
        lt := fcTokenList . FirstSolidTokenType

    PopNode

procedure TBuildParseTree . RecogniseActualParams:
    const
        SKIP_PARAM : TTokenTypeSet = [ ttComma , ttCloseBracket ]
    var
        lbMore : boolean
        liParamsRecognised : integer
    PushNode ( nActualParams )

    Recognise ( ttOpenBracket )
    liParamsRecognised := 0

    if fcTokenList . FirstSolidTokenType <> ttCloseBracket then:
        //RecogniseExprList;

        repeat:

            { SF Bug 1311753
       - end param can be empty, as in "GetBitmap(1, bitmap, );"
        this is the case when
        - not first param
        - next solid token is comma or close brackets
      }
            if ( liParamsRecognised = 0 ) or ( not ( fcTokenList . FirstSolidTokenType in SKIP_PARAM ) ) then:
                RecogniseActualParam

            inc ( liParamsRecognised )

            lbMore := fcTokenList . FirstSolidTokenType = ttComma
            if lbMore then:
                Recognise ( ttComma )

        until not lbMore

    Recognise ( ttCloseBracket )

    PopNode

procedure TBuildParseTree . RecogniseActualParam:
    const
        {start of ternary operator}
        {case block as expression.}
        {try .. except  block as expression.}
        EXPR_TYPES = [ ttNumber , ttIdentifier , ttQuotedLiteralString , ttPlus , ttMinus , ttOpenBracket , ttOpenSquareBracket , ttNot , ttInherited , ttIf , ttCase , ttTry ]
    var
        lc : TSourceToken
    CheckSpecialize ( True )
    lc := fcTokenList . FirstSolidToken
    CheckNilInstance ( lc , fcRoot . LastLeaf )
    if lc . TokenType in [ ttProcedure , ttFunction ] then:
        RecogniseAnonymousMethod
        //parameters to anonymous procedure/function
        if fcTokenList . FirstSolidTokenType = ttOpenBracket then:
            RecogniseActualParams
        exit
    { all kinds of reserved words can sometimes be param names
    thanks to COM and named params
    See LittleTest43.pas }
    if ( not ( lc . TokenType in EXPR_TYPES ) ) and StrIsAlphaNum ( lc . SourceCode ) and ( not IsIdentifierToken ( lc , idAllowDirectives ) ) then:
        { TridenT - test if token is the Reserved word ARRAY
      Sample Delphi2005 syntax :
      TbObj:= New(array[] of TObject, (S1, I, D1, D2, Etat, S2));
    }
        if lc . TokenType = ttArray then:
            RecogniseArrayType
        else:
            { quick surgery. Perhaps even a hack -
        reclasify the token, as it isn't what it thinks it is
        e.g. if this word is 'then', then
        we don't want a linbreak after it like in if statements }
            lc . TokenType := ttIdentifier
            Recognise ( ttIdentifier )

            { this must be a named value, e.g. "end = 3". See LittleTest43.pas for e.g.s }
            Recognise ( ttAssign )
            RecogniseExpr ( True )

    else if lc . TokenType = ttComma then:
        { See TestOleParam: "WordApp.Documents.Open('foo',,,,'bar');"
      params can be skipped
      I guess a missing param has a default value
    }
    else:
        RecogniseExpr ( True )

        { ole named param syntax, e.g.
      " MSWord.TextToTable(ConvertFrom := 2, NumColumns := 3);"
    }

        if fcTokenList . FirstSolidTokenType = ttAssign then:
            Recognise ( ttAssign )
            RecogniseExpr ( True )

        { str width specifiers e.g. " Str(val:0, S);" this is an odd wart on the syntax }
        else if fcTokenList . FirstSolidTokenType = ttColon then:
            { can be more than one of them }
            while fcTokenList . FirstSolidTokenType = ttColon do:
                Recognise ( ttColon )
                RecogniseExpr ( True )

function TBuildParseTree . AnonymousMethodNext : boolean:
    Result := False
    if fcTokenList . FirstSolidTokenType in [ ttProcedure , ttFunction ] then:
        Result := ( fcTokenList . SolidTokenType ( 2 ) in [ ttOpenBracket , ttColon , ttBegin , ttVar , ttConst , ttType ] )

procedure TBuildParseTree . CheckEnumeratorToken ( aCheckTwoTokens : boolean ):
    var
        lc : TSourceToken
    lc := fcTokenList . FirstSolidToken
    if ( lc <> nil ) and ( lc . TokenType = ttIdentifier ) and ( length ( lc . SourceCode ) = 10 ) and ( lowercase ( lc . SourceCode ) = 'enumerator' ) then:
        lc . TokenType := ttEnumerator
        lc . WordType := wtReservedWord
    if aCheckTwoTokens then:
        lc := fcTokenList . SolidToken ( 2 )
        if ( lc <> nil ) and ( lc . TokenType = ttIdentifier ) and ( length ( lc . SourceCode ) = 10 ) and ( lowercase ( lc . SourceCode ) = 'enumerator' ) then:
            lc . TokenType := ttEnumerator
            lc . WordType := wtReservedWord

procedure TBuildParseTree . RaiseParseError ( const aMessage : string ; aSourceToken : TSourceToken ):
    if Assigned ( aSourceToken ) then:
        raise TEParseError . Create ( aMessage , aSourceToken )
    else if fcRoot . LastLeaf is TSourceToken then:
        // $ (US): 2021-06-29 15:53:50 $
        //  Try to get a hint of the error location
        raise TEParseError . Create ( aMessage , TSourceToken ( fcRoot . LastLeaf ) )
    else:
        raise TEParseError . Create ( aMessage , nil )

procedure TBuildParseTree . RecogniseLiteralString:
    RecogniseNotSolidTokens

    PushNode ( nLiteralString )

    while fcTokenList . FirstTokenType in LiteralStringStarters do:
        case fcTokenList . FirstTokenType of:
            ttQuotedLiteralString:
                Recognise ( ttQuotedLiteralString )
            ttHat:
                Recognise ( ttHat )
                // followed by any single char token
                if fcTokenList . FirstTokenLength = 1 then:
                    Recognise ( fcTokenList . FirstTokenType )
                else:
                    RaiseParseError ( lisMsgUnexpectedTokenExpectedSingleChar , fcTokenList . FirstSolidToken )
            ttHash:
                Recognise ( ttHash )
                Recognise ( ttNumber )

    PopNode

procedure TBuildParseTree . RecogniseAsCast:
    Recognise ( ttAs )
    RecogniseIdentifier ( True , idStrict )

procedure TBuildParseTree . RecogniseAttributes:
    repeat:
        PushNode ( nAttribute )

        { Delphi.Net syntax for metadata in square brackets }
        Recognise ( ttOpenSquareBracket )
        while fcTokenList . FirstTokenType <> ttCloseSquareBracket do:
            Recognise ( fcTokenList . FirstTokenType )

        Recognise ( ttCloseSquareBracket )

        PopNode

        RecogniseNotSolidTokens
    until fcTokenList . FirstTokenType <> ttOpenSquareBracket

end.
