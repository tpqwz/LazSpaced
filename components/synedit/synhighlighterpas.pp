{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterPas.pas, released 2000-04-17.
The Original Code is based on the mwPasSyn.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Martin Waldenburg.
Portions created by Martin Waldenburg are Copyright (C) 1998 Martin Waldenburg.
All Rights Reserved.

Contributors to the SynEdit and mwEdit projects are listed in the
Contributors.txt file.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

$Id$

You may retrieve the latest version of this file at the SynEdit home page,
located at http://SynEdit.SourceForge.net

Known Issues:
-------------------------------------------------------------------------------}
{
@abstract(Provides a Pascal/Delphi syntax highlighter for SynEdit)
@author(Martin Waldenburg)
@created(1998, converted to SynEdit 2000-04-07)
@lastmod(2000-06-23)
The SynHighlighterPas unit provides SynEdit with a Object Pascal syntax highlighter.
An extra boolean property "D4Syntax" is included to enable the recognition of the
advanced features found in Object Pascal in Delphi 4.
}
unit SynHighlighterPas

{$I synedit.inc}
{$ModeSwitch advancedrecords}
{$WriteableConst off}

interface

uses SysUtils , Classes , fgl , Registry , Graphics , Generics . Defaults , SynEditHighlighterFoldBase , SynEditMiscProcs , SynEditTypes , SynEditHighlighter , SynEditTextBase , SynEditStrConst , SynEditMiscClasses , LazLoggerBase , LazEditMiscProcs , LazEditHighlighterUtils , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter , LazEditHighlighterFoldNodeHighlighter

type
    TSynPasStringMode = ( spsmDefault , spsmStringOnly , spsmNone )
    TSynPasMultilineStringMode = ( spmsmDoubleQuote )
    TSynPasMultilineStringModes = set of TSynPasMultilineStringMode

    // for custom token only
    TtkTokenKindEx = ( tkAsm , tkComment , tkIdentifier , tkKey , tkModifier , tkNull , tkNumber , tkSpace , tkString , tkSymbol , tkDirective , tkIDEDirective , tkUnknown , tkSlashComment , tkAnsiComment , tkBorComment )
    TtkTokenKindExs = set of TtkTokenKindEx

    TtkTokenKind = tkAsm .. tkUnknown
    TtkTokenKinds = set of TtkTokenKind

    // rsAnsi, rsBor, rsDirective are exclusive to each other
    // *) comment
    // { comment
    // // : Only if it's from the "start of line" (ignore lead whitespace). Used for calling SlashCommentProc
    // {%
    // {$
    // assembler block
    // Set by "property" kept until "read/write/...": property NAME [IDX: TTYPE]: TTYPE read ...
    // very first word after property (name of the property) or after read write in property (or after any operator within a property "default 0 + 1" (next token can **not** be read/write/index
    // [OPT] Either in property-index "foo[AIndex:int]" or in procedure param declaration
    // Program or Implementation
    // A source may only have one $mode directive
    // All mode/modeswitches must be before the first code statement
    // we need to detect:    type TFoo = procedure; // must not fold
    //                       var  foo: procedure;   // must not fold
    (* very first word after "=" or ":"
                              - NOT in PascalStatementBlocks
                              - also set after "OF" except in rsInProcHeader
                              - kept after "= TYPE" for "type foo = TYPE bar;"
                              - kept after "PACKED" for "packed record"
                            *)
    (* Anywhere where a type can be used or declared
                              - in var/const between ":"/"=" and ";"
                              - in type after "="
                              - in class/record
                              - procedure params after ":" (including procedure as type)
                              - property (including index type)
                           *)
    // between "=" and ";" (or block end) // a ^ means ctrl-char, not pointer to type
    // Detect if class/object is   type TFoo = class; // forward declaration
    //                                  TBar = class of TFoo;
    // or full class declaration  TFoo = class ... end;
    // Also included after class modifiers "sealed" and "abstract"
    // ends an ")" of inheritance / or goes to first ident after header
    // ends after "for name"
    (* between < and > of generic or specialize *)
    // anywhere where a ^ deref can happen "foo^", "foo^^", "foo()^", "foo[]^"
    // Declaration or implementation header of a Procedure, function, constructor...
    // after the semicolon that ended a "ProcHeader / proc-modifiers are possible
    // after function/procedure, up to "(" or ":" or ";" the NAME.NAME.NAME part
    // also unit NAME;
    // Encountered a procedure, function, property, constructor or destructor in a class
    // after ";" of a field (static needs highlight)
    // between raise and either ";" or "at"
    // used for: class of ... ;
    TRangeState = ( rsAnsi , rsBor , rsSlash , rsIDEDirective , rsDirective , rsAsm , rsProperty , rsInPropertyNameOrIndex , rsAtPropertyOrReadWrite , rsInParamDeclaration , rsInterface , rsImplementation , rsModeByDirectiveSet , rsModeByDirectiveLocked , rsAfterEqualOrColon , rsInTypeSpecification , rsAfterEqual , rsInClassHeader , rsInTypeHelper , rsInObjcProtocol , rsInGenericParams , rsInGenericConstraint , rsAfterIdentifierOrValue , rsAtCaseLabel , rsInProcHeader , rsWasInProcHeader , rsInProcName , rsAfterClassMembers , rsAfterClassField , rsInRaise , rsInTypedConst , rsSkipAllPasBlocks )
    TRangeStates = set of TRangeState

    // Just for the current token, unless renewed during parsing for the next token
    // Except, will be kept for: tkSpace, tkComment, tkIDEDirective, tkDirective, tkNull  // maybe in future line break
    // After ";" or begin,do,with,type (todo: const, var)...
    // TokenState can also be tsAfterTypedConst
    // Immediately after
    // Also sometime after ";" (in declarations) to prevent a type of name public/export/external to be highlighted
    // after "class" or "record": for "class helper"
    // [OPT] for rsInParamDeclaration
    // At the name of a specialize or generic
    // After the name of a specialize or generic
    // maybe "is nested"
    // TFoo = type
    //    >>> ONLY if type-helper enabled
    // var x absolute y;
    // type TFoo = reference to procedure
    // procedure Foo; public name 'bar';
    // procedure Foo; external 'x' name 'bar';
    // var Foo; public name 'bar';
    //    after public, export or external: "name" may follow
    //    >>> KEPT until ONE AFTER the ";" => to prevent next token from being mistaken
    // "external name name" (2nd name is a string constant)
    //    >>> Also SET BY "var"/"type"/"const" => to prevent next token from being mistaken
    // cvar;
    //    >>> KEPT until ONE AFTER the ";" => to prevent next token from being mistaken
    // may have deprecated 'hint message'
    // const foo: ___=___; public;
    //    >>> typed const can have modifiers
    //        Set AFTER ";"
    (* Last token was identifier (or predefind val/type like string)
                             The expression (type or value declaration) could end at this point.
                             (Or an operator could follow)
                             Only used in cfbtVarConstType // Only after : or =
                             Used to detect modifiers:
                             var foo: byte = deprecated + deprecated  deprecated 'old';
                             var foo: byte cvar;
                          *)
    // After the raise keyword (or "." or operator inside rsInRaise)
    // [OPT] In Code. For member detection
    //  Multi line double quoted string
    //  Multi line backtick string
    TTokenState = ( tsNone , tsAtBeginOfStatement , tsAfterVarConstType , tsAfterClass , tsAfterAnonProc , tsAtSpecializeName , tsAfterSpecializeName , tsAfterIs , tsAfterEqualThenType , tsAfterAbsolute , tsAfterReferenceTo , tsAfterExternal , tsAfterExternalName , tsAfterCvar , tsAfterDeprecated , tsAfterTypedConst , tsAtExpressionEnd , tsAfterRaise , tsAfterDot , tsInMultiLineStingDQ , tsInMultiLineStingTick )

    TTokenStates = set of TTokenState

const
    tsAnyAtBeginOfStatement = TTokenStates ( [ tsAtBeginOfStatement , tsAfterVarConstType , tsAfterTypedConst ] )

type

    (* Some Ranges/TokenStates are only required for specific highlights. If those Attr are not enabled the states are not required
  *)
    // ranges
    // ProcedureHeaderParamAttr or ProcedureHeaderTypeAttr
    // Only needed if PropertyNameAttr.IsEnabled
    // tokenstates
    // StructMemberAttr
    // extra attrib
    // other
    // generate stand-alone tokens for each comment (and nested comment) open/close
    TRequiredState = ( rrsInParamDeclaration , rrsInPropertyNameOrIndex , rtsAfterDot , reaGotoLabel , reaStructMemeber , reaProcName , reaPropertyName , reaProcParam , reaProcType , reaProcValue , reaProcResult , reaDeclVarName , reaDeclTypeName , reaDeclType , reaDeclValue , reCommentAnsi , reCommentCurly , reCommentSlash , reStringSingle , reStringHash , reStringCaret , reStringBacktick , reCommentSubTokens )
    TRequiredStates = set of TRequiredState

    (* TTokenExtraAttribs, TTokenTypeDeclExtraAttrib: Not persistent in range
     Like "FTokenId: TtkTokenKind", used only between "Next();" and "GetToken....();"
     Can hold extra info, e.g. which merge-attribute(s) to use.
  *)
    // a token (e.g. string, comment) is returned in parts. FTokenPos is not at the start of the token
    //teaCaseLabel,
    //teaPasDoc...,
    // identifier after a dot / only in code blocks
    TTokenExtraAttrib = ( eaPartTokenNotAtStart , eaPartTokenNotAtEnd , eaGotoLabel , eaStructMemeber , eaUnmatchedClosingBracket )
    TTokenExtraAttribs = set of TTokenExtraAttrib

    TTokenTypeDeclExtraAttrib = ( eaNone , eaProcName , eaPropertyName , eaProcParam , eaProcType , eaProcValue , eaProcResult , eaDeclVarName , eaDeclTypeName , eaDeclType , eaDeclValue , eaSpecializeParam , eaSpecializeParamAndProcName , eaGenericParam , eaGenericParamAndProcName , eaGenericConstraint , eaGenericConstraintAndProcName )

type
    // Do *not* change the order
    // Nested
    // Begin of Procedure
    // Var, ResourceString, Label // Config shared with Const/Type-Block
    // {$IfDef} directive, this is not counted in the Range-Node
    // {%Region} user folds, not counted in the Range-Node
    // (* ... *)
    // { ... }
    // //
    // "else" in case can have multiply statements
    // Internal type / not configurable
    //cfbtIfThen,
    // in class and record section
    // in class and record section
    TPascalCodeFoldBlockType = ( cfbtBeginEnd , cfbtTopBeginEnd , cfbtNestedComment , cfbtProcedure , cfbtUses , cfbtVarBlock , cfbtLocalVarBlock , cfbtClass , cfbtClassSection , cfbtUnitSection , cfbtProgram , cfbtUnit , cfbtRecord , cfbtTry , cfbtExcept , cfbtRepeat , cfbtAsm , cfbtCase , cfbtIfDef , cfbtRegion , cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment , cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse , cfbtRecordCase , cfbtRecordCaseSection , cfbtAnonymousProcedure , cfbtCaseElse , cfbtPackage , cfbtConstBlock , cfbtLocalConstBlock , cfbtClassConstBlock , cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock , cfbtLabelBlock , cfbtLocalLabelBlock , cfbtNone )
    TPascalCodeFoldBlockTypes = set of TPascalCodeFoldBlockType

const
    cfbtLastPublic = cfbtCaseElse
    cfbtFirstPrivate = cfbtPackage

    cfbtVarType = cfbtVarBlock deprecated 'use cfbtVarBlock / To be removed in 5.99'
    cfbtLocalVarType = cfbtLocalVarBlock deprecated 'use cfbtLocalVarBlock / To be removed in 5.99'

    CountPascalCodeFoldBlockOffset = Pointer ( PtrInt ( Integer ( high ( TPascalCodeFoldBlockType ) ) + 1 ) )

    cfbtAll = TPascalCodeFoldBlockTypes ( [ low ( TPascalCodeFoldBlockType ) .. high ( TPascalCodeFoldBlockType ) ] )

    // TODO recordcase needs fmMarkup
    PascalWordTripletRanges = TPascalCodeFoldBlockTypes ( [ cfbtBeginEnd , cfbtTopBeginEnd , cfbtProcedure , cfbtAnonymousProcedure , cfbtClass , cfbtProgram , cfbtRecord , cfbtRecordCase , cfbtTry , cfbtExcept , cfbtRepeat , cfbtAsm , cfbtCase , cfbtCaseElse , cfbtIfDef , cfbtRegion , cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo ] )
    //cfbtProcedure,//=need by nested proc?
    //cfbtCaseElse,
    PascalNoOutlineRanges = TPascalCodeFoldBlockTypes ( [ cfbtProgram , cfbtUnit , cfbtUnitSection , cfbtRegion , cfbtVarBlock , cfbtConstBlock , cfbtClassConstBlock , cfbtTypeBlock , cfbtClassTypeBlock , cfbtLabelBlock , cfbtLocalLabelBlock , cfbtIfDef , cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment , cfbtNestedComment ] )

    // restrict cdecl etc to places where they can be.
    // this needs a better parser
    // unitsection, actually interface only
    ProcModifierAllowed = TPascalCodeFoldBlockTypes ( [ cfbtNone , cfbtProcedure , cfbtProgram , cfbtClass , cfbtClassSection , cfbtRecord , cfbtUnitSection , cfbtVarBlock , cfbtLocalVarBlock , cfbtConstBlock , cfbtLocalConstBlock , cfbtClassConstBlock , cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock ] )
    // unitsection, actually interface only
    ProcModifierAllowedNoVar = TPascalCodeFoldBlockTypes ( [ cfbtNone , cfbtProcedure , cfbtProgram , cfbtClass , cfbtClassSection , cfbtRecord , cfbtUnitSection ] )

    PascalStatementBlocks = TPascalCodeFoldBlockTypes ( [ cfbtBeginEnd , cfbtTopBeginEnd , cfbtCase , cfbtTry , cfbtExcept , cfbtRepeat , cfbtCaseElse , cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse ] )

    // for case-else
    // only if cfbtExcept
    // the following statementblocks can only be nested in another statement.
    {cfbtTry,}
    cfbtEssential = TPascalCodeFoldBlockTypes ( [ cfbtClass , cfbtClassSection , cfbtRecord , cfbtUnitSection , cfbtProcedure , cfbtProgram , cfbtPackage , cfbtVarBlock , cfbtLocalVarBlock , cfbtConstBlock , cfbtLocalConstBlock , cfbtClassConstBlock , cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock , cfbtLabelBlock , cfbtLocalLabelBlock , cfbtAsm , cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment , cfbtNestedComment , cfbtCase , cfbtTry ] + ProcModifierAllowed + PascalStatementBlocks - [ cfbtBeginEnd , cfbtCase , cfbtExcept , cfbtRepeat , cfbtCaseElse , cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo ] )

    cfbtAnyTypeBlock = TPascalCodeFoldBlockTypes ( [ cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock ] )

    cfbtVarConstType = TPascalCodeFoldBlockTypes ( [ cfbtVarBlock , cfbtLocalVarBlock , cfbtConstBlock , cfbtLocalConstBlock , cfbtTypeBlock , cfbtLocalTypeBlock ] )

    cfbtVarConstTypeExt = TPascalCodeFoldBlockTypes ( [ cfbtVarBlock , cfbtLocalVarBlock , cfbtConstBlock , cfbtLocalConstBlock , cfbtClassConstBlock , cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock ] )

    // any var or field (but not param to proc)
    cfbtVarConstTypeExtOrClass = cfbtVarConstTypeExt + [ cfbtClass , cfbtClassSection , cfbtRecord , cfbtRecordCaseSection ]

    // Procedure (implementation and forward)
    // not type for var/type
    // forward declaration
    // e.g. in inc files that don't have program/unit
    cfbtAnyProcedureContext = [ cfbtProcedure , cfbtAnonymousProcedure , cfbtProgram , cfbtUnitSection , cfbtNone ]

    cfbtVarConstTypeLabel = TPascalCodeFoldBlockTypes ( [ cfbtVarBlock , cfbtLocalVarBlock , cfbtConstBlock , cfbtLocalConstBlock , cfbtTypeBlock , cfbtLocalTypeBlock , cfbtLabelBlock , cfbtLocalLabelBlock ] )

    cfbtVarConstTypeLabelExt = TPascalCodeFoldBlockTypes ( [ cfbtVarBlock , cfbtLocalVarBlock , cfbtConstBlock , cfbtLocalConstBlock , cfbtClassConstBlock , cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock , cfbtLabelBlock , cfbtLocalLabelBlock ] )

    //cfbtClassOrRecord

    // Nested
    // Begin of Procedure
    // Var, ResourceString, Label // Config shared with Const/Type-Block
    // {$IfDef} directive, this is not counted in the Range-Node
    // {%Region} user folds, not counted in the Range-Node
    // (* ... *)
    // { ... }
    // //
    // Internal type / not configurable
    // "else" in case can have multiply statements
    //cfbtIfThen,
    // cfbtConstBlock,
    // cfbtLocalConstBlock,
    // cfbtTypeBlock,
    // cfbtLocalTypeBlock,
    // cfbtLabelBlock,
    // cfbtLocalLabelBlock,
    PascalFoldTypeConfigMap : Array [ TPascalCodeFoldBlockType ] of TPascalCodeFoldBlockType = ( cfbtBeginEnd , cfbtTopBeginEnd , cfbtNestedComment , cfbtProcedure , cfbtUses , cfbtVarBlock , cfbtLocalVarBlock , cfbtClass , cfbtClassSection , cfbtUnitSection , cfbtProgram , cfbtUnit , cfbtRecord , cfbtTry , cfbtExcept , cfbtRepeat , cfbtAsm , cfbtCase , cfbtIfDef , cfbtRegion , cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment , cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse , cfbtRecordCase , cfbtRecordCaseSection , cfbtAnonymousProcedure , cfbtCaseElse , cfbtPackage , cfbtVarBlock , cfbtLocalVarBlock , cfbtClassConstBlock , cfbtVarBlock , cfbtLocalVarBlock , cfbtClassTypeBlock , cfbtVarBlock , cfbtLocalVarBlock , cfbtNone )

    // Nested
    // cfbtTopBeginEnd,   // Begin of Procedure
    // cfbtLocalVarBlock,
    // {$IfDef} directive, this is not counted in the Range-Node
    // {%Region} user folds, not counted in the Range-Node
    //cfbtAnsiComment,  // (* ... *)
    //cfbtBorCommand,   // { ... }
    // //
    // Internal type / not configurable
    // cfbtLocalConstBlock,
    // cfbtClassConstBlock,
    // cfbtLocalTypeBlock,
    //cfbtClassTypeBlock,
    // cfbtLocalLabelBlock,
    PascalFoldTypeCompatibility : Array [ TPascalCodeFoldBlockType ] of TPascalCodeFoldBlockType = ( cfbtBeginEnd , cfbtBeginEnd , cfbtNestedComment , cfbtProcedure , cfbtUses , cfbtVarBlock , cfbtVarBlock , cfbtClass , cfbtClassSection , cfbtUnitSection , cfbtProgram , cfbtUnit , cfbtRecord , cfbtTry , cfbtExcept , cfbtRepeat , cfbtAsm , cfbtCase , cfbtIfDef , cfbtRegion , cfbtNestedComment , cfbtNestedComment , cfbtSlashComment , cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse , cfbtRecordCase , cfbtRecordCaseSection , cfbtProcedure , cfbtCaseElse , cfbtPackage , cfbtConstBlock , cfbtConstBlock , cfbtConstBlock , cfbtTypeBlock , cfbtTypeBlock , cfbtTypeBlock , cfbtLabelBlock , cfbtLabelBlock , cfbtNone )

    FOLDGROUP_PASCAL = 1
    FOLDGROUP_REGION = 2
    FOLDGROUP_IFDEF = 3

type

    TPascalCompilerMode = ( pcmUnknown , pcmObjFPC , pcmDelphi , pcmDelphiUnicode , pcmFPC , pcmTP , pcmGPC , pcmMacPas , pcmIso , pcmExtPas )

    //pcsAdvancedRecords,
    TPascalCompilerModeSwitch = ( pcsNestedComments , pcsTypeHelpers , pcsObjectiveC1 , pcsObjectiveC2 , pcsFunctionReferences , pcsAnonymousFunctions )
    TPascalCompilerModeSwitches = set of TPascalCompilerModeSwitch

    // Var, Type, Const in global scope
    // Var, Type, Const in local (procedure) scope
    // Class, Object, Record in global type block
    // Class, Object, Record in local (procedure) type block
    // Includes Repeat
    TSynPasDividerDrawLocation = ( pddlUnitSection , pddlUses , pddlVarGlobal , pddlVarLocal , pddlStructGlobal , pddlStructLocal , pddlProcedure , pddlBeginEnd , pddlTry )

const

    // unit, uses
    // var
    // struct
    // proc, begin
    PasDividerDrawLocationDefaults : Array [ TSynPasDividerDrawLocation ] of Integer = ( 1 , 0 , 1 , 0 , 1 , 0 , 2 , 0 , 0 )

type

    { TSynPasSynCustomToken }

    TSynPasSynCustomToken = class:
        private
        FOnChange : TNotifyEvent
        FOnMarkupChange : TNotifyEvent
        procedure DoMarkupChaged ( Sender : TObject )
        procedure DoTokensChanged ( Sender : TObject )
        private
        FMarkup : TLazEditHighlighterAttributesModifier
        FMatchTokenKinds : TtkTokenKindExs
        FTokens : TStrings

        procedure SetMatchTokenKinds ( AValue : TtkTokenKindExs )
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property OnMarkupChange : TNotifyEvent read FOnMarkupChange write FOnMarkupChange
        public
        constructor Create
        destructor Destroy; override;
        property MatchTokenKinds : TtkTokenKindExs read FMatchTokenKinds write SetMatchTokenKinds
        property Tokens : TStrings read FTokens
        property Markup : TLazEditHighlighterAttributesModifier read FMarkup

    TSynPasRangeInfo = record:
        EndLevelIfDef : Smallint
        MinLevelIfDef : Smallint
        EndLevelRegion : Smallint
        MinLevelRegion : Smallint

    TSynPasFullRangeInfo = record:
        Rng : Pointer
        Info : TSynPasRangeInfo

    { TSynHighlighterPasRangeList }

    TSynHighlighterPasRangeList = class ( specialize TGenLazHighlighterLineRangeShiftList < TSynPasFullRangeInfo > ):
        private
        FCompilerMode : TPascalCompilerMode
        FCompilerModeLocked : Boolean
        FModeSwitches : TPascalCompilerModeSwitches
        FModeSwitchesLocked : TPascalCompilerModeSwitches
        function GetTSynPasRangeInfo ( Index : Integer ) : TSynPasRangeInfo
        procedure SetTSynPasRangeInfo ( Index : Integer ; const AValue : TSynPasRangeInfo )
        public
        property PasRangeInfo [ Index : Integer ] : TSynPasRangeInfo read GetTSynPasRangeInfo write SetTSynPasRangeInfo
        property CompilerMode : TPascalCompilerMode read FCompilerMode write FCompilerMode
        property ModeSwitches : TPascalCompilerModeSwitches read FModeSwitches write FModeSwitches
        property CompilerModeLocked : Boolean read FCompilerModeLocked write FCompilerModeLocked
        property ModeSwitchesLocked : TPascalCompilerModeSwitches read FModeSwitchesLocked write FModeSwitchesLocked

    { TSynPasSynExprFold
     A fold block (if/case/try) that was opened by a statement expression
     e.g. "Foo(if a then b else c)" }
    TSynPasSynExprFold = packed record:
        FoldDepth : SmallInt
        // nest-level (CurrentCodeNestBlockLevel) of the fold block
        BracketLevel : SmallInt
        // BracketNestLevel at the start of the expression

const
    MaxPasExprFoldNest = 16

type

    { TSynPasSynRange }

    TSynPasSynRange = class ( TSynCustomHighlighterRange ):
        private
        FMode : TPascalCompilerMode
        FBracketNestLevel , FRoundBracketNestLevel : Integer
        FLastLineCodeFoldLevelFix : integer
        FModeSwitches : TPascalCompilerModeSwitches
        FPasFoldFixLevel : Smallint
        FSpecializeBracketNestLevel : integer
        FTokenState : TTokenState
        FAtExpressionStart : Boolean
        FExprFoldCount : Byte
        FExprFolds : array [ 0 .. MaxPasExprFoldNest - 1 ] of TSynPasSynExprFold
        procedure SetBracketNestLevel ( AValue : integer ); inline;
        public
        procedure Clear; override;
        function Compare ( Range : TLazHighlighterRange ) : integer; override;
        procedure Assign ( Src : TLazHighlighterRange ); override;
        function MaxFoldLevel : Integer; override;
        procedure ResetBracketNestLevel
        procedure IncBracketNestLevel
        procedure DecBracketNestLevel
        procedure IncRoundBracketNestLevel
        procedure DecRoundBracketNestLevel
        procedure ResetSpecializeBracketNestLevel
        procedure IncSpecializeBracketNestLevel
        procedure DecSpecializeBracketNestLevel
        procedure DecLastLineCodeFoldLevelFix
        procedure DecLastLinePasFoldFix
        function PushExprFold ( AFoldDepth , ABracketLevel : integer ) : boolean
        procedure PruneExprFolds ( AMaxFoldDepth : integer )
        function HasExprFoldAtDepth ( AFoldDepth : integer ) : boolean
        function TopExprFold : TSynPasSynExprFold; inline;
        property ExprFoldCount : Byte read FExprFoldCount
        property Mode : TPascalCompilerMode read FMode write FMode
        property ModeSwitches : TPascalCompilerModeSwitches read FModeSwitches write FModeSwitches
        (* BracketNestLevel counts only within the current "fold" (or expression).
       It is reset for
       - RecordCaseSection
       - anonymous proc  // ProcHeader aka start of a new procedure
       - any "begin", "end", "repeat", "while", "for", "raise", "case" statement
       - unit section
    *)
        property BracketNestLevel : integer read FBracketNestLevel write SetBracketNestLevel
        (* RoundBracketNestLevel keeps counting
       They can occur **around** an anonymous proc, and must be kept counting.
       TODO: they should reset at the end of blocks, the the value they had at the start
    *)
        property RoundBracketNestLevel : integer read FRoundBracketNestLevel
        property SpecializeBracketNestLevel : integer read FSpecializeBracketNestLevel
        property LastLineCodeFoldLevelFix : integer read FLastLineCodeFoldLevelFix write FLastLineCodeFoldLevelFix
        property PasFoldFixLevel : Smallint read FPasFoldFixLevel write FPasFoldFixLevel
        property TokenState : TTokenState read FTokenState write FTokenState
        property AtExpressionStart : Boolean read FAtExpressionStart write FAtExpressionStart

    TProcTableProc = procedure of object

    PIdentFuncTableFunc = ^ TIdentFuncTableFunc
    TIdentFuncTableFunc = function : TtkTokenKind of object

    // ProcedureHeaderType/Value and DeclarationType/Value
    // Apply to Identifier only
    // Apply to Identifier and Keywords like "String"
    // Apply to Identifier and all Keywords ("array", "set")
    // Apply even to sympols like ^ or ()
    TSynPasTypeAttributeMode = ( tamIdentifierOnly , tamPredefinedNames , tamKeywords , tamKeywordsAndSymbols )

    (* In procedure/function names
     function Bar<B>
     function TClass<A>.Bar<B>
  *)
    // Highlight <,> with the ProcNameAttr
    // Highlight GenParam/Constraint (ident)  with the ProcNameAttr
    // Highlight GenParam/Constraint (pre-defined, incl. ident) with the ProcNameAttr
    // Highlight GenParam/Constraint (keyword, incl predef,ident) with the ProcNameAttr
    // Space and operators syms in the gen param
    // Do not Highlight GenParam with GenericParamAttr / GenericConstraintAttr
    TProcNameAttrbuteMode = ( pamDots , pamGenParamSeparator , pamGenParamIdent , pamGenParamPreDef , pamGenParamKeyword , pamGenParamSym , pamSupressGenParamAttr )
    TProcNameAttrbuteModes = set of TProcNameAttrbuteMode

    { TSynPasSyn }

    TSynPasSyn = class ( TSynCustomFoldHighlighter ):
        private
        type
            TSynPasAttribute = ( attribAsm , attribComment , attribIdentifier , attribKey , attribModifier , attribNumber , attribSpace , attribString , attribSymbol , attribGotoLabel , attribDirective )
            TSynPasAttributeMod = ( attribCommentAnsi , attribCommentCurly , attribCommentSlash , attribStringSingle , attribStringHash , attribStringCaret , attribStringBacktick , attribIDEDirective , attribProcedureHeaderName , attribPropertyName , attribProcedureHeaderParam , attribProcedureHeaderType , attribProcedureHeaderValue , attribProcedureHeaderResult , attribDeclarationVarConstName , attribDeclarationTypeName , attribDeclarationType , attribDeclarationValue , attribSpecializeParam , attribGenericParam , attribGenericConstraint , attribStructMember , attribCaseLabel , attribPasDocKeyWord , attribPasDocSymbol , attribPasDocUnknown )
            (* TTokenKindExtraDetail: Not persistent in range
       Like "FTokenId: TtkTokenKind", used only between "Next();" and "GetToken....();"
       Can hold extra info, e.g. which merge-attribute(s) to use.
    *)
            // generic <>
            // generic :; for constraints
            // generic/specialize
            // specialize <>
            TTokenKindExtraDetail = ( tkeUnknown , tkeGenParamOpen , tkeGenParamClose , tkeGenParamColon , tkeGenParamSemi , tkeGenParamComma , tkeSpecParamOpen , tkeSpecParamClose , tkeProcNameDot , tkeAnsiCommentOpen , tkeAnsiCommentClose , tkeBorCommentOpen , tkeBorCommentClose , tkeDirectiveCommentOpen , tkeDirectiveCommentClose )
        private
        const tkeGenParamLow = tkeGenParamOpen
        tkeGenParamHigh = tkeGenParamComma

        PAS_BRACKET_KIND_TOKEN_COUNT = 9
        PAS_BRACKET_KIND_TOKENS : array [ Boolean , 0 .. PAS_BRACKET_KIND_TOKEN_COUNT - 1 ] of string = ( ( ')' , ']' , '}' , '>' , '*)' , '''' , '''''' , '"' , '`' ) , ( '(' , '[' , '{' , '<' , '(*' , '''' , '''''' , '"' , '`' ) )

        private
        type
            TSynPasSynCustomTokenInfoListEx = record:
                TokenKind : TtkTokenKindEx
                List : TStringList
            PSynPasSynCustomTokenInfoListEx = ^ TSynPasSynCustomTokenInfoListEx
        private
        FCaseLabelAttriMatchesElseOtherwise : Boolean
        FCompilerModeLocked : Boolean
        FModeSwitchesLocked : TPascalCompilerModeSwitches
        FPasAttributes : array [ TSynPasAttribute ] of TLazEditHighlighterAttributes
        FPasAttributesMod : array [ TSynPasAttributeMod ] of TLazEditHighlighterAttributesModifier
        FNestedBracketAttribs : TLazEditTextAttributeModifierCollection
        FGenericConstraintAttributeMode : TSynPasTypeAttributeMode
        FProcNameImplAttributeMode : TProcNameAttrbuteModes
        FProcNameIntfAttributeMode : TProcNameAttrbuteModes
        FHighNestedBracketAttrib : integer
        FSpecializeParamAttributeMode : TSynPasTypeAttributeMode
        FSynCustomTokens : array of TSynPasSynCustomToken
        FNeedCustomTokenBuild : boolean
        FCustomTokenInfo : array [ byte ] of record MatchTokenKinds : TtkTokenKindExs ; Lists : array of TSynPasSynCustomTokenInfoListEx ; end
        FCustomTokenMarkup , FCustomCommentTokenMarkup : TLazEditHighlighterAttributesModifier

        fAsmStart : Boolean
        FExtendedKeywordsMode : Boolean
        FUsePasDoc , FIsPasDocKey , FIsPasUnknown , FIsPasDocSym , FIsInSlash : Boolean
        FPasDocWordList : TStringList
        FDeclaredTypeAttributeMode : TSynPasTypeAttributeMode
        FDeclaredValueAttributeMachesStringNum : Boolean
        FDeclaredValueAttributeMode : TSynPasTypeAttributeMode
        FStartCodeFoldBlockLevel : integer
        // TODO: rename FStartNestedFoldBlockLevel
        FPasStartLevel : Smallint
        fRange : TRangeStates
        FOldRange : TRangeStates
        FTokenState , FNextTokenState , FLastTokenState : TTokenState
        FAtExpressionStart : Boolean
        // the last token (ignoring spaces/comments) was ":=", "(", ",", an operator
        FNextAtExprStart : Boolean
        FRangeCompilerMode : TPascalCompilerMode
        FRangeModeSwitches : TPascalCompilerModeSwitches
        FRequiredStates , FRequiredStatesAtLastLineInit : TRequiredStates
        FStringKeywordMode : TSynPasStringMode
        FStringMultilineMode : TSynPasMultilineStringModes
        FSynPasRangeInfo : TSynPasRangeInfo
        FAtLineStart , FAtSlashStart , FHadSlashLastLine , FInString : Boolean
        // Line had only spaces or comments sofar
        fLineLen : integer
        fProcTable : array [ #0 .. #255 ] of TProcTableProc
        Run : LongInt
        // current parser postion in LinePtr
        fStringLen : Integer
        // current length of hash
        fToIdent : integer
        // start of current identifier in LinePtr
        fIdentFuncTable : array [ 0 .. 220 ] of TIdentFuncTableFunc
        fTokenPos : Integer
        // start of current token in LinePtr
        FTokenID : TtkTokenKind
        FTokenHashKey : Integer
        FTokenExtraKind : TTokenKindExtraDetail
        FTokenExtraAttribs : TTokenExtraAttribs
        FTokenTypeDeclExtraAttrib , FLastTokenTypeDeclExtraAttrib : TTokenTypeDeclExtraAttrib
        FTokenIsCaseLabel : Boolean
        FTokenIsValueOrTypeName : Boolean
        FCompilerMode , FDefaultCompilerMode : TPascalCompilerMode
        FModeSwitches , FDefaultModeSwitches : TPascalCompilerModeSwitches
        FModeSwitchesLoaded , FDefaultModeSet : Boolean
        fD4syntax : boolean
        // Divider
        FDividerDrawConfig : Array [ TSynPasDividerDrawLocation ] of TLazEditDividerDrawConfig
        FStoreModesPerFile : boolean

        procedure DoCustomTokenChanged ( Sender : TObject )
        procedure DoReadLfmNestedComments ( Reader : TReader )
        procedure DoReadLfmTypeHelpers ( Reader : TReader )
        function GetModeSwitchesStored : Boolean
        function GetNestedComments : boolean; deprecated;
        function GetTypeHelpers : boolean; deprecated;
        procedure RebuildCustomTokenInfo
        function GetCustomTokenCount : integer
        procedure CreateAttribute ( AnIndex : TSynPasAttribute ; AClass : TLazEditHighlighterAttributesClass ; ACaption : PString ; AStoredName : String )
        procedure CreateAttribute ( AnIndex : TSynPasAttribute ; AClass : TLazEditHighlighterAttributesClass ; ACaption : PString ; AStoredName : String ; ASupportedFeatures : TLazTextAttributeFeatures )
        procedure CreateAttribute ( AnIndex : TSynPasAttributeMod ; AClass : TLazEditHighlighterAttributesModifierClass ; ACaption : PString ; AStoredName : String )
        procedure CreateAttribute ( AnIndex : TSynPasAttributeMod ; AClass : TLazEditHighlighterAttributesModifierClass ; ACaption : PString ; AStoredName : String ; ASupportedFeatures : TLazTextAttributeFeatures )
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ); overload;
        procedure SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes_Eol ); overload;
        procedure SetAttribute ( AnIndex : TSynPasAttributeMod ; AValue : TLazEditHighlighterAttributesModifier_Eol ); overload;
        procedure SetAttribute ( AnIndex : TSynPasAttributeMod ; AValue : TLazEditHighlighterAttributesModifier ); overload;
        function GetAttribute ( AnIndex : TSynPasAttribute ) : TLazEditHighlighterAttributes; overload;
        function GetAttribute_Eol ( AnIndex : TSynPasAttribute ) : TLazEditHighlighterAttributes_Eol; overload;
        function GetAttribute_ModEol ( AnIndex : TSynPasAttributeMod ) : TLazEditHighlighterAttributesModifier_Eol; overload;
        function GetAttribute_Mod ( AnIndex : TSynPasAttributeMod ) : TLazEditHighlighterAttributesModifier; overload;
        procedure SetCaseLabelAttriMatchesElseOtherwise ( AValue : Boolean )
        procedure SetCustomTokenCount ( AValue : integer )
        function GetCustomTokens ( AnIndex : integer ) : TSynPasSynCustomToken
        function GetPasCodeFoldRange : TSynPasSynRange; inline;
        procedure PasDocAttrChanged ( Sender : TObject )
        procedure SetStoreModesPerFile ( AValue : boolean )
        function SwitchesForMode ( const AValue : TPascalCompilerMode ) : TPascalCompilerModeSwitches
        procedure SetCompilerModeLocked ( AValue : Boolean )
        procedure SetModeSwitchesLocked ( AValue : TPascalCompilerModeSwitches )
        procedure SetCompilerMode ( const AValue : TPascalCompilerMode )
        procedure SetGenericConstraintAttributeMode ( AValue : TSynPasTypeAttributeMode )
        procedure SetProcNameImplAttributeMode ( AValue : TProcNameAttrbuteModes )
        procedure SetProcNameIntfAttributeMode ( AValue : TProcNameAttrbuteModes )
        procedure SetModeSwitches ( AValue : TPascalCompilerModeSwitches )
        procedure SetDeclaredTypeAttributeMode ( AValue : TSynPasTypeAttributeMode )
        procedure SetDeclaredValueAttributeMachesStringNum ( AValue : Boolean )
        procedure SetDeclaredValueAttributeMode ( AValue : TSynPasTypeAttributeMode )
        procedure SetExtendedKeywordsMode ( const AValue : Boolean )
        procedure SetNestedBracketAttribs ( AValue : TLazEditTextAttributeModifierCollection )
        procedure SetSpecializeParamAttributeMode ( AValue : TSynPasTypeAttributeMode )
        procedure SetStringKeywordMode ( const AValue : TSynPasStringMode )
        procedure SetStringMultilineMode ( const AValue : TSynPasMultilineStringModes )
        procedure SetNestedComments ( AValue : boolean ); deprecated;
        procedure SetTypeHelpers ( AValue : boolean ); deprecated;
        function TextComp ( aText : PChar ) : Boolean
        function KeyHash : Integer; inline;
        function KeyHash ( Start : PChar ) : Integer
        function Func15 : TtkTokenKind
        function Func19 : TtkTokenKind
        function Func20 : TtkTokenKind
        function Func21 : TtkTokenKind
        function Func23 : TtkTokenKind
        function Func25 : TtkTokenKind
        function Func27 : TtkTokenKind
        function Func28 : TtkTokenKind
        function Func29 : TtkTokenKind
        // "on"
        function Func32 : TtkTokenKind
        function Func33 : TtkTokenKind
        function Func35 : TtkTokenKind
        function Func37 : TtkTokenKind
        function Func38 : TtkTokenKind
        function Func39 : TtkTokenKind
        function Func40 : TtkTokenKind
        function Func41 : TtkTokenKind
        function Func42 : TtkTokenKind
        // "alias", "final"
        function Func44 : TtkTokenKind
        function Func45 : TtkTokenKind
        function Func46 : TtkTokenKind
        // "sealed"
        function Func47 : TtkTokenKind
        function Func49 : TtkTokenKind
        function Func52 : TtkTokenKind
        function Func54 : TtkTokenKind
        function Func55 : TtkTokenKind
        function Func56 : TtkTokenKind
        function Func57 : TtkTokenKind
        function Func58 : TtkTokenKind
        function Func59 : TtkTokenKind
        function Func60 : TtkTokenKind
        function Func61 : TtkTokenKind
        function Func63 : TtkTokenKind
        function Func64 : TtkTokenKind
        function Func65 : TtkTokenKind
        function Func66 : TtkTokenKind
        function Func67 : TtkTokenKind
        function Func69 : TtkTokenKind
        function Func71 : TtkTokenKind
        function Func72 : TtkTokenKind
        function Func73 : TtkTokenKind
        function Func75 : TtkTokenKind
        function Func76 : TtkTokenKind
        function Func79 : TtkTokenKind
        function Func81 : TtkTokenKind
        function Func84 : TtkTokenKind
        function Func85 : TtkTokenKind
        function Func86 : TtkTokenKind
        function Func87 : TtkTokenKind
        function Func88 : TtkTokenKind
        function Func89 : TtkTokenKind
        function Func91 : TtkTokenKind
        function Func92 : TtkTokenKind
        function Func94 : TtkTokenKind
        function Func95 : TtkTokenKind
        function Func96 : TtkTokenKind
        function Func97 : TtkTokenKind
        function Func98 : TtkTokenKind
        function Func99 : TtkTokenKind
        function Func100 : TtkTokenKind
        function Func101 : TtkTokenKind
        function Func102 : TtkTokenKind
        function Func103 : TtkTokenKind
        function Func105 : TtkTokenKind
        function Func106 : TtkTokenKind
        function Func108 : TtkTokenKind
        // "operator"
        function Func111 : TtkTokenKind
        // "vectorcall"
        function Func112 : TtkTokenKind
        // "requires"
        function Func117 : TtkTokenKind
        function Func122 : TtkTokenKind
        // "otherwise"
        function Func124 : TtkTokenKind
        function Func125 : TtkTokenKind
        function Func126 : TtkTokenKind
        function Func128 : TtkTokenKind
        function Func129 : TtkTokenKind
        function Func130 : TtkTokenKind
        function Func132 : TtkTokenKind
        function Func133 : TtkTokenKind
        function Func136 : TtkTokenKind
        function Func139 : TtkTokenKind
        function Func141 : TtkTokenKind
        function Func142 : TtkTokenKind
        // "experimental"
        function Func143 : TtkTokenKind
        function Func144 : TtkTokenKind
        function Func151 : TtkTokenKind
        // "unimplemented"
        function Func158 : TtkTokenKind
        // "unicodestring"
        function Func166 : TtkTokenKind
        function Func167 : TtkTokenKind
        function Func168 : TtkTokenKind
        function Func170 : TtkTokenKind
        function Func178 : TtkTokenKind
        function Func181 : TtkTokenKind
        function Func191 : TtkTokenKind
        function Func220 : TtkTokenKind
        function IsPublicOrExternalOrExport ( tfb : TPascalCodeFoldBlockType ) : Boolean; inline;
        function IsCallingConventionModifier ( tfb : TPascalCodeFoldBlockType ) : Boolean; inline;
        function IsCallingConventionModifier ( const AnUpperKey : string ) : Boolean; inline;
        function IsCallingConventionModifier ( const AnUpperKey : string ; tfb : TPascalCodeFoldBlockType ) : Boolean; inline;
        function DoCallingConventionModifier : TtkTokenKind; inline;
        function IsHintModifier ( tfb : TPascalCodeFoldBlockType ) : Boolean; inline;
        function IsHintModifier ( const AnUpperKey : string ) : Boolean; inline;
        function IsHintModifier ( const AnUpperKey : string ; tfb : TPascalCodeFoldBlockType ) : Boolean; inline;
        function DoHintModifier : TtkTokenKind; inline;
        // type foo = XXX   or var a: XXXX   or const ...
        function CouldBeAtStartOfTypeDef : Boolean; inline;
        function IsClassSection : Boolean; inline;
        function IsClassSection ( const AnUpperKey : string ) : Boolean; inline;
        function DoClassSection : TtkTokenKind; inline;
        // inline, noinline, overload
        function IsProcModifier : Boolean; inline;
        function IsVirtualityModifier : Boolean; inline;
        function IsVirtualityModifier ( const AnUpperKey : string ) : Boolean; inline;
        function DoVirtualityModifier : TtkTokenKind; inline;
        function IsPropertyDefinitionKey : Boolean; inline;
        function IsPropertyDefinitionKey ( const AnUpperKey : string ) : Boolean; inline;
        function DoPropertyDefinitionKey : TtkTokenKind; inline;
        procedure DoProcFuncHeader ( AnInClassFolds : TPascalCodeFoldBlockTypes ); inline;
        procedure DoCodeBlockStatement; inline;
        function AltFunc : TtkTokenKind
        procedure InitIdent
        function IdentKind ( p : integer ) : TtkTokenKind
        procedure MakeMethodTables
        procedure AddressOpProc
        procedure AsciiCharProc
        function CheckPasDoc ( APeekOnly : Boolean = False ) : boolean
        procedure AnsiProc
        procedure BorProc
        procedure BraceOpenProc
        procedure BacktickProc
        procedure BacktickContinueProc
        procedure ColonProc
        procedure GreaterProc
        procedure CRProc
        procedure DirectiveProc
        procedure IdentProc
        procedure HexProc
        procedure BinaryProc
        procedure OctalProc
        procedure LFProc
        procedure LowerProc
        procedure CaretProc
        procedure NullProc
        procedure NumberProc
        procedure PointProc
        procedure RoundOpenProc
        procedure RoundCloseProc
        procedure SquareOpenProc
        procedure SquareCloseProc
        procedure EqualSignProc
        procedure CommaProc
        procedure SemicolonProc
        //mh 2000-10-08
        procedure SlashProc
        procedure SlashContinueProc
        procedure SlashCommentProc
        procedure SpaceProc
        procedure StringProc
        procedure DoubleQuoteProc
        procedure StringProc_MultiLineDQ
        procedure SymbolProc
        procedure UnknownProc
        procedure SetD4syntax ( const Value : boolean )

        function CanApplyExtendedDeclarationAttribute ( AMode : TSynPasTypeAttributeMode ) : boolean; inline;
        function GetCustomSymbolToken ( ATokenID : TtkTokenKindEx ; ALen : integer ; out ACustomMarkup : TLazEditHighlighterAttributesModifier ; APeekOnly : boolean = False ) : boolean; inline;
        function GetCustomTokenAndNext ( ATokenID : TtkTokenKindEx ; out ACustomMarkup : TLazEditHighlighterAttributesModifier ; APeekOnly : boolean = False ) : boolean; inline;
        function GetCustomToken ( ATokenID : TtkTokenKindEx ; AnHash : byte ; ATokenStart : PChar ; ATokenLen : integer ; out ACustomMarkup : TLazEditHighlighterAttributesModifier ) : boolean; inline;
        procedure CheckForAdditionalAttributes

        // Divider
        procedure CreateDividerDrawConfig
        procedure DestroyDividerDrawConfig
        protected
        function KeyComp ( const aKey : string ) : Boolean
        function KeyCompU ( const AnUpperKey : string ) : Boolean
        // Only a..z / Key must be already uppercase
        function KeyCompEx ( AText1 , AText2 : pchar ; ALen : Integer ) : Boolean
        function GetIdentChars : TSynIdentChars; override;
        procedure DoConfigChanged; override;
        protected
        procedure DoAfterOperator; inline;
        procedure EndStatement ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFolds : TPascalCodeFoldBlockTypes ); inline;
        // "Range"
        procedure EndStatementLastLine ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFolds : TPascalCodeFoldBlockTypes ); inline;
        function GetRangeClass : TLazHighlighterRangeClass; override;
        procedure CreateRootCodeFoldBlock; override;
        function CreateRangeList ( ALines : TLazEditStringsBase ) : TLazHighlighterLineRangeList; override;
        procedure DoCurrentLinesChanged; override;
        // Returns true if range changed
        function UpdateRangeInfoAtEOL : Boolean; override;
        function DoPrepareLines ( AFirstLineIdx : IntIdx ; AMinimumRequiredLineIdx : IntIdx = - 1 ; AMaxTime : integer = 0 ) : integer; override;
        property PasCodeFoldRange : TSynPasSynRange read GetPasCodeFoldRange
        function TopPascalCodeFoldBlockType ( DownIndex : Integer = 0 ) : TPascalCodeFoldBlockType
        function HasRangeCompilerModeswitch ( AModeSwitch : TPascalCompilerModeSwitch ) : Boolean; inline;
        // Open/Close Folds
        function HasRangeCompilerModeswitch ( AModeSwitches : TPascalCompilerModeSwitches ) : Boolean; inline;
        procedure GetTokenBounds ( out LogX1 , LogX2 : Integer ); override;
        // only if in current line
        function NextTokenIsProcedureName ( CheckModifiers : boolean = False ) : boolean; inline;
        function ScanAheadForNextToken ( RunOffs : Integer ; out AFndLine : String ; out ATokStart , ATokLen : integer ; MaxLineCnt : Integer = 1000 ) : Boolean
        //inline;
        function IsAnonymousFunc ( RunOffs : Integer ; AnIsFunction : boolean ) : Boolean

        function StartPascalCodeFoldBlock ( ABlockType : TPascalCodeFoldBlockType ; ForceDisabled : Boolean = False ) : Boolean
        procedure EndPascalCodeFoldBlock ( NoMarkup : Boolean = False ; UndoInvalidOpen : Boolean = False )
        // Statement expressions: if-, case-, try-except-expression
        function StartPascalExprFoldBlock ( ABlockType : TPascalCodeFoldBlockType ) : Boolean
        function TopFoldIsExpression : Boolean
        procedure CloseExprIfElseFolds
        procedure CloseExprFoldsAtBracket ( AIsComma : Boolean )
        function DoEndOfExprFold : Boolean
        procedure CloseBeginEndBlocksBeforeProc
        procedure SmartCloseBeginEndBlocks ( SearchFor : TPascalCodeFoldBlockType )
        procedure EndPascalCodeFoldBlockLastLine
        procedure StartCustomCodeFoldBlock ( ABlockType : TPascalCodeFoldBlockType )
        procedure EndCustomCodeFoldBlock ( ABlockType : TPascalCodeFoldBlockType )
        function CloseOneFold ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFold : TPascalCodeFoldBlockType ) : TPascalCodeFoldBlockType; inline;
        function CloseOneFold ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFolds : TPascalCodeFoldBlockTypes ) : TPascalCodeFoldBlockType; inline;
        function CloseFolds ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFolds : TPascalCodeFoldBlockTypes ) : TPascalCodeFoldBlockType; inline;
        // Info about Folds
        procedure CollectNodeInfo ( FinishingABlock : Boolean ; ABlockType : Pointer ; LevelChanged : Boolean ); override;
        procedure ScanFoldNodeInfo ( ); override;
        //EndOffs: Integer;
        procedure DoInitNode ( var Node : TLazEditFoldNodeInfo ; FinishingABlock : Boolean ; ABlockType : Pointer ; aActions : TSynFoldActions ; AIsFold : Boolean ); override;
        protected
        function GetBracketKinds ( AnIndex : integer ; AnOpeningToken : boolean ) : String; override;
        function LastLinePasFoldLevelFix ( Index : Integer ; AType : Integer = 1 ; AIncludeDisabled : Boolean = False ) : integer
        // TODO deprecated; // foldable nodes

        // Divider
        function GetDrawDivider ( Index : integer ) : TLazEditDividerDrawConfigSetting; override;
        function GetDividerDrawConfig ( Index : Integer ) : TLazEditDividerDrawConfig; override;
        // Fold Config
        function GetDividerDrawConfigCount : Integer; override;
        function CreateFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig; override;
        function GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig; override;
        function GetFoldConfigCount : Integer; override;
        function GetFoldConfigInternalCount : Integer; override;
        procedure DoFoldConfigChanged ( Sender : TObject ); override;
        procedure DefineProperties ( Filer : TFiler ); override;
        function GetInitialDefaultFileFilterMask : string; override;
        public
        class function GetCapabilities : TSynHighlighterCapabilities; override;
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetEol : Boolean; override;
        function GetRange : Pointer; override;
        function GetToken : string; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenAttributeEx : TLazCustomEditTextAttribute; override;
        function GetTokenID : TtkTokenKind
        function GetTokenKind : integer; override;
        function GetTokenPos : Integer; override;
        function GetTokenLen : Integer; override;
        function GetTokenClass : TLazEditTokenClass; override;
        function GetTokenDetails : TLazEditTokenDetails; override;
        function GetTokenDetailsMask : TLazEditTokenDetails; override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetTokenIsComment : Boolean
        function GetTokenIsCommentStart ( AnIgnoreMultiLineSlash : Boolean = False ) : Boolean
        function GetTokenIsCommentEnd : Boolean
        function IsKeyword ( const AKeyword : string ) : boolean; override;
        procedure Next; override;
        procedure SetIsInNextToEOL
        experimental
        // scan without extra colors

        procedure ResetRange; override;
        procedure InitForScanningLine; override;
        procedure SetRange ( Value : Pointer ); override;
        function GetEndOfLineAttributeEx : TLazCustomEditTextAttribute; override;
        function BracketKindCount : integer; override;
        function GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean; override;
        function UseUserSettings ( settingIndex : integer ) : boolean; override;
        procedure EnumUserSettings ( settings : TStrings ); override;
        function IsLineStartingInDirective ( ALineIndex : TLineIdx ) : Boolean
        // Info about Folds
        //function FoldBlockOpeningCount(ALineIndex: TLineIdx; const AFilter: TSynFoldBlockFilter): integer; override; overload;
        //function FoldBlockClosingCount(ALineIndex: TLineIdx; const AFilter: TSynFoldBlockFilter): integer; override; overload;
        function FoldBlockEndLevel ( ALineIndex : TLineIdx ; const AFilter : TSynFoldBlockFilter ) : integer; override; overload;
        function FoldBlockMinLevel ( ALineIndex : TLineIdx ; const AFilter : TSynFoldBlockFilter ) : integer; override; overload;
        function FoldBlockNestedTypes ( ALineIndex : TLineIdx ; ANestIndex : Integer ; out AType : Pointer ; const AFilter : TSynFoldBlockFilter ) : boolean; override; overload;
        function FoldTypeCount : integer; override;
        // accesses FoldNodeInfo
        function FoldTypeAtNodeIndex ( ALineIndex , FoldIndex : Integer ; UseCloseNodes : boolean = false ) : integer; override;
        // accesses FoldNodeInfo
        function FoldLineLength ( ALineIndex , FoldIndex : Integer ) : integer; override;
        // accesses FoldNodeInfo
        function FoldEndLine ( ALineIndex , FoldIndex : Integer ) : integer; override;
        property CustomTokenCount : integer read GetCustomTokenCount write SetCustomTokenCount
        property CustomTokens [ AnIndex : integer ] : TSynPasSynCustomToken read GetCustomTokens

        property NestedComments : boolean read GetNestedComments write SetNestedComments stored False
        deprecated 'Use ModeSwitches / Will be removed in 5.99'
        property TypeHelpers : boolean read GetTypeHelpers write SetTypeHelpers stored False
        deprecated 'Use ModeSwitches / Will be removed in 5.99'
        published
        property AsmAttri : TLazEditHighlighterAttributes index attribAsm read GetAttribute write SetAttribute
        property CommentAttri : TLazEditHighlighterAttributes_Eol index attribComment read GetAttribute_Eol write SetAttribute
        property CommentAnsiAttri : TLazEditHighlighterAttributesModifier_Eol index attribCommentAnsi read GetAttribute_ModEol write SetAttribute
        property CommentCurlyAttri : TLazEditHighlighterAttributesModifier_Eol index attribCommentCurly read GetAttribute_ModEol write SetAttribute
        property CommentSlashAttri : TLazEditHighlighterAttributesModifier_Eol index attribCommentSlash read GetAttribute_ModEol write SetAttribute
        property IDEDirectiveAttri : TLazEditHighlighterAttributesModifier_Eol index attribIDEDirective read GetAttribute_ModEol write SetAttribute
        property IdentifierAttri : TLazEditHighlighterAttributes index attribIdentifier read GetAttribute write SetAttribute
        property KeyAttri : TLazEditHighlighterAttributes index attribKey read GetAttribute write SetAttribute
        property ModifierAttri : TLazEditHighlighterAttributes index attribModifier read GetAttribute write SetAttribute
        property NumberAttri : TLazEditHighlighterAttributes index attribNumber read GetAttribute write SetAttribute
        property SpaceAttri : TLazEditHighlighterAttributes index attribSpace read GetAttribute write SetAttribute
        property StringAttri : TLazEditHighlighterAttributes_Eol index attribString read GetAttribute_Eol write SetAttribute
        property StringSingleAttri : TLazEditHighlighterAttributesModifier_Eol index attribStringSingle read GetAttribute_ModEol write SetAttribute
        property StringHashAttri : TLazEditHighlighterAttributesModifier_Eol index attribStringHash read GetAttribute_ModEol write SetAttribute
        property StringCaretAttri : TLazEditHighlighterAttributesModifier_Eol index attribStringCaret read GetAttribute_ModEol write SetAttribute
        property StringBacktickAttri : TLazEditHighlighterAttributesModifier_Eol index attribStringBacktick read GetAttribute_ModEol write SetAttribute
        property SymbolAttri : TLazEditHighlighterAttributes index attribSymbol read GetAttribute write SetAttribute

        property PropertyNameAttr : TLazEditHighlighterAttributesModifier index attribPropertyName read GetAttribute_Mod write SetAttribute
        property ProcedureHeaderName : TLazEditHighlighterAttributesModifier index attribProcedureHeaderName read GetAttribute_Mod write SetAttribute
        property ProcedureHeaderParamAttr : TLazEditHighlighterAttributesModifier index attribProcedureHeaderParam read GetAttribute_Mod write SetAttribute
        property ProcedureHeaderTypeAttr : TLazEditHighlighterAttributesModifier index attribProcedureHeaderType read GetAttribute_Mod write SetAttribute
        property ProcedureHeaderValueAttr : TLazEditHighlighterAttributesModifier index attribProcedureHeaderValue read GetAttribute_Mod write SetAttribute
        property ProcedureHeaderResultAttr : TLazEditHighlighterAttributesModifier index attribProcedureHeaderResult read GetAttribute_Mod write SetAttribute

        property DeclarationVarConstNameAttr : TLazEditHighlighterAttributesModifier index attribDeclarationVarConstName read GetAttribute_Mod write SetAttribute
        property DeclarationTypeNameAttr : TLazEditHighlighterAttributesModifier index attribDeclarationTypeName read GetAttribute_Mod write SetAttribute
        property DeclarationTypeAttr : TLazEditHighlighterAttributesModifier index attribDeclarationType read GetAttribute_Mod write SetAttribute
        property DeclarationValueAttr : TLazEditHighlighterAttributesModifier index attribDeclarationValue read GetAttribute_Mod write SetAttribute
        property SpecializeParamAttr : TLazEditHighlighterAttributesModifier index attribSpecializeParam read GetAttribute_Mod write SetAttribute
        property GenericParamAttr : TLazEditHighlighterAttributesModifier index attribGenericParam read GetAttribute_Mod write SetAttribute
        property GenericConstraintAttr : TLazEditHighlighterAttributesModifier index attribGenericConstraint read GetAttribute_Mod write SetAttribute
        property GotoLabelAttr : TLazEditHighlighterAttributes index attribGotoLabel read GetAttribute write SetAttribute
        property StructMemberAttr : TLazEditHighlighterAttributesModifier index attribStructMember read GetAttribute_Mod write SetAttribute

        property CaseLabelAttri : TLazEditHighlighterAttributesModifier index attribCaseLabel read GetAttribute_Mod write SetAttribute
        property DirectiveAttri : TLazEditHighlighterAttributes_Eol index attribDirective read GetAttribute_Eol write SetAttribute

        property CompilerMode : TPascalCompilerMode read FCompilerMode write SetCompilerMode default pcmDelphi
        property ModeSwitches : TPascalCompilerModeSwitches read FModeSwitches write SetModeSwitches stored GetModeSwitchesStored
        property CompilerModeLocked : Boolean read FCompilerModeLocked write SetCompilerModeLocked default False
        property ModeSwitchesLocked : TPascalCompilerModeSwitches read FModeSwitchesLocked write SetModeSwitchesLocked default [ ]
        property StoreModesPerFile : boolean read FStoreModesPerFile write SetStoreModesPerFile default False

        property D4syntax : boolean read FD4syntax write SetD4syntax default true
        property ExtendedKeywordsMode : Boolean read FExtendedKeywordsMode write SetExtendedKeywordsMode default False
        property StringKeywordMode : TSynPasStringMode read FStringKeywordMode write SetStringKeywordMode default spsmDefault
        property StringMultilineMode : TSynPasMultilineStringModes read FStringMultilineMode write SetStringMultilineMode

        property CaseLabelAttriMatchesElseOtherwise : Boolean read FCaseLabelAttriMatchesElseOtherwise write SetCaseLabelAttriMatchesElseOtherwise default True
        property DeclaredTypeAttributeMode : TSynPasTypeAttributeMode read FDeclaredTypeAttributeMode write SetDeclaredTypeAttributeMode default tamIdentifierOnly
        property DeclaredValueAttributeMode : TSynPasTypeAttributeMode read FDeclaredValueAttributeMode write SetDeclaredValueAttributeMode default tamIdentifierOnly
        property DeclaredValueAttributeMachesStringNum : Boolean read FDeclaredValueAttributeMachesStringNum write SetDeclaredValueAttributeMachesStringNum default False
        property SpecializeParamAttributeMode : TSynPasTypeAttributeMode read FSpecializeParamAttributeMode write SetSpecializeParamAttributeMode default tamIdentifierOnly
        property GenericConstraintAttributeMode : TSynPasTypeAttributeMode read FGenericConstraintAttributeMode write SetGenericConstraintAttributeMode default tamIdentifierOnly
        property ProcNameImplAttributeMode : TProcNameAttrbuteModes read FProcNameImplAttributeMode write SetProcNameImplAttributeMode default [ pamDots , pamSupressGenParamAttr ]
        property ProcNameIntfAttributeMode : TProcNameAttrbuteModes read FProcNameIntfAttributeMode write SetProcNameIntfAttributeMode default [ pamDots ]

        property PasDocKeyWord : TLazEditHighlighterAttributesModifier index attribPasDocKeyWord read GetAttribute_Mod write SetAttribute
        property PasDocSymbol : TLazEditHighlighterAttributesModifier index attribPasDocSymbol read GetAttribute_Mod write SetAttribute
        property PasDocUnknown : TLazEditHighlighterAttributesModifier index attribPasDocUnknown read GetAttribute_Mod write SetAttribute
        property NestedBracketAttribs : TLazEditTextAttributeModifierCollection read FNestedBracketAttribs write SetNestedBracketAttribs

    { TSynFreePascalSyn }

    TSynFreePascalSyn = class ( TSynPasSyn ):
        public
        constructor Create ( AOwner : TComponent ); override;
        published
        property CompilerMode : TPascalCompilerMode read FCompilerMode write SetCompilerMode default pcmFPC

implementation

const
    RESERVED_WORDS_TP : array [ 1 .. 54 ] of String = ( 'absolute' , 'and' , 'array' , 'asm' , 'begin' , 'case' , 'const' , 'constructor' , 'destructor' , 'div' , 'do' , 'downto' , 'else' , 'end' , 'file' , 'for' , 'function' , 'goto' , 'if' , 'implementation' , 'in' , 'inherited' , 'inline' , 'interface' , 'label' , 'mod' , 'nil' , 'not' , 'object' , 'of' , 'on' , 'operator' , 'or' , 'packed' , 'procedure' , 'program' , 'record' , 'reintroduce' , 'repeat' , 'self' , 'set' , 'shl' , 'shr' , 'string' , 'then' , 'to' , 'type' , 'unit' , 'until' , 'uses' , 'var' , 'while' , 'with' , 'xor' )

    RESERVED_WORDS_DELPHI : array [ 1 .. 15 ] of String = ( 'as' , 'class' , 'except' , 'exports' , 'finalization' , 'finally' , 'initialization' , 'is' , 'library' , 'on' , 'out' , 'property' , 'raise' , 'threadvar' , 'try' )

    // all lowercase
    RESERVED_PASDOC : array [ 1 .. 51 ] of String = ( 'abstract' , 'anchor' , 'author' , 'bold' , 'br' , 'cell' , 'classname' , 'code' , 'created' , 'cvs' , 'definitionlist' , 'deprecated' , 'exclude' , 'false' , 'html' , 'image' , 'include' , 'includecode' , 'inherited' , 'inheritedclass' , 'italic' , 'item' , 'itemlabel' , 'itemsetnumber' , 'itemspacing' , 'lastmod' , 'latex' , 'link' , 'longcode' , 'member' , 'name' , 'nil' , 'noautolink' , 'noautolinkhere' , 'orderedlist' , 'param' , 'preformatted' , 'raises' , 'return' , 'returns' , 'row' , 'rowhead' , 'section' , 'seealso' , 'shorttitle' , 'table' , 'tableofcontents' , 'title' , 'true' , 'unorderedlist' , 'value' )

    RESERVED_WORDS_FPC : array [ 1 .. 5 ] of String = ( 'dispose' , 'exit' , 'false' , 'new' , 'true' )

var
    Identifiers : array [ #0 .. #255 ] of ByteBool
    mHashTable : array [ #0 .. #255 ] of Integer
    KeywordsList : TStringList
    IsIntegerChar : array [ char ] of Boolean
    IsNumberChar : array [ char ] of Boolean
    IsSpaceChar : array [ char ] of Boolean
    IsUnderScoreOrNumberChar : array [ char ] of Boolean
    IsLetterChar : array [ char ] of Boolean

function dbgs ( FoldType : TPascalCodeFoldBlockType ) : String; overload:
    WriteStr ( Result , FoldType )

function dbgs ( RsState : TRangeState ) : String; overload:
    WriteStr ( Result , RsState )
function dbgs ( Range : TRangeStates ) : String; overload:
    var
        i : TRangeState
    Result := '['
    for i := low ( TRangeState ) to high ( TRangeState ) do:
        if i in Range then:
            if Result <> '[' then:
                Result := Result + ', '
            Result := Result + dbgs ( i )
    Result := Result + ']'

function dbgs ( TkState : TTokenState ) : String; overload:
    WriteStr ( Result , TkState )

function dbgs ( TkKind : TtkTokenKind ) : String; overload:
    WriteStr ( Result , TkKind )

procedure MakeIdentTable:
    var
        I , J : Char
    for I := #0 to #255 do:
        case I of:
            '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' , #128 .. #255:
                Identifiers [ I ] := True
            else:
                Identifiers [ I ] := False
        J := UpCase ( I )
        case I of:
            'a' .. 'z' , 'A' .. 'Z':
                mHashTable [ I ] := Ord ( J ) - 64
            '_':
                mHashTable [ I ] := 27
            // after Z
            '0' .. '9':
                mHashTable [ I ] := Ord ( J ) - 48 + 28
            // after "_"
            else:
                mHashTable [ Char ( I ) ] := 0
        IsIntegerChar [ I ] := ( I in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ] )
        IsNumberChar [ I ] := ( I in [ '0' .. '9' ] )
        IsSpaceChar [ I ] := ( I in [ #1 .. #9 , #11 , #12 , #14 .. #32 ] )
        IsUnderScoreOrNumberChar [ I ] := ( I in [ '_' , '0' .. '9' ] )
        IsLetterChar [ I ] := ( I in [ 'a' .. 'z' , 'A' .. 'Z' ] )

procedure TSynPasSyn . InitIdent:
    var
        I : Integer
        pF : PIdentFuncTableFunc
    pF := PIdentFuncTableFunc ( @ fIdentFuncTable )
    for I := Low ( fIdentFuncTable ) to High ( fIdentFuncTable ) do:
        pF ^ := @ AltFunc
        Inc ( pF )
    fIdentFuncTable [ 15 ] := @ Func15
    fIdentFuncTable [ 19 ] := @ Func19
    fIdentFuncTable [ 20 ] := @ Func20
    fIdentFuncTable [ 21 ] := @ Func21
    fIdentFuncTable [ 23 ] := @ Func23
    fIdentFuncTable [ 25 ] := @ Func25
    fIdentFuncTable [ 27 ] := @ Func27
    fIdentFuncTable [ 28 ] := @ Func28
    fIdentFuncTable [ 29 ] := @ Func29
    // "on"
    fIdentFuncTable [ 32 ] := @ Func32
    fIdentFuncTable [ 33 ] := @ Func33
    fIdentFuncTable [ 35 ] := @ Func35
    fIdentFuncTable [ 37 ] := @ Func37
    fIdentFuncTable [ 38 ] := @ Func38
    fIdentFuncTable [ 39 ] := @ Func39
    fIdentFuncTable [ 40 ] := @ Func40
    fIdentFuncTable [ 41 ] := @ Func41
    fIdentFuncTable [ 42 ] := @ Func42
    fIdentFuncTable [ 44 ] := @ Func44
    fIdentFuncTable [ 45 ] := @ Func45
    fIdentFuncTable [ 46 ] := @ Func46
    fIdentFuncTable [ 47 ] := @ Func47
    fIdentFuncTable [ 49 ] := @ Func49
    fIdentFuncTable [ 52 ] := @ Func52
    fIdentFuncTable [ 54 ] := @ Func54
    fIdentFuncTable [ 55 ] := @ Func55
    fIdentFuncTable [ 56 ] := @ Func56
    fIdentFuncTable [ 57 ] := @ Func57
    fIdentFuncTable [ 58 ] := @ Func58
    fIdentFuncTable [ 59 ] := @ Func59
    fIdentFuncTable [ 60 ] := @ Func60
    fIdentFuncTable [ 61 ] := @ Func61
    fIdentFuncTable [ 63 ] := @ Func63
    fIdentFuncTable [ 64 ] := @ Func64
    fIdentFuncTable [ 65 ] := @ Func65
    fIdentFuncTable [ 66 ] := @ Func66
    fIdentFuncTable [ 67 ] := @ Func67
    fIdentFuncTable [ 69 ] := @ Func69
    fIdentFuncTable [ 71 ] := @ Func71
    fIdentFuncTable [ 72 ] := @ Func72
    fIdentFuncTable [ 73 ] := @ Func73
    fIdentFuncTable [ 75 ] := @ Func75
    fIdentFuncTable [ 76 ] := @ Func76
    fIdentFuncTable [ 79 ] := @ Func79
    fIdentFuncTable [ 81 ] := @ Func81
    fIdentFuncTable [ 84 ] := @ Func84
    fIdentFuncTable [ 85 ] := @ Func85
    fIdentFuncTable [ 86 ] := @ Func86
    fIdentFuncTable [ 87 ] := @ Func87
    fIdentFuncTable [ 88 ] := @ Func88
    fIdentFuncTable [ 89 ] := @ Func89
    fIdentFuncTable [ 91 ] := @ Func91
    fIdentFuncTable [ 92 ] := @ Func92
    fIdentFuncTable [ 94 ] := @ Func94
    fIdentFuncTable [ 95 ] := @ Func95
    fIdentFuncTable [ 96 ] := @ Func96
    fIdentFuncTable [ 97 ] := @ Func97
    fIdentFuncTable [ 98 ] := @ Func98
    fIdentFuncTable [ 99 ] := @ Func99
    fIdentFuncTable [ 100 ] := @ Func100
    fIdentFuncTable [ 101 ] := @ Func101
    fIdentFuncTable [ 102 ] := @ Func102
    fIdentFuncTable [ 103 ] := @ Func103
    fIdentFuncTable [ 105 ] := @ Func105
    fIdentFuncTable [ 106 ] := @ Func106
    fIdentFuncTable [ 108 ] := @ Func108
    // "operator"
    fIdentFuncTable [ 111 ] := @ Func111
    // "vectorcall"
    fIdentFuncTable [ 112 ] := @ Func112
    // "requires"
    fIdentFuncTable [ 117 ] := @ Func117
    fIdentFuncTable [ 122 ] := @ Func122
    fIdentFuncTable [ 124 ] := @ Func124
    fIdentFuncTable [ 125 ] := @ Func125
    fIdentFuncTable [ 126 ] := @ Func126
    fIdentFuncTable [ 128 ] := @ Func128
    fIdentFuncTable [ 129 ] := @ Func129
    fIdentFuncTable [ 130 ] := @ Func130
    fIdentFuncTable [ 132 ] := @ Func132
    fIdentFuncTable [ 133 ] := @ Func133
    fIdentFuncTable [ 136 ] := @ Func136
    fIdentFuncTable [ 139 ] := @ Func139
    fIdentFuncTable [ 141 ] := @ Func141
    fIdentFuncTable [ 142 ] := @ Func142
    fIdentFuncTable [ 143 ] := @ Func143
    fIdentFuncTable [ 144 ] := @ Func144
    fIdentFuncTable [ 151 ] := @ Func151
    fIdentFuncTable [ 158 ] := @ Func158
    fIdentFuncTable [ 166 ] := @ Func166
    fIdentFuncTable [ 167 ] := @ Func167
    fIdentFuncTable [ 168 ] := @ Func168
    fIdentFuncTable [ 170 ] := @ Func170
    fIdentFuncTable [ 178 ] := @ Func178
    fIdentFuncTable [ 181 ] := @ Func181
    fIdentFuncTable [ 191 ] := @ Func191
    fIdentFuncTable [ 220 ] := @ Func220

    FPasDocWordList . Clear
    for i := low ( RESERVED_PASDOC ) to high ( RESERVED_PASDOC ) do:
        FPasDocWordList . Add ( RESERVED_PASDOC [ i ] )
    FPasDocWordList . Sorted := True

function TSynPasSyn . KeyHash : Integer:
    if ( fToIdent < fLineLen ) then:
        Result := KeyHash ( LinePtr + fToIdent )
    else:
        Result := 0
        fStringLen := 0

function TSynPasSyn . KeyHash ( Start : PChar ) : Integer:
    var
        ToHash : PChar
    Result := 0
    ToHash := Start
    if IsLetterChar [ ToHash ^ ] then:
        inc ( Result , mHashTable [ ToHash ^ ] )
        inc ( ToHash )
        while ( IsLetterChar [ ToHash ^ ] or IsUnderScoreOrNumberChar [ ToHash ^ ] ) do:
            inc ( Result , mHashTable [ ToHash ^ ] )
            inc ( ToHash )
    if IsUnderScoreOrNumberChar [ ToHash ^ ] then:
        inc ( ToHash )
    fStringLen := PtrUInt ( ToHash ) - PtrUInt ( Start )
{ KeyHash }

function TSynPasSyn . KeyComp ( const aKey : string ) : Boolean:
    var
        I : Integer
        Temp : PChar
    if Length ( aKey ) = fStringLen then:
        Temp := LinePtr + fToIdent
        Result := True
        for i := 1 to fStringLen do:
            if mHashTable [ Temp ^ ] <> mHashTable [ aKey [ i ] ] then:
                Result := False
                break
            inc ( Temp )
    else:
        Result := False
{ KeyComp }

function TSynPasSyn . KeyCompU ( const AnUpperKey : string ) : Boolean:
    var
        Temp , Temp2 : PChar
        k : Byte
    Result := Length ( AnUpperKey ) = fStringLen
    if Result then:
        Temp := LinePtr + fToIdent
        Temp2 := PChar ( AnUpperKey )
        k := byte ( Temp2 ^ )
        while k <> 0 do:
            Result := ( byte ( Temp ^ ) and $DF ) = byte ( Temp2 ^ )
            if not Result then:
                break
            inc ( Temp )
            inc ( Temp2 )
            k := byte ( Temp2 ^ )

function TSynPasSyn . KeyCompEx ( AText1 , AText2 : pchar ; ALen : Integer ) : Boolean:
    Result := False
    while ALen > 0 do:
        if mHashTable [ AText1 ^ ] <> mHashTable [ AText2 ^ ] then:
            exit
        dec ( ALen )
        inc ( AText1 )
        inc ( AText2 )
    Result := True

function TSynPasSyn . TextComp ( aText : PChar ) : Boolean:
    var
        CurPos : PChar
    CurPos := @ LinePtr [ Run ]
    while ( aText ^ <> #0 ) do:
        if mHashTable [ aText ^ ] <> mHashTable [ CurPos ^ ] then:
            exit ( false )
        inc ( aText )
        inc ( CurPos )
    Result := true

function TSynPasSyn . SwitchesForMode ( const AValue : TPascalCompilerMode ) : TPascalCompilerModeSwitches:
    Result := [ ]
    case AValue of:
        pcmUnknown:
            Result := [ low ( TPascalCompilerModeSwitches ) .. high ( TPascalCompilerModeSwitches ) ]
        pcmFPC , pcmObjFPC:
            Result := [ pcsNestedComments ]
        pcmDelphi , pcmDelphiUnicode:
            Result := [ pcsTypeHelpers , pcsFunctionReferences , pcsAnonymousFunctions ]
        pcmTP:
            Result := [ ]
        pcmGPC:
            Result := [ pcsNestedComments ]
        pcmMacPas:
            Result := [ pcsObjectiveC1 , pcsObjectiveC2 ]
        pcmIso:
            Result := [ ]
        pcmExtPas:
            Result := [ ]

procedure TSynPasSyn . SetCompilerModeLocked ( AValue : Boolean ):
    if FCompilerModeLocked = AValue then:
        Exit
    FCompilerModeLocked := AValue

    if ( CurrentRanges <> nil ) then:
        TSynHighlighterPasRangeList ( CurrentRanges ) . CompilerModeLocked := FCompilerModeLocked
        CurrentRanges . InvalidateAll
        CurrentLines . SendHighlightRescanNeeded
    if not StoreModesPerFile then:
        RequestFullRescan

procedure TSynPasSyn . SetModeSwitchesLocked ( AValue : TPascalCompilerModeSwitches ):
    if FModeSwitchesLocked = AValue then:
        Exit
    FModeSwitchesLocked := AValue

    if ( CurrentRanges <> nil ) then:
        TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitchesLocked := FModeSwitchesLocked
        CurrentRanges . InvalidateAll
        CurrentLines . SendHighlightRescanNeeded
    if not StoreModesPerFile then:
        RequestFullRescan

procedure TSynPasSyn . SetCompilerMode ( const AValue : TPascalCompilerMode ):
    var
        rescan : Boolean
        ms : TPascalCompilerModeSwitches
    if ( not FModeSwitchesLoaded ) or not ( csLoading in ComponentState ) then:
        ms := SwitchesForMode ( AValue )
        rescan := FModeSwitches <> ms
        FModeSwitches := ms
    //if FCompilerMode=AValue then exit;
    rescan := rescan or ( FCompilerMode <> AValue )
    FCompilerMode := AValue
    if ( CurrentRanges <> nil ) then:
        TSynHighlighterPasRangeList ( CurrentRanges ) . CompilerMode := FCompilerMode
        TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitches := FModeSwitches
        if rescan then:
            CurrentRanges . InvalidateAll
            CurrentLines . SendHighlightRescanNeeded
    if rescan and not StoreModesPerFile then:
        RequestFullRescan

procedure TSynPasSyn . SetGenericConstraintAttributeMode ( AValue : TSynPasTypeAttributeMode ):
    if FGenericConstraintAttributeMode = AValue then:
        Exit
    FGenericConstraintAttributeMode := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetProcNameImplAttributeMode ( AValue : TProcNameAttrbuteModes ):
    if FProcNameImplAttributeMode = AValue then:
        Exit
    FProcNameImplAttributeMode := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetProcNameIntfAttributeMode ( AValue : TProcNameAttrbuteModes ):
    if FProcNameIntfAttributeMode = AValue then:
        Exit
    FProcNameIntfAttributeMode := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetModeSwitches ( AValue : TPascalCompilerModeSwitches ):
    var
        rescan : Boolean
    if ( csLoading in ComponentState ) then:
        FModeSwitchesLoaded := True

    rescan := FModeSwitches <> AValue
    FModeSwitches := AValue
    if ( CurrentRanges <> nil ) then:
        TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitches := FModeSwitches
        if rescan then:
            CurrentRanges . InvalidateAll
            CurrentLines . SendHighlightRescanNeeded
    if rescan and not StoreModesPerFile then:
        RequestFullRescan

procedure TSynPasSyn . SetDeclaredTypeAttributeMode ( AValue : TSynPasTypeAttributeMode ):
    if FDeclaredTypeAttributeMode = AValue then:
        Exit
    FDeclaredTypeAttributeMode := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetDeclaredValueAttributeMachesStringNum ( AValue : Boolean ):
    if FDeclaredValueAttributeMachesStringNum = AValue then:
        Exit
    FDeclaredValueAttributeMachesStringNum := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetDeclaredValueAttributeMode ( AValue : TSynPasTypeAttributeMode ):
    if FDeclaredValueAttributeMode = AValue then:
        Exit
    FDeclaredValueAttributeMode := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetExtendedKeywordsMode ( const AValue : Boolean ):
    if FExtendedKeywordsMode = AValue then:
        exit
    FExtendedKeywordsMode := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetNestedBracketAttribs ( AValue : TLazEditTextAttributeModifierCollection ):
    if FNestedBracketAttribs = AValue then:
        Exit
    FNestedBracketAttribs . Assign ( AValue )

procedure TSynPasSyn . SetSpecializeParamAttributeMode ( AValue : TSynPasTypeAttributeMode ):
    if FSpecializeParamAttributeMode = AValue then:
        Exit
    FSpecializeParamAttributeMode := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetStringKeywordMode ( const AValue : TSynPasStringMode ):
    if FStringKeywordMode = AValue then:
        exit
    FStringKeywordMode := AValue
    SendAttributeChangeNotification

procedure TSynPasSyn . SetStringMultilineMode ( const AValue : TSynPasMultilineStringModes ):
    if FStringMultilineMode = AValue then:
        Exit
    FStringMultilineMode := AValue

    if spmsmDoubleQuote in FStringMultilineMode then:
        FPasAttributes [ attribString ] . UpdateSupportedFeatures ( [ lafPastEOL ] , [ ] )
    else:
        FPasAttributes [ attribString ] . UpdateSupportedFeatures ( [ ] , [ lafPastEOL ] )

    SendAttributeChangeNotification

procedure TSynPasSyn . SetNestedComments ( AValue : boolean ):
    if AValue then:
        ModeSwitches := ModeSwitches + [ pcsNestedComments ]
    else:
        ModeSwitches := ModeSwitches - [ pcsNestedComments ]

procedure TSynPasSyn . SetTypeHelpers ( AValue : boolean ):
    if AValue then:
        ModeSwitches := ModeSwitches + [ pcsTypeHelpers ]
    else:
        ModeSwitches := ModeSwitches - [ pcsTypeHelpers ]

function TSynPasSyn . GetPasCodeFoldRange : TSynPasSynRange:
    Result := TSynPasSynRange ( CodeFoldRange )

function TSynPasSyn . GetCustomTokenCount : integer:
    Result := Length ( FSynCustomTokens )

procedure TSynPasSyn . CreateAttribute ( AnIndex : TSynPasAttribute ; AClass : TLazEditHighlighterAttributesClass ; ACaption : PString ; AStoredName : String ):
    FPasAttributes [ AnIndex ] := AClass . Create ( ACaption , AStoredName )
    AddAttribute ( FPasAttributes [ AnIndex ] )

procedure TSynPasSyn . CreateAttribute ( AnIndex : TSynPasAttribute ; AClass : TLazEditHighlighterAttributesClass ; ACaption : PString ; AStoredName : String ; ASupportedFeatures : TLazTextAttributeFeatures ):
    FPasAttributes [ AnIndex ] := AClass . Create ( ACaption , AStoredName , ASupportedFeatures )
    AddAttribute ( FPasAttributes [ AnIndex ] )

procedure TSynPasSyn . CreateAttribute ( AnIndex : TSynPasAttributeMod ; AClass : TLazEditHighlighterAttributesModifierClass ; ACaption : PString ; AStoredName : String ):
    FPasAttributesMod [ AnIndex ] := AClass . Create ( ACaption , AStoredName )
    AddAttribute ( FPasAttributesMod [ AnIndex ] )

procedure TSynPasSyn . CreateAttribute ( AnIndex : TSynPasAttributeMod ; AClass : TLazEditHighlighterAttributesModifierClass ; ACaption : PString ; AStoredName : String ; ASupportedFeatures : TLazTextAttributeFeatures ):
    FPasAttributesMod [ AnIndex ] := AClass . Create ( ACaption , AStoredName , ASupportedFeatures )
    AddAttribute ( FPasAttributesMod [ AnIndex ] )

procedure TSynPasSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes ):
    FPasAttributes [ AnIndex ] . Assign ( AValue )

procedure TSynPasSyn . SetAttribute ( AnIndex : TSynPasAttribute ; AValue : TLazEditHighlighterAttributes_Eol ):
    FPasAttributes [ AnIndex ] . Assign ( AValue )

procedure TSynPasSyn . SetAttribute ( AnIndex : TSynPasAttributeMod ; AValue : TLazEditHighlighterAttributesModifier_Eol ):
    FPasAttributesMod [ AnIndex ] . Assign ( AValue )

procedure TSynPasSyn . SetAttribute ( AnIndex : TSynPasAttributeMod ; AValue : TLazEditHighlighterAttributesModifier ):
    FPasAttributesMod [ AnIndex ] . Assign ( AValue )

function TSynPasSyn . GetAttribute ( AnIndex : TSynPasAttribute ) : TLazEditHighlighterAttributes:
    Result := FPasAttributes [ AnIndex ] as TLazEditHighlighterAttributes

function TSynPasSyn . GetAttribute_Eol ( AnIndex : TSynPasAttribute ) : TLazEditHighlighterAttributes_Eol:
    Result := FPasAttributes [ AnIndex ] as TLazEditHighlighterAttributes_Eol

function TSynPasSyn . GetAttribute_ModEol ( AnIndex : TSynPasAttributeMod ) : TLazEditHighlighterAttributesModifier_Eol:
    Result := FPasAttributesMod [ AnIndex ] as TLazEditHighlighterAttributesModifier_Eol

function TSynPasSyn . GetAttribute_Mod ( AnIndex : TSynPasAttributeMod ) : TLazEditHighlighterAttributesModifier:
    Result := FPasAttributesMod [ AnIndex ] as TLazEditHighlighterAttributesModifier

procedure TSynPasSyn . SetCaseLabelAttriMatchesElseOtherwise ( AValue : Boolean ):
    if FCaseLabelAttriMatchesElseOtherwise = AValue then:
        Exit
    FCaseLabelAttriMatchesElseOtherwise := AValue
    RequestFullRescan
    DefHighlightChange ( self )

procedure TSynPasSyn . DoCustomTokenChanged ( Sender : TObject ):
    FNeedCustomTokenBuild := True
    FCustomTokenMarkup := nil

procedure TSynPasSyn . DoReadLfmNestedComments ( Reader : TReader ):
    if Reader . ReadBoolean then:
        FModeSwitches := FModeSwitches + [ pcsNestedComments ]
    else:
        FModeSwitches := FModeSwitches - [ pcsNestedComments ]
    FModeSwitchesLoaded := True

procedure TSynPasSyn . DoReadLfmTypeHelpers ( Reader : TReader ):
    if Reader . ReadBoolean then:
        FModeSwitches := FModeSwitches + [ pcsTypeHelpers ]
    else:
        FModeSwitches := FModeSwitches - [ pcsTypeHelpers ]
    FModeSwitchesLoaded := True

function TSynPasSyn . GetModeSwitchesStored : Boolean:
    Result := FModeSwitches <> SwitchesForMode ( CompilerMode )

function TSynPasSyn . GetNestedComments : boolean:
    Result := pcsNestedComments in FModeSwitches

function TSynPasSyn . GetTypeHelpers : boolean:
    Result := pcsTypeHelpers in FModeSwitches

procedure TSynPasSyn . RebuildCustomTokenInfo:
    function FindList ( AnHash : Byte ; ATokenKind : TtkTokenKindEx ) : PSynPasSynCustomTokenInfoListEx:
        var
            x : Integer
        for x := 0 to length ( FCustomTokenInfo [ AnHash ] . Lists ) - 1 do:
            Result := @ FCustomTokenInfo [ AnHash ] . Lists [ x ]
            if Result ^ . TokenKind = ATokenKind then:
                exit
        x := length ( FCustomTokenInfo [ AnHash ] . Lists )
        SetLength ( FCustomTokenInfo [ AnHash ] . Lists , x + 1 )
        Result := @ FCustomTokenInfo [ AnHash ] . Lists [ x ]
        Result ^ . TokenKind := ATokenKind
        Result ^ . List := TStringList . Create
        Result ^ . List . Sorted := True
        Result ^ . List . CaseSensitive := True
        Result ^ . List . Duplicates := dupIgnore

    var
        i , j , h : Integer
        t : String
        mtk : TtkTokenKindExs
        tk : TtkTokenKindEx
        Lst : PSynPasSynCustomTokenInfoListEx
    FNeedCustomTokenBuild := False
    FCustomTokenMarkup := nil
    FCustomCommentTokenMarkup := nil
    for i := 0 to 255 do:
        for j := 0 to length ( FCustomTokenInfo [ i ] . Lists ) - 1 do:
            FreeAndNil ( FCustomTokenInfo [ i ] . Lists [ j ] . List )
        FCustomTokenInfo [ i ] . Lists := nil
        FCustomTokenInfo [ i ] . MatchTokenKinds := [ ]

    for i := 0 to Length ( FSynCustomTokens ) - 1 do:
        mtk := FSynCustomTokens [ i ] . MatchTokenKinds
        if mtk = [ ] then:
            continue
        if tkComment in mtk then:
            mtk := mtk - [ tkComment ] + [ tkSlashComment , tkAnsiComment , tkBorComment ]

        for j := 0 to FSynCustomTokens [ i ] . FTokens . Count - 1 do:
            t := FSynCustomTokens [ i ] . FTokens [ j ]
            if t = '' then:
                continue

            h := KeyHash ( PChar ( t ) ) and 255
            FCustomTokenInfo [ h ] . MatchTokenKinds := FCustomTokenInfo [ h ] . MatchTokenKinds + mtk
            for tk in mtk do:
                Lst := FindList ( h , tk )
                Lst ^ . List . AddObject ( UpperCase ( t ) , FSynCustomTokens [ i ] )

procedure TSynPasSyn . SetCustomTokenCount ( AValue : integer ):
    var
        l : SizeInt
        i : Integer
    l := Length ( FSynCustomTokens )
    if AValue = l then:
        exit

    for i := AValue to l - 1 do:
        FSynCustomTokens [ i ] . Free
    SetLength ( FSynCustomTokens , AValue )
    for i := l to AValue - 1 do:
        FSynCustomTokens [ i ] := TSynPasSynCustomToken . Create
        FSynCustomTokens [ i ] . OnMarkupChange := @ DefHighlightChange
        FSynCustomTokens [ i ] . OnChange := @ DoCustomTokenChanged
    FNeedCustomTokenBuild := True
    FCustomTokenMarkup := nil

function TSynPasSyn . GetCustomTokens ( AnIndex : integer ) : TSynPasSynCustomToken:
    Result := FSynCustomTokens [ AnIndex ]

procedure TSynPasSyn . PasDocAttrChanged ( Sender : TObject ):
    FUsePasDoc := FPasAttributesMod [ attribPasDocKeyWord ] . IsEnabled or FPasAttributesMod [ attribPasDocSymbol ] . IsEnabled or FPasAttributesMod [ attribPasDocUnknown ] . IsEnabled
    DefHighlightChange ( Sender )

procedure TSynPasSyn . SetStoreModesPerFile ( AValue : boolean ):
    if FStoreModesPerFile = AValue then:
        Exit
    FStoreModesPerFile := AValue

function TSynPasSyn . Func15 : TtkTokenKind:
    if KeyCompU ( 'IF' ) then:
        if not ( FAtExpressionStart and StartPascalExprFoldBlock ( cfbtIfThen ) ) then:
            // Anything that may be nested in a "case", and does not have an end (like "end", "until",...)
            DoCodeBlockStatement
            StartPascalCodeFoldBlock ( cfbtIfThen , TopPascalCodeFoldBlockType in [ cfbtCase , cfbtIfThen , cfbtIfElse , cfbtForDo , cfbtWhileDo , cfbtWithDo ] )
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func19 : TtkTokenKind:
    var
        pas : TPascalCodeFoldBlockType
    if KeyCompU ( 'DO' ) then:
        Result := tkKey
        FNextTokenState := tsAtBeginOfStatement
        CloseExprIfElseFolds
        pas := TopPascalCodeFoldBlockType
        if pas in [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] then:
            EndPascalCodeFoldBlock ( )
            StartPascalCodeFoldBlock ( pas )
        else if ( pas = cfbtExcept ) and TopFoldIsExpression then:
            // "on E: Exception do" in a try-expression
            FNextTokenState := tsNone
            FNextAtExprStart := True
    else if KeyCompU ( 'AND' ) then:
        Result := tkKey
        DoAfterOperator
    else:
        Result := tkIdentifier

function TSynPasSyn . Func20 : TtkTokenKind:
    if KeyCompU ( 'AS' ) then:
        Result := tkKey
        DoAfterOperator
    else:
        Result := tkIdentifier

function TSynPasSyn . Func21 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
        IsExpr : Boolean
    tfb := TopPascalCodeFoldBlockType
    if KeyCompU ( 'OF' ) then:
        Result := tkKey
        CloseExprIfElseFolds
        tfb := TopPascalCodeFoldBlockType
        if ( not ( rsInProcHeader in fRange ) ) and ( not ( tfb in PascalStatementBlocks ) ) then:
            fRange := fRange + [ rsAfterEqualOrColon ]
        // Identifier for type expected
        if ( tfb = cfbtClass ) and ( fRange * [ rsInClassHeader , rsAfterIdentifierOrValue ] = [ rsInClassHeader ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            // Accidental start of block // End at next semicolon (usually same line)
            fRange := fRange + [ rsSkipAllPasBlocks , rsInTypeSpecification ]
            //CodeFoldRange.Pop(false); // avoid minlevel // does not work, still minlevel for disabled
            //CodeFoldRange.Add(Pointer(PtrInt(cfbtUses)), false);
        else if ( tfb in [ cfbtCase , cfbtRecordCase ] ) then:
            IsExpr := ( tfb = cfbtCase ) and TopFoldIsExpression
            EndPascalCodeFoldBlock ( )
            if not ( IsExpr and StartPascalExprFoldBlock ( tfb ) ) then:
                StartPascalCodeFoldBlock ( tfb , True )
            fRange := fRange + [ rsAtCaseLabel ]
    else if ( not ( FTokenState in [ tsAfterRaise , tsAtSpecializeName ] ) ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( rsInRaise in fRange ) and KeyCompU ( 'AT' ) then:
        Exclude ( fRange , rsInRaise )
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func23 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
        sl : integer
    if KeyCompU ( 'END' ) then:
        if ( ( fToIdent < 2 ) or ( LinePtr [ fToIdent - 1 ] <> '@' ) ) then:
            Result := tkKey
            if DoEndOfExprFold then:
                exit
            fRange := fRange - [ rsAsm , rsInClassHeader , rsInTypeHelper , rsInObjcProtocol , rsAfterClassMembers , rsProperty , rsInPropertyNameOrIndex , rsInProcHeader , rsInProcName , rsInParamDeclaration , rsInGenericParams , rsInGenericConstraint , rsSkipAllPasBlocks ]
            PasCodeFoldRange . ResetSpecializeBracketNestLevel
            if FTokenState in [ tsAfterExternal , tsAfterExternalName ] then:
                FTokenState := tsNone
            tfb := TopPascalCodeFoldBlockType
            if tfb in PascalStatementBlocks then:
                DoCodeBlockStatement
            else:
                PasCodeFoldRange . BracketNestLevel := 0
            // Reset in case of partial code
            sl := fStringLen
            // there may be more than on block ending here
            fStringLen := 0
            EndStatement ( tfb , [ cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfThen , cfbtIfElse ] )

            { missing ")"? }
            tfb := CloseFolds ( TopPascalCodeFoldBlockType , [ cfbtRecordCaseSection , cfbtClassConstBlock , cfbtClassTypeBlock ] )
            fStringLen := sl
            if tfb = cfbtRecordCase then:
                tfb := CloseFolds ( TopPascalCodeFoldBlockType , [ cfbtRecordCase , cfbtRecordCaseSection , cfbtClassConstBlock , cfbtClassTypeBlock ] )
                fRange := fRange - [ rsAtCaseLabel ]
                if TopPascalCodeFoldBlockType = cfbtRecord then:
                    EndPascalCodeFoldBlock
                // After type declaration, allow "deprecated"?
                if TopPascalCodeFoldBlockType in cfbtVarConstTypeExtOrClass then:
                    fRange := fRange + [ rsInTypeSpecification ]
                if TopPascalCodeFoldBlockType in [ cfbtVarBlock , cfbtConstBlock , cfbtTypeBlock , cfbtClass ] then:
                    PasCodeFoldRange . ResetBracketNestLevel
            else if tfb = cfbtRecord then:
                EndPascalCodeFoldBlock
                // After type declaration, allow "deprecated"?
                if TopPascalCodeFoldBlockType in cfbtVarConstTypeExtOrClass then:
                    fRange := fRange + [ rsInTypeSpecification ]
                if TopPascalCodeFoldBlockType in [ cfbtVarBlock , cfbtConstBlock , cfbtTypeBlock , cfbtClass ] then:
                    PasCodeFoldRange . ResetBracketNestLevel
            else if tfb = cfbtUnit then:
                EndPascalCodeFoldBlock
                PasCodeFoldRange . ResetBracketNestLevel
            else if tfb = cfbtPackage then:
                EndPascalCodeFoldBlock
                PasCodeFoldRange . ResetBracketNestLevel
            else if tfb = cfbtExcept then:
                EndPascalCodeFoldBlock
                if TopPascalCodeFoldBlockType = cfbtTry then:
                    EndPascalCodeFoldBlock
            else if tfb = cfbtTry then:
                EndPascalCodeFoldBlock
            else if tfb in [ cfbtTopBeginEnd , cfbtAsm ] then:
                EndPascalCodeFoldBlock
                tfb := TopPascalCodeFoldBlockType
                if tfb = cfbtProcedure then:
                    EndPascalCodeFoldBlock
                    PasCodeFoldRange . ResetBracketNestLevel
                else if tfb = cfbtAnonymousProcedure then:
                    EndPascalCodeFoldBlock
            else if tfb in [ cfbtCaseElse ] then:
                EndPascalCodeFoldBlock
                EndPascalCodeFoldBlock
                // must be cfbtCase
                fRange := fRange - [ rsAtCaseLabel ]
            else if tfb in [ cfbtCase ] then:
                EndPascalCodeFoldBlock
                fRange := fRange - [ rsAtCaseLabel ]
            else if tfb in [ cfbtBeginEnd ] then:
                EndPascalCodeFoldBlock
                if TopPascalCodeFoldBlockType = cfbtProgram then:
                    EndPascalCodeFoldBlock
                fStringLen := 0
                {cfbtIfThen,}
                EndStatement ( TopPascalCodeFoldBlockType , [ cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse ] )
                //while (TopPascalCodeFoldBlockType in [cfbtForDo,cfbtWhileDo,cfbtWithDo,{cfbtIfThen,}cfbtIfElse]) do begin // no semicolon after end
                //  EndPascalCodeFoldBlock(True);
                //end;
                fStringLen := sl
            else if tfb = cfbtProcedure then:
                //cfbtAnonymousProcedure ?
                PasCodeFoldRange . ResetBracketNestLevel
                //        EndPascalCodeFoldBlock; // wrong source: procedure end, without begin
            else if tfb = cfbtUnitSection then:
                EndPascalCodeFoldBlockLastLine
                if TopPascalCodeFoldBlockType = cfbtUnit then:
                    // "Unit".."end."
                    EndPascalCodeFoldBlock
                PasCodeFoldRange . ResetBracketNestLevel
            else:
                if tfb = cfbtClassSection then:
                    EndPascalCodeFoldBlockLastLine
                    tfb := TopPascalCodeFoldBlockType
                // after class-section either a class OR a record can close with the same "end"
                if tfb = cfbtClass then:
                    EndPascalCodeFoldBlock
                else:
                    if tfb = cfbtRecordCase then:
                        tfb := CloseFolds ( TopPascalCodeFoldBlockType , [ cfbtRecordCase , cfbtRecordCaseSection , cfbtClassConstBlock , cfbtClassTypeBlock ] )
                    if tfb = cfbtRecord then:
                        EndPascalCodeFoldBlock
                        if TopPascalCodeFoldBlockType in [ cfbtVarBlock , cfbtConstBlock , cfbtTypeBlock , cfbtClass ] then:
                            PasCodeFoldRange . ResetBracketNestLevel
                // After type declaration, allow "deprecated"?
                if TopPascalCodeFoldBlockType in cfbtVarConstTypeExtOrClass then:
                    fRange := fRange + [ rsInTypeSpecification ]
        else:
            Result := tkKey
            // @@end or @end label
    else if KeyCompU ( 'IN' ) then:
        Result := tkKey
        DoAfterOperator
    else:
        Result := tkIdentifier

function TSynPasSyn . Func25 : TtkTokenKind:
    if IsCallingConventionModifier ( 'FAR' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func27 : TtkTokenKind:
    if IsCallingConventionModifier ( 'CDECL' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func28 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    if KeyCompU ( 'IS' ) then:
        if ( fRange * [ rsInProcHeader , rsInTypeSpecification ] = [ rsInProcHeader , rsInTypeSpecification ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in cfbtVarConstTypeExt ) then:
            FNextTokenState := tsAfterIs
        Result := tkKey
        DoAfterOperator
    else if IsPropertyDefinitionKey ( 'READ' ) then:
        Result := DoPropertyDefinitionKey
    else if KeyCompU ( 'CASE' ) then:
        if FAtExpressionStart and not ( TopPascalCodeFoldBlockType in [ cfbtRecord , cfbtRecordCase , cfbtRecordCaseSection ] ) and StartPascalExprFoldBlock ( cfbtCase ) then:
            // case-expression
        else if TopPascalCodeFoldBlockType in PascalStatementBlocks + [ cfbtUnitSection ] then:
            DoCodeBlockStatement
            StartPascalCodeFoldBlock ( cfbtCase , True )
        else:
            tfb := CloseFolds ( TopPascalCodeFoldBlockType ( ) , [ cfbtClassConstBlock , cfbtClassTypeBlock ] )
            if tfb in [ cfbtRecord , cfbtRecordCaseSection ] then:
                StartPascalCodeFoldBlock ( cfbtRecordCase , True )
            // TODO: only force, if there is case-label highlight // also word-triplet?
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func29 : TtkTokenKind:
    if KeyCompU ( 'ON' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func32 : TtkTokenKind:
    if KeyCompU ( 'LABEL' ) then:
        if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabelExt then:
            EndPascalCodeFoldBlockLastLine
        if ( TopPascalCodeFoldBlockType in [ cfbtNone , cfbtProcedure , cfbtAnonymousProcedure , cfbtProgram , cfbtUnit , cfbtUnitSection ] ) then:
            if TopPascalCodeFoldBlockType in [ cfbtProcedure , cfbtAnonymousProcedure ] then:
                StartPascalCodeFoldBlock ( cfbtLocalLabelBlock )
            else:
                StartPascalCodeFoldBlock ( cfbtLabelBlock )
            fRange := fRange - [ rsProperty , rsInPropertyNameOrIndex , rsInProcHeader , rsInProcName , rsInParamDeclaration , rsInGenericParams , rsInGenericConstraint ]
            PasCodeFoldRange . ResetSpecializeBracketNestLevel
        Result := tkKey
    else if KeyCompU ( 'MOD' ) then:
        Result := tkKey
        DoAfterOperator
    else if KeyCompU ( 'FILE' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func33 : TtkTokenKind:
    if KeyCompU ( 'OR' ) then:
        Result := tkKey
        DoAfterOperator
    else if KeyCompU ( 'ASM' ) then:
        Result := tkKey
        fRange := fRange + [ rsAsm ]
        fAsmStart := True
        if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabelExt then:
            EndPascalCodeFoldBlockLastLine
        StartPascalCodeFoldBlock ( cfbtAsm )
    else if ( fRange * [ rsInObjcProtocol , rsInProcHeader ] = [ rsInObjcProtocol ] ) and ( FTokenState = tsAfterExternal ) and KeyCompU ( 'NAME' ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in [ cfbtClass ] ) then:
        Result := tkModifier
        FNextTokenState := tsAfterExternalName
        fRange := fRange + [ rsInObjcProtocol ]
        FOldRange := FOldRange - [ rsInObjcProtocol ]
    // procedure foo; public name 'abc';
    else if ( FTokenState = tsAfterExternal ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( fRange * [ rsAfterEqual ] = [ ] ) and KeyCompU ( 'NAME' ) then:
        Result := tkModifier
        FNextTokenState := tsAfterExternalName
    else:
        Result := tkIdentifier

function TSynPasSyn . Func35 : TtkTokenKind:
    if KeyCompU ( 'NIL' ) then:
        Result := tkKey
        FTokenIsValueOrTypeName := True
        fRange := fRange + [ rsAfterIdentifierOrValue ]
        FOldRange := FOldRange - [ rsAfterIdentifierOrValue ]
    else if KeyCompU ( 'TO' ) then:
        Result := tkKey
        if FTokenState = tsAfterReferenceTo then:
            FNextTokenState := tsAfterReferenceTo
    else if KeyCompU ( 'DIV' ) then:
        Result := tkKey
        DoAfterOperator
    else:
        Result := tkIdentifier

function TSynPasSyn . Func37 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    if KeyCompU ( 'BEGIN' ) then:
        // if we are in an include file, we may not know the state
        if ( fRange * [ rsImplementation , rsInterface ] = [ ] ) then:
            Include ( fRange , rsImplementation )
        FNextTokenState := tsAtBeginOfStatement
        if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabelExt then:
            EndPascalCodeFoldBlockLastLine
        DoCodeBlockStatement
        Result := tkKey
        tfb := TopPascalCodeFoldBlockType
        if tfb in [ cfbtProcedure , cfbtAnonymousProcedure ] then:
            StartPascalCodeFoldBlock ( cfbtTopBeginEnd , True )
        else:
            // TODO: cfbtIfThen..cfbtWithDo => only if they are nested in one of the above
            StartPascalCodeFoldBlock ( cfbtBeginEnd , tfb in [ cfbtProgram , cfbtUnit , cfbtUnitSection , cfbtPackage , cfbtTopBeginEnd , cfbtBeginEnd , cfbtTry , cfbtExcept , cfbtAsm , cfbtCase , cfbtCaseElse , cfbtIfThen , cfbtIfElse , cfbtForDo , cfbtWhileDo , cfbtWithDo ] )
        fRange := fRange - [ rsProperty , rsInPropertyNameOrIndex , rsInProcHeader , rsInProcName , rsInParamDeclaration , rsInGenericParams , rsInGenericConstraint ]
        PasCodeFoldRange . ResetSpecializeBracketNestLevel
        //debugln('TSynPasSyn.Func37 BEGIN ',dbgs(ord(TopPascalCodeFoldBlockType)),' LineNumber=',dbgs(LineIndex),' ',dbgs(MinimumNestFoldBlockLevel),' ',dbgs(CurrentCodeFoldBlockLevel));
    else if FExtendedKeywordsMode and KeyCompU ( 'BREAK' ) and ( TopPascalCodeFoldBlockType ( ) in PascalStatementBlocks ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( LinePtr [ Run + fStringLen ] <> ':' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func38 : TtkTokenKind:
    if IsCallingConventionModifier ( 'NEAR' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func39 : TtkTokenKind:
    if KeyCompU ( 'FOR' ) then:
        Result := tkKey
        if TopPascalCodeFoldBlockType in PascalStatementBlocks then:
            DoCodeBlockStatement
            StartPascalCodeFoldBlock ( cfbtForDo )
        else if rsInTypeHelper in FOldRange then:
            fRange := fRange + [ rsInTypeHelper ]
            FOldRange := FOldRange - [ rsInTypeHelper ]
    else if KeyCompU ( 'SHL' ) then:
        Result := tkKey
        DoAfterOperator
    else:
        Result := tkIdentifier

function TSynPasSyn . Func40 : TtkTokenKind:
    if KeyCompU ( 'PACKED' ) then:
        Result := tkKey
        if ( fRange * [ rsProperty , rsAfterEqualOrColon ] = [ rsAfterEqualOrColon ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            FOldRange := FOldRange - [ rsAfterEqualOrColon ]
        // Keep flag in FRange
    else:
        Result := tkIdentifier

function TSynPasSyn . Func41 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
        IsExpr : Boolean
    if KeyCompU ( 'ELSE' ) then:
        Result := tkKey
        FNextTokenState := tsAtBeginOfStatement
        // close all parent "else" and "do" // there can only be one else
        EndStatementLastLine ( TopPascalCodeFoldBlockType , [ cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse ] )
        tfb := TopPascalCodeFoldBlockType
        IsExpr := TopFoldIsExpression
        if ( tfb in [ cfbtIfThen ] ) then:
            EndPascalCodeFoldBlock
            if not ( IsExpr and StartPascalExprFoldBlock ( cfbtIfElse ) ) then:
                StartPascalCodeFoldBlock ( cfbtIfElse )
        else if tfb = cfbtCase then:
            FTokenIsCaseLabel := True
            if not ( IsExpr and StartPascalExprFoldBlock ( cfbtCaseElse ) ) then:
                StartPascalCodeFoldBlock ( cfbtCaseElse , True )
        if IsExpr then:
            FNextTokenState := tsNone
            FNextAtExprStart := True
    else if KeyCompU ( 'VAR' ) then:
        if ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            tfb := TopPascalCodeFoldBlockType
            if tfb in cfbtVarConstTypeLabelExt then:
                EndPascalCodeFoldBlockLastLine
                tfb := TopPascalCodeFoldBlockType
            if tfb in [ cfbtProcedure , cfbtAnonymousProcedure ] then:
                StartPascalCodeFoldBlock ( cfbtLocalVarBlock )
            else if ( tfb in [ cfbtNone , cfbtProgram , cfbtUnit , cfbtUnitSection ] ) then:
                StartPascalCodeFoldBlock ( cfbtVarBlock )
            FNextTokenState := tsAfterVarConstType
            fRange := fRange - [ rsProperty , rsInPropertyNameOrIndex , rsInProcHeader , rsInProcName , rsInParamDeclaration , rsInGenericParams , rsInGenericConstraint ]
            PasCodeFoldRange . ResetSpecializeBracketNestLevel
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func42 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    tfb := TopPascalCodeFoldBlockType
    if ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) and ( tfb in ProcModifierAllowedNoVar ) and ( ( rsAfterClassMembers in fRange ) or not ( tfb in [ cfbtClass , cfbtClassSection , cfbtClassConstBlock , cfbtClassTypeBlock ] ) ) and KeyCompU ( 'ALIAS' ) then:
        Result := tkModifier
        FRange := FRange + [ rsInProcHeader ]
    else if IsVirtualityModifier ( 'FINAL' ) then:
        Result := DoVirtualityModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func44 : TtkTokenKind:
    if KeyCompU ( 'SET' ) then:
        Result := tkKey
    else if KeyCompU ( 'PACKAGE' ) and ( TopPascalCodeFoldBlockType = cfbtNone ) then:
        Result := tkKey
        StartPascalCodeFoldBlock ( cfbtPackage )
    else if ( PasCodeFoldRange . BracketNestLevel = 0 ) and KeyCompU ( 'CVAR' ) and ( ( ( FTokenState = tsAfterTypedConst ) and ( TopPascalCodeFoldBlockType ( ) in [ cfbtConstBlock , cfbtLocalConstBlock ] ) ) or ( ( FTokenState in [ tsAtBeginOfStatement , tsAtExpressionEnd ] ) and ( fRange * [ rsInProcHeader ] = [ ] ) and ( TopPascalCodeFoldBlockType ( ) in [ cfbtVarBlock , cfbtLocalVarBlock ] ) ) or ( ( FTokenState in [ tsAtExpressionEnd ] ) and ( TopPascalCodeFoldBlockType ( ) in [ cfbtVarBlock , cfbtLocalVarBlock ] ) ) ) then:
        Result := tkModifier
        FNextTokenState := tsAfterCvar
    else:
        Result := tkIdentifier

function TSynPasSyn . Func45 : TtkTokenKind:
    if KeyCompU ( 'SHR' ) then:
        Result := tkKey
        DoAfterOperator
    else:
        Result := tkIdentifier

function TSynPasSyn . Func46 : TtkTokenKind:
    if ( rsInClassHeader in fRange ) and KeyCompU ( 'SEALED' ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in [ cfbtClass ] ) then:
        Result := tkModifier
        fRange := fRange + [ rsInClassHeader , rsAfterIdentifierOrValue ]
        // forward, in case of further class modifiers
        FOldRange := FOldRange - [ rsAfterIdentifierOrValue , rsInClassHeader ]
    else:
        Result := tkIdentifier

function TSynPasSyn . Func47 : TtkTokenKind:
    var
        IsExpr : Boolean
    if KeyCompU ( 'THEN' ) then:
        Result := tkKey
        FNextTokenState := tsAtBeginOfStatement
        CloseExprIfElseFolds
        IsExpr := False
        // in a "case", we need to distinguish a possible follwing "else"
        if ( TopPascalCodeFoldBlockType = cfbtIfThen ) then:
            IsExpr := TopFoldIsExpression
            EndPascalCodeFoldBlock
        if not ( IsExpr and StartPascalExprFoldBlock ( cfbtIfThen ) ) then:
            StartPascalCodeFoldBlock ( cfbtIfThen , TopPascalCodeFoldBlockType in [ cfbtCase , cfbtIfThen , cfbtIfElse , cfbtForDo , cfbtWhileDo , cfbtWithDo ] )
        if IsExpr then:
            FNextTokenState := tsNone
            FNextAtExprStart := True
    else:
        Result := tkIdentifier

function TSynPasSyn . Func49 : TtkTokenKind:
    if KeyCompU ( 'NOT' ) then:
        Result := tkKey
        DoAfterOperator
        FOldRange := FOldRange - [ rsAtPropertyOrReadWrite ]
    else:
        Result := tkIdentifier

function TSynPasSyn . Func52 : TtkTokenKind:
    if IsCallingConventionModifier ( 'PASCAL' ) then:
        Result := DoCallingConventionModifier
    else if KeyCompU ( 'RAISE' ) then:
        Result := tkKey
        DoCodeBlockStatement
        fRange := fRange + [ rsInRaise ]
        FNextTokenState := tsAfterRaise
    else:
        Result := tkIdentifier

function TSynPasSyn . Func54 : TtkTokenKind:
    if KeyCompU ( 'CLASS' ) then:
        Result := tkKey
        if ( rsAfterEqual in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and not ( rsInGenericConstraint in fRange ) then:
            FNextTokenState := tsAfterClass
            fRange := fRange + [ rsInClassHeader ] - [ rsInTypeSpecification , rsAfterEqual , rsProperty , rsInPropertyNameOrIndex , rsInProcHeader , rsInProcName , rsInParamDeclaration ]
            FOldRange := FOldRange - [ rsInClassHeader ]
            StartPascalCodeFoldBlock ( cfbtClass )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func55 : TtkTokenKind:
    if KeyCompU ( 'OBJECT' ) then:
        Result := tkKey
        if ( fRange * [ rsAfterEqualOrColon ] <> [ ] ) and not ( rsInProcHeader in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            FNextTokenState := tsAtBeginOfStatement
            fRange := fRange + [ rsInClassHeader ] - [ rsInTypeSpecification , rsAfterEqual ]
            FOldRange := FOldRange - [ rsInClassHeader ]
            StartPascalCodeFoldBlock ( cfbtClass )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func56 : TtkTokenKind:
    if IsPropertyDefinitionKey ( 'INDEX' ) then:
        Result := DoPropertyDefinitionKey
    else if KeyCompU ( 'OUT' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func57 : TtkTokenKind:
    if KeyCompU ( 'GOTO' ) then:
        Result := tkKey
    else if KeyCompU ( 'WHILE' ) then:
        Result := tkKey
        DoCodeBlockStatement
        StartPascalCodeFoldBlock ( cfbtWhileDo )
    else if KeyCompU ( 'XOR' ) then:
        Result := tkKey
        DoAfterOperator
    else:
        Result := tkIdentifier

function TSynPasSyn . Func58 : TtkTokenKind:
    if FExtendedKeywordsMode and KeyCompU ( 'EXIT' ) and ( TopPascalCodeFoldBlockType ( ) in PascalStatementBlocks ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( LinePtr [ Run + fStringLen ] <> ':' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func59 : TtkTokenKind:
    if IsCallingConventionModifier ( TopPascalCodeFoldBlockType ) and ( KeyCompU ( 'SAFECALL' ) or KeyCompU ( 'CPPDECL' ) ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func60 : TtkTokenKind:
    if KeyCompU ( 'WITH' ) then:
        Result := tkKey
        StartPascalCodeFoldBlock ( cfbtWithDo )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func61 : TtkTokenKind:
    if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( fRange * [ rsAtPropertyOrReadWrite , rsInGenericParams , rsInProcHeader , rsAfterEqualOrColon ] = [ ] ) and ( PasCodeFoldRange . SpecializeBracketNestLevel = 0 ) and ( ( rsProperty in fRange ) or ( ( fRange * [ rsProperty , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) and ( TopPascalCodeFoldBlockType in ProcModifierAllowed ) ) ) and KeyCompU ( 'DISPID' ) then:
        Result := tkKey
        if rsWasInProcHeader in fRange then:
            FRange := FRange + [ rsInProcHeader ]
        if rsProperty in fRange then:
            fRange := fRange + [ rsAtPropertyOrReadWrite ] - [ rsInTypeSpecification , rsInPropertyNameOrIndex ]
    else if KeyCompU ( 'GENERIC' ) and ( FRangeCompilerMode in [ pcmObjFPC , pcmUnknown ] ) and ( not ( TopPascalCodeFoldBlockType in PascalStatementBlocks + [ cfbtUses ] ) ) and ( FTokenState in tsAnyAtBeginOfStatement + [ tsAfterClass ] ) then:
        // TODO: this may be a generic procedure and need to close a var/const/label/type section
        //    if TopPascalCodeFoldBlockType in cfbtAnyTypeBlock then
        //      FNextTokenState := tsAtSpecializeName;
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func63 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    if KeyCompU ( 'PUBLIC' ) then:
        tfb := TopPascalCodeFoldBlockType
        if IsClassSection then:
            Result := DoClassSection
        (* outside class:
        procedure Foo              ; public name 'abc';
        procedure Foo                public name 'abc'; // no semicolon
        var Bar:function: integer {;} public name 'abc';
        var Bar:integer           {;} public name 'abc';
        var Bar:integer {;} cvar   ;  public name 'abc';
        const C:byte   = 1         ;  public;
    *)
        else if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( ( FTokenState in [ tsAfterTypedConst , tsAfterCvar ] ) or IsPublicOrExternalOrExport ( tfb ) ) then:
            Result := tkModifier
            FNextTokenState := tsAfterExternal
        else:
            Result := tkIdentifier
    else if KeyCompU ( 'RECORD' ) then:
        if not ( rsInGenericConstraint in fRange ) then:
            StartPascalCodeFoldBlock ( cfbtRecord )
            //FNextTokenState := tsAtBeginOfStatement;
            //if HasRangeCompilerModeswitch(pcsTypeHelpers) {and adv_record} then
            FNextTokenState := tsAfterClass
            fRange := fRange - [ rsInTypeSpecification , rsAfterEqual , rsProperty , rsInPropertyNameOrIndex , rsInProcHeader , rsInProcName , rsInParamDeclaration ]
            {and adv_record}
            if HasRangeCompilerModeswitch ( pcsTypeHelpers ) then:
                fRange := fRange + [ rsInClassHeader ]
            // highlight helper
            FOldRange := FOldRange - [ rsInClassHeader ]
        Result := tkKey
    else if KeyCompU ( 'ARRAY' ) then:
        Result := tkKey
    else if KeyCompU ( 'TRY' ) then:
        Result := tkKey
        if FAtExpressionStart and StartPascalExprFoldBlock ( cfbtTry ) then:
            // try-expression
            FNextAtExprStart := True
        else:
            if TopPascalCodeFoldBlockType in PascalStatementBlocks + [ cfbtUnitSection ] then:
                DoCodeBlockStatement
                StartPascalCodeFoldBlock ( cfbtTry )
            FNextTokenState := tsAtBeginOfStatement
    else if IsProcModifier and KeyCompU ( 'INLINE' ) then:
        Result := tkModifier
        FRange := FRange + [ rsInProcHeader ]
        FNextTokenState := tsAtExpressionEnd
    else:
        Result := tkIdentifier

function TSynPasSyn . Func64 : TtkTokenKind:
    if KeyCompU ( 'UNIT' ) then:
        if TopPascalCodeFoldBlockType = cfbtNone then:
            StartPascalCodeFoldBlock ( cfbtUnit )
        Result := tkKey
        fRange := fRange + [ rsInProcName ]
        FOldRange := FOldRange - [ rsInProcName ]
    else if KeyCompU ( 'USES' ) then:
        if ( TopPascalCodeFoldBlockType in [ cfbtNone , cfbtProgram , cfbtUnit , cfbtUnitSection ] ) then:
            StartPascalCodeFoldBlock ( cfbtUses )
        Result := tkKey
    // TODO: "class helper" fold at "class", but "type helper" fold at "helper"
    else if KeyCompU ( 'HELPER' ) then:
        if ( FTokenState = tsAfterClass ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            Result := tkKey
            // tkModifier
            fRange := fRange - [ rsInTypeSpecification , rsAfterEqual ] + [ rsInTypeHelper ]
        else if ( FTokenState = tsAfterEqualThenType ) and HasRangeCompilerModeswitch ( pcsTypeHelpers ) then:
            Result := tkKey
            fRange := fRange - [ rsInTypeSpecification , rsAfterEqual ] + [ rsInTypeHelper ]
            StartPascalCodeFoldBlock ( cfbtClass )
            // type helper
        else:
            Result := tkIdentifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func65 : TtkTokenKind:
    if KeyCompU ( 'REPEAT' ) then:
        Result := tkKey
        DoCodeBlockStatement
        FNextTokenState := tsAtBeginOfStatement
        StartPascalCodeFoldBlock ( cfbtRepeat )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func66 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    if KeyCompU ( 'TYPE' ) then:
        tfb := TopPascalCodeFoldBlockType
        // if inside a type section in class/record
        if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( tfb in cfbtVarConstTypeLabelExt + [ cfbtNone , cfbtProcedure , cfbtAnonymousProcedure , cfbtProgram , cfbtUnit , cfbtUnitSection , cfbtClass , cfbtClassSection , cfbtRecord ] ) then:
            if ( rsAfterEqualOrColon in fRange ) then:
                FOldRange := FOldRange - [ rsAfterEqualOrColon ]
                if HasRangeCompilerModeswitch ( pcsTypeHelpers ) then:
                    FNextTokenState := tsAfterEqualThenType
            else:
                // If already in cfbtClassTypeBlock, then keep block going / save the close, open
                if tfb in cfbtVarConstTypeLabelExt - [ cfbtClassTypeBlock ] then:
                    EndPascalCodeFoldBlockLastLine
                    tfb := TopPascalCodeFoldBlockType
                if tfb in [ cfbtClass , cfbtClassSection , cfbtRecord ] then:
                    StartPascalCodeFoldBlock ( cfbtClassTypeBlock )
                else if tfb in [ cfbtProcedure , cfbtAnonymousProcedure ] then:
                    StartPascalCodeFoldBlock ( cfbtLocalTypeBlock )
                else:
                    StartPascalCodeFoldBlock ( cfbtTypeBlock )
                FNextTokenState := tsAfterVarConstType
                fRange := fRange - [ rsProperty , rsInPropertyNameOrIndex , rsInProcHeader , rsInProcName , rsInParamDeclaration , rsInGenericParams , rsInGenericConstraint ]
                PasCodeFoldRange . ResetSpecializeBracketNestLevel
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func67 : TtkTokenKind:
    if ( FTokenState = tsAfterIs ) and KeyCompU ( 'NESTED' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func69 : TtkTokenKind:
    if KeyCompU ( 'DEFAULT' ) then:
        if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( fRange * [ rsAtPropertyOrReadWrite , rsInGenericParams , rsAfterEqualOrColon , rsInProcHeader ] = [ ] ) and ( PasCodeFoldRange . SpecializeBracketNestLevel = 0 ) and ( ( ( TopPascalCodeFoldBlockType in [ cfbtClass , cfbtClassSection , cfbtRecord ] ) and ( rsAfterClassMembers in fRange ) ) or ( rsProperty in fRange ) ) then:
            if rsProperty in fRange then:
                Result := DoPropertyDefinitionKey
            else:
                Result := tkModifier
        else:
            Result := tkIdentifier
    else if IsVirtualityModifier ( 'DYNAMIC' ) then:
        Result := DoVirtualityModifier
    // currently same check as IsVirtualityModifier
    else if IsVirtualityModifier ( 'MESSAGE' ) then:
        Result := tkModifier
        FRange := FRange + [ rsInProcHeader ]
    else:
        Result := tkIdentifier

function TSynPasSyn . Func71 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    tfb := TopPascalCodeFoldBlockType
    if IsCallingConventionModifier ( 'STDCALL' , tfb ) then:
        Result := DoCallingConventionModifier
    else if KeyCompU ( 'CONST' ) then:
        if ( PasCodeFoldRange . BracketNestLevel = 0 ) and not ( rsInGenericParams in fRange ) then:
            // If already in cfbtClassTypeBlock, then keep block going / save the close, open
            if tfb in cfbtVarConstTypeLabelExt - [ cfbtClassConstBlock ] then:
                EndPascalCodeFoldBlockLastLine
                tfb := TopPascalCodeFoldBlockType
            if tfb in [ cfbtClass , cfbtClassSection , cfbtRecord ] then:
                StartPascalCodeFoldBlock ( cfbtClassConstBlock )
            else if tfb in [ cfbtProcedure , cfbtAnonymousProcedure ] then:
                StartPascalCodeFoldBlock ( cfbtLocalConstBlock )
            else if ( tfb in [ cfbtNone , cfbtProgram , cfbtUnit , cfbtUnitSection ] ) then:
                StartPascalCodeFoldBlock ( cfbtConstBlock )

            FNextTokenState := tsAfterVarConstType
            fRange := fRange - [ rsProperty , rsInPropertyNameOrIndex , rsInProcHeader , rsInProcName , rsInParamDeclaration ]
        Result := tkKey
    else if KeyCompU ( 'BITPACKED' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func72 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    tfb := TopPascalCodeFoldBlockType
    if KeyCompU ( 'STATIC' ) and ( tfb in [ cfbtClass , cfbtClassSection , cfbtRecord , cfbtClassConstBlock , cfbtClassTypeBlock ] ) and ( fRange * [ rsAfterEqualOrColon , rsInProcHeader , rsProperty ] = [ ] ) and ( fRange * [ rsAfterClassMembers , rsAfterClassField ] <> [ ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
        if rsWasInProcHeader in fRange then:
            fRange := fRange + [ rsInProcHeader ]
        // there may be inline, noinline, overload, message, cdecl
        Result := tkModifier
    else if IsCallingConventionModifier ( 'WINAPI' , tfb ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func73 : TtkTokenKind:
    if KeyCompU ( 'EXCEPT' ) then:
        Result := tkKey
        // no semicolon before except
        EndStatement ( TopPascalCodeFoldBlockType , [ cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfThen , cfbtIfElse ] )
        if ( TopPascalCodeFoldBlockType = cfbtTry ) and TopFoldIsExpression and StartPascalExprFoldBlock ( cfbtExcept ) then:
            // try-expression
            FNextAtExprStart := True
        else:
            DoCodeBlockStatement
            SmartCloseBeginEndBlocks ( cfbtTry )
            if TopPascalCodeFoldBlockType = cfbtTry then:
                StartPascalCodeFoldBlock ( cfbtExcept )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func75 : TtkTokenKind:
    if IsPropertyDefinitionKey ( 'WRITE' ) then:
        Result := DoPropertyDefinitionKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func76 : TtkTokenKind:
    if KeyCompU ( 'UNTIL' ) then:
        Result := tkKey
        // no semicolon before until;
        DoCodeBlockStatement
        EndStatement ( TopPascalCodeFoldBlockType , [ cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfThen , cfbtIfElse ] )
        SmartCloseBeginEndBlocks ( cfbtRepeat )
        if TopPascalCodeFoldBlockType = cfbtRepeat then:
            EndPascalCodeFoldBlock
    else:
        Result := tkIdentifier

function TSynPasSyn . Func79 : TtkTokenKind:
    function NextTokenIsTo : boolean:
        var
            s : String
            i , l : integer
        Result := LinePtr [ Run + fStringLen ] in [ #0 , ' ' , #9 , '(' , '{' ]
        // must be space or comment or next line
        if not Result then:
            exit

        Result := not ScanAheadForNextToken ( fStringLen , s , i , l , 1 )
        // if it isn't found on the next line, assume true
        if Result then:
            exit

        Result := ( l = 2 ) and ( s [ i ] in [ 't' , 'T' ] ) and ( s [ i + 1 ] in [ 'o' , 'O' ] )
    if KeyCompU ( 'FINALLY' ) then:
        Result := tkKey
        DoCodeBlockStatement
        // no semicolon before finally
        EndStatement ( TopPascalCodeFoldBlockType , [ cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfThen , cfbtIfElse ] )
        SmartCloseBeginEndBlocks ( cfbtTry )
        if TopPascalCodeFoldBlockType = cfbtTry then:
            StartPascalCodeFoldBlock ( cfbtExcept )
    else if HasRangeCompilerModeswitch ( pcsFunctionReferences ) and ( FTokenState <> tsAfterEqualThenType ) and KeyCompU ( 'REFERENCE' ) and CouldBeAtStartOfTypeDef and NextTokenIsTo then:
        FNextTokenState := tsAfterReferenceTo
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func81 : TtkTokenKind:
    if IsPropertyDefinitionKey ( 'STORED' ) then:
        Result := DoPropertyDefinitionKey
    else if KeyCompU ( 'INTERFACE' ) then:
        if ( rsAfterEqual in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            // type IFoo = INTERFACE
            fRange := fRange + [ rsInClassHeader ] - [ rsInTypeSpecification , rsAfterEqual ]
            FOldRange := FOldRange - [ rsInClassHeader ]
            StartPascalCodeFoldBlock ( cfbtClass )
        else if not ( rsAfterEqualOrColon in fRange ) and ( fRange * [ rsInterface , rsImplementation ] = [ ] ) then:
            // unit section INTERFACE
            CloseBeginEndBlocksBeforeProc
            if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabel then:
                EndPascalCodeFoldBlockLastLine
            if TopPascalCodeFoldBlockType = cfbtUnitSection then:
                EndPascalCodeFoldBlockLastLine
            StartPascalCodeFoldBlock ( cfbtUnitSection )
            fRange := fRange + [ rsInterface ]
            // Interface has no ";", implicit end of statement
        FNextTokenState := tsAtBeginOfStatement
        Result := tkKey
    else if IsHintModifier ( 'DEPRECATED' ) then:
        Result := DoHintModifier
        FNextTokenState := tsAfterDeprecated
    else:
        Result := tkIdentifier

function TSynPasSyn . Func84 : TtkTokenKind:
    if ( ( ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in [ cfbtClass , cfbtClassSection ] ) ) or IsVirtualityModifier ) and KeyCompu ( 'ABSTRACT' ) then:
        Result := tkModifier
        // type foo = class abstract
        if ( rsInClassHeader in fRange ) and ( TopPascalCodeFoldBlockType = cfbtClass ) then:
            fRange := fRange + [ rsInClassHeader , rsAfterIdentifierOrValue ]
            // forward, in case of further class modifiers  end
            FOldRange := FOldRange - [ rsInClassHeader , rsAfterIdentifierOrValue ]
        // procedure foo; virtual; abstract;
        else if IsVirtualityModifier ( 'ABSTRACT' ) then:
            Result := DoVirtualityModifier
        else:
            Result := tkIdentifier
    else if HasRangeCompilerModeswitch ( [ pcsObjectiveC1 , pcsObjectiveC2 ] ) and KeyCompU ( 'OBJCCLASS' ) then:
        Result := tkKey
        if ( rsAfterEqualOrColon in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            fRange := fRange + [ rsInObjcProtocol ] - [ rsInTypeSpecification , rsAfterEqual ]
            FOldRange := FOldRange - [ rsInObjcProtocol ]
            StartPascalCodeFoldBlock ( cfbtClass )
    else if IsCallingConventionModifier ( 'OLDFPCCALL' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func85 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    tfb := TopPascalCodeFoldBlockType
    if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) and ( tfb in ProcModifierAllowedNoVar - [ cfbtClass , cfbtClassSection ] ) and KeyCompU ( 'FORWARD' ) then:
        Result := tkModifier
        if tfb = cfbtProcedure then:
            EndPascalCodeFoldBlock ( True )
    else if KeyCompU ( 'LIBRARY' ) then:
        if IsHintModifier ( tfb ) then:
            Result := DoHintModifier
        else:
            fRange := fRange - [ rsInterface ] + [ rsImplementation ]
            if tfb = cfbtNone then:
                StartPascalCodeFoldBlock ( cfbtProgram )
            Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func86 : TtkTokenKind:
    if IsCallingConventionModifier ( 'VARARGS' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func87 : TtkTokenKind:
    if ( FStringKeywordMode in [ spsmDefault , spsmStringOnly ] ) and KeyCompU ( 'STRING' ) then:
        Result := tkKey
        FTokenIsValueOrTypeName := True
    else:
        Result := tkIdentifier

function TSynPasSyn . Func88 : TtkTokenKind:
    if KeyCompU ( 'PROGRAM' ) then:
        fRange := fRange - [ rsInterface ] + [ rsImplementation ]
        if TopPascalCodeFoldBlockType = cfbtNone then:
            StartPascalCodeFoldBlock ( cfbtProgram )
        Result := tkKey
    else if IsCallingConventionModifier ( 'MWPASCAL' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func89 : TtkTokenKind:
    function ScanForClassSection : Boolean:
        var
            FndLine : String
            FndPos , FndLen : integer
        Result := ScanAheadForNextToken ( 7 , FndLine , FndPos , FndLen )
        if Result then:
            Result := ( FndLine [ FndPos ] in [ 'p' , 'P' ] ) and ( ( ( FndLen = 7 ) and KeyCompEx ( @ FndLine [ FndPos + 1 ] , PChar ( 'rivate' ) , 6 ) ) or ( ( FndLen = 9 ) and KeyCompEx ( @ FndLine [ FndPos + 1 ] , PChar ( 'rotected' ) , 8 ) ) )

    if KeyCompU ( 'CPPCLASS' ) then:
        Result := tkKey
        if ( rsAfterEqualOrColon in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            // rsInObjcProtocol: allow external
            fRange := fRange + [ rsInObjcProtocol ] - [ rsInTypeSpecification , rsAfterEqual ]
            StartPascalCodeFoldBlock ( cfbtClass )
    else if IsClassSection ( 'STRICT' ) and ScanForClassSection then:
        CloseFolds ( TopPascalCodeFoldBlockType , [ cfbtClassConstBlock , cfbtClassTypeBlock ] )
        FNextTokenState := tsAtBeginOfStatement
        // flag for private/proctected (must be next)
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func91 : TtkTokenKind:
    if KeyCompU ( 'DOWNTO' ) then:
        Result := tkKey
    else if IsClassSection ( 'PRIVATE' ) then:
        Result := DoClassSection
    else:
        Result := tkIdentifier

function TSynPasSyn . Func92 : TtkTokenKind:
    if D4syntax and IsProcModifier and KeyCompU ( 'OVERLOAD' ) then:
        Result := tkModifier
        FRange := FRange + [ rsInProcHeader ]
        FNextTokenState := tsAtExpressionEnd
    else if KeyCompU ( 'NOINLINE' ) and IsProcModifier then:
        Result := tkModifier
        FRange := FRange + [ rsInProcHeader ]
        FNextTokenState := tsAtExpressionEnd
    else if KeyCompU ( 'INHERITED' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func94 : TtkTokenKind:
    if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) and ( TopPascalCodeFoldBlockType in ProcModifierAllowedNoVar ) and ( ( rsAfterClassMembers in fRange ) or not ( TopPascalCodeFoldBlockType ( ) in [ cfbtClass , cfbtClassSection ] ) ) and KeyCompU ( 'ASSEMBLER' ) then:
        Result := tkModifier
        FRange := FRange + [ rsInProcHeader ]
    else if IsPropertyDefinitionKey ( 'READONLY' ) then:
        Result := tkKey
        FOldRange := FOldRange - [ rsAtPropertyOrReadWrite , rsInGenericParams , rsInGenericConstraint , rsInPropertyNameOrIndex ]
        PasCodeFoldRange . ResetSpecializeBracketNestLevel
    else:
        Result := tkIdentifier

function TSynPasSyn . Func95 : TtkTokenKind:
    // FTokenState <> tsAfterAbsolute
    if KeyCompU ( 'ABSOLUTE' ) and ( TopPascalCodeFoldBlockType in cfbtVarConstType ) and ( fRange * [ rsInTypeSpecification , rsAfterEqualOrColon , rsProperty ] = [ rsInTypeSpecification ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( FTokenState in [ tsNone , tsAtExpressionEnd ] ) then:
        Result := tkModifier
        // prevent:          var foo absolute absolute; // at same address as variable named absolute
        // does not prevent: var foo absolute bar absolute abc; // not valid code
        FNextTokenState := tsAfterAbsolute
    else if KeyCompU ( 'CONTAINS' ) and ( TopPascalCodeFoldBlockType = cfbtPackage ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func96 : TtkTokenKind:
    if IsClassSection ( 'PUBLISHED' ) then:
        Result := DoClassSection
    else if IsVirtualityModifier ( 'OVERRIDE' ) then:
        Result := DoVirtualityModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func97 : TtkTokenKind:
    if KeyCompU ( 'THREADVAR' ) then:
        Result := tkKey
        if TopPascalCodeFoldBlockType ( ) in cfbtVarConstTypeLabelExt then:
            EndPascalCodeFoldBlockLastLine
        StartPascalCodeFoldBlock ( cfbtVarBlock )
    else if ( rsInObjcProtocol in fRange ) and KeyCompU ( 'REQUIRED' ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in [ cfbtClass , cfbtClassSection ] ) then:
        Result := tkKey
        fRange := fRange - [ rsAfterClassMembers , rsInTypeSpecification ]
        StartPascalCodeFoldBlock ( cfbtClassSection )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func98 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    tfb := TopPascalCodeFoldBlockType
    if KeyCompU ( 'EXPORT' ) and ( PasCodeFoldRange . BracketNestLevel <= 1 ) and ( ( FTokenState in [ tsAfterTypedConst , tsAfterCvar ] ) or IsPublicOrExternalOrExport ( tfb ) ) then:
        (*  procedure Foo              ; export;
        procedure Foo                export;  // no semicolon
        var Bar:function: integer {;} export name 'abc';
        var Bar:integer           {;} export;
        var Bar:integer           {;} export name 'abc';
        var Bar:integer {;} cvar   ;  export name 'abc';
        const C:byte   = 1         ;  export;
    *)
        Result := tkModifier
        FNextTokenState := tsAfterExternal
    else if KeyCompU ( 'NODEFAULT' ) then:
        if rsProperty in fRange then:
            Result := tkModifier
        else:
            Result := tkIdentifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func99 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    tfb := TopPascalCodeFoldBlockType
    if KeyCompU ( 'EXTERNAL' ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( IsPublicOrExternalOrExport ( tfb ) or ( rsInObjcProtocol in fRange ) ) then:
        (* NOT after const ... ; {cvar;}
    *)
        Result := tkModifier
        FOldRange := FOldRange - [ rsInObjcProtocol ]
        FNextTokenState := tsAfterExternal
        if tfb = cfbtProcedure then:
            EndPascalCodeFoldBlock ( True )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func100 : TtkTokenKind:
    (*  TODO: The delpi compiler has an "Automated" class section. But FPC does not have it.
            So even in "$mode delphi" this is not available.
            If this is needed, then we need a "property compiler"
  *)
    //if (FRangeCompilerMode = pcmDelphi) and  IsClassSection('AUTOMATED') then
    //  Result := DoClassSection
    //else
    if ( rsInProcHeader in fRange ) and KeyCompU ( 'CONSTREF' ) and ( PasCodeFoldRange . BracketNestLevel = 1 ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func101 : TtkTokenKind:
    if IsCallingConventionModifier ( 'REGISTER' ) then:
        Result := DoCallingConventionModifier
    else if IsHintModifier ( 'PLATFORM' ) then:
        Result := DoHintModifier
    else if FExtendedKeywordsMode and KeyCompU ( 'CONTINUE' ) and ( TopPascalCodeFoldBlockType in PascalStatementBlocks ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( LinePtr [ Run + fStringLen ] <> ':' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func102 : TtkTokenKind:
    var
        ForcedProc : Boolean
    if KeyCompU ( 'FUNCTION' ) then:
        // In case code above may be incomplete, do some heuristics
        ForcedProc := ( FAtLineStart and NextTokenIsProcedureName ( True ) )
        if ForcedProc or not ( ( FTokenState = tsAfterReferenceTo ) or CouldBeAtStartOfTypeDef ) then:
            if ( not ForcedProc ) and ( TopPascalCodeFoldBlockType in PascalStatementBlocks ) and IsAnonymousFunc ( 8 , True ) then:
                StartPascalCodeFoldBlock ( cfbtAnonymousProcedure )
                PasCodeFoldRange . BracketNestLevel := 0
                // Reset in case of partial code
                FNextTokenState := tsAfterAnonProc
            else:
                if not ( rsAfterEqualOrColon in fRange ) or ( FAtLineStart and NextTokenIsProcedureName ) then:
                    DoProcFuncHeader ( [ cfbtClass , cfbtClassSection , cfbtRecord ] )
                    fRange := fRange + [ rsInProcName ]
        fRange := fRange + [ rsInProcHeader ]
        FOldRange := FOldRange - [ rsInProcName ]
        Result := tkKey
    else if ( rsInObjcProtocol in fRange ) and KeyCompU ( 'OPTIONAL' ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in [ cfbtClass , cfbtClassSection , cfbtClassConstBlock , cfbtClassTypeBlock ] ) then:
        Result := tkKey
        fRange := fRange - [ rsAfterClassMembers , rsInTypeSpecification ]
        StartPascalCodeFoldBlock ( cfbtClassSection )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func103 : TtkTokenKind:
    if IsVirtualityModifier ( 'VIRTUAL' ) then:
        Result := DoVirtualityModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func105 : TtkTokenKind:
    var
        ForcedProc : Boolean
    if KeyCompU ( 'PROCEDURE' ) then:
        // In case code above may be incomplete, do some heuristics
        ForcedProc := ( FAtLineStart and NextTokenIsProcedureName ( True ) )
        if ForcedProc or not ( ( FTokenState = tsAfterReferenceTo ) or CouldBeAtStartOfTypeDef ) then:
            if ( not ForcedProc ) and ( TopPascalCodeFoldBlockType in PascalStatementBlocks ) and IsAnonymousFunc ( 9 , False ) then:
                StartPascalCodeFoldBlock ( cfbtAnonymousProcedure )
                PasCodeFoldRange . BracketNestLevel := 0
                // Reset in case of partial code
                FNextTokenState := tsAfterAnonProc
            else:
                if not ( rsAfterEqualOrColon in fRange ) or ( FAtLineStart and NextTokenIsProcedureName ( True ) ) then:
                    DoProcFuncHeader ( [ cfbtClass , cfbtClassSection , cfbtRecord ] )
                    fRange := fRange + [ rsInProcName ]
        fRange := fRange + [ rsInProcHeader ]
        FOldRange := FOldRange - [ rsInProcName ]
        Result := tkKey
    else if KeyCompU ( 'SPECIALIZE' ) and ( FRangeCompilerMode in [ pcmObjFPC , pcmUnknown ] ) then:
        Result := tkKey
        if rsProperty in fRange then:
            fRange := fRange + [ rsAtPropertyOrReadWrite ]
            FOldRange := FOldRange - [ rsAtPropertyOrReadWrite ]
        else if rsInRaise in fRange then:
            FNextTokenState := tsAfterRaise

        if not ( rsInTypeSpecification in fRange ) then:
            FNextTokenState := tsAtSpecializeName
        // overrides tsAfterRaise;
    else:
        Result := tkIdentifier

function TSynPasSyn . Func106 : TtkTokenKind:
    if IsClassSection ( 'PROTECTED' ) then:
        Result := DoClassSection
    else:
        Result := tkIdentifier

function TSynPasSyn . Func108 : TtkTokenKind:
    if KeyCompU ( 'OPERATOR' ) then:
        {cfbtClass,}
        DoProcFuncHeader ( [ cfbtClassSection , cfbtRecord ] )
        // only in records
        //fRange := fRange + [rsInProcName];
        FOldRange := FOldRange - [ rsInProcName ]
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func112 : TtkTokenKind:
    if KeyCompU ( 'REQUIRES' ) and ( TopPascalCodeFoldBlockType = cfbtPackage ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func117 : TtkTokenKind:
    if KeyCompU ( 'EXPORTS' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func122 : TtkTokenKind:
    if KeyCompU ( 'OTHERWISE' ) then:
        Result := tkKey
        //DebugLn('  ### Otherwise');
        EndStatementLastLine ( TopPascalCodeFoldBlockType , [ cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfThen , cfbtIfElse ] )
        if TopPascalCodeFoldBlockType = cfbtCase then:
            if TopFoldIsExpression and StartPascalExprFoldBlock ( cfbtCaseElse ) then:
                FNextAtExprStart := True
            else:
                StartPascalCodeFoldBlock ( cfbtCaseElse , True )
            FTokenIsCaseLabel := True
    else:
        Result := tkIdentifier

function TSynPasSyn . Func124 : TtkTokenKind:
    if HasRangeCompilerModeswitch ( [ pcsObjectiveC1 , pcsObjectiveC2 ] ) and KeyCompU ( 'OBJCCATEGORY' ) then:
        Result := tkKey
        if ( rsAfterEqualOrColon in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            fRange := fRange + [ rsInObjcProtocol ] - [ rsInTypeSpecification , rsAfterEqual ]
            FOldRange := FOldRange - [ rsInObjcProtocol ]
            StartPascalCodeFoldBlock ( cfbtClass )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func125 : TtkTokenKind:
    if IsCallingConventionModifier ( TopPascalCodeFoldBlockType ) and ( KeyCompU ( 'NORETURN' ) or KeyCompU ( 'MS_ABI_CDECL' ) ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func126 : TtkTokenKind:
    if D4syntax and KeyCompU ( 'IMPLEMENTS' ) then:
        if rsProperty in fRange then:
            Result := tkKey
        else:
            Result := tkIdentifier
    else if IsCallingConventionModifier ( 'NOSTACKFRAME' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func128 : TtkTokenKind:
    if ( FStringKeywordMode in [ spsmDefault ] ) and KeyCompU ( 'WIDESTRING' ) then:
        Result := tkKey
        FTokenIsValueOrTypeName := True
    else:
        Result := tkIdentifier

function TSynPasSyn . Func129 : TtkTokenKind:
    if KeyCompU ( 'DISPINTERFACE' ) then:
        Result := tkKey
        if ( rsAfterEqual in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            fRange := fRange + [ rsInClassHeader ] - [ rsInTypeSpecification , rsAfterEqual ]
            FOldRange := FOldRange - [ rsInClassHeader ]
            StartPascalCodeFoldBlock ( cfbtClass )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func130 : TtkTokenKind:
    if ( FStringKeywordMode in [ spsmDefault ] ) and KeyCompU ( 'ANSISTRING' ) then:
        Result := tkKey
        FTokenIsValueOrTypeName := True
    else if ( ( ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( FTokenState = tsAtBeginOfStatement ) and ( fRange * [ rsAfterClassMembers , rsAfterEqualOrColon , rsInProcHeader , rsProperty ] = [ rsAfterClassMembers ] ) ) or IsVirtualityModifier ) and KeyCompU ( 'ENUMERATOR' ) and ( TopPascalCodeFoldBlockType in [ cfbtClass , cfbtClassSection , cfbtRecord ] ) then:
        Result := tkModifier
        if rsWasInProcHeader in fRange then:
            FRange := FRange + [ rsInProcHeader ]
    else:
        Result := tkIdentifier

function TSynPasSyn . Func132 : TtkTokenKind:
    if D4syntax and IsVirtualityModifier ( 'REINTRODUCE' ) then:
        Result := DoVirtualityModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func133 : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    if KeyCompU ( 'PROPERTY' ) then:
        Result := tkKey
        fRange := fRange + [ rsProperty , rsAtPropertyOrReadWrite ] - [ rsAfterEqual , rsInTypeSpecification , rsInProcHeader , rsInProcName , rsInParamDeclaration , rsInGenericParams , rsInGenericConstraint ]
        PasCodeFoldRange . ResetSpecializeBracketNestLevel
        if rrsInPropertyNameOrIndex in FRequiredStates then:
            fRange := fRange + [ rsInPropertyNameOrIndex ]
        tfb := CloseFolds ( TopPascalCodeFoldBlockType , [ cfbtClassConstBlock , cfbtClassTypeBlock ] )
        if tfb in [ cfbtClass , cfbtClassSection , cfbtRecord ] then:
            fRange := fRange + [ rsAfterClassMembers ]
        FOldRange := FOldRange - [ rsInProcName ]
    else:
        Result := tkIdentifier

function TSynPasSyn . Func136 : TtkTokenKind:
    if KeyCompU ( 'FINALIZATION' ) then:
        PasCodeFoldRange . ResetBracketNestLevel
        // Reset in case of partial code
        CloseBeginEndBlocksBeforeProc
        if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabel then:
            EndPascalCodeFoldBlockLastLine
        if TopPascalCodeFoldBlockType = cfbtUnitSection then:
            EndPascalCodeFoldBlockLastLine
        StartPascalCodeFoldBlock ( cfbtUnitSection )
        fRange := fRange - [ rsInterface ] + [ rsImplementation ]
        FNextTokenState := tsAtBeginOfStatement
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func139 : TtkTokenKind:
    if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) and ( TopPascalCodeFoldBlockType in ProcModifierAllowedNoVar ) and ( ( rsAfterClassMembers in fRange ) or not ( TopPascalCodeFoldBlockType ( ) in [ cfbtClass , cfbtClassSection ] ) ) and KeyCompU ( 'WEAKEXTERNAL' ) then:
        Result := tkModifier
        if TopPascalCodeFoldBlockType = cfbtProcedure then:
            EndPascalCodeFoldBlock ( True )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func141 : TtkTokenKind:
    if KeyCompU ( 'WRITEONLY' ) then:
        if rsProperty in fRange then:
            Result := tkKey
        else:
            Result := tkIdentifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func142 : TtkTokenKind:
    if IsHintModifier ( 'EXPERIMENTAL' ) then:
        Result := DoHintModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func143 : TtkTokenKind:
    if KeyCompU ( 'DESTRUCTOR' ) then:
        DoProcFuncHeader ( [ cfbtClass , cfbtClassSection , cfbtRecord ] )
        fRange := fRange + [ rsInProcName ]
        FOldRange := FOldRange - [ rsInProcName ]
        Result := tkKey
    else if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) and ( TopPascalCodeFoldBlockType in ProcModifierAllowedNoVar ) and ( ( rsAfterClassMembers in fRange ) or not ( TopPascalCodeFoldBlockType ( ) in [ cfbtClass , cfbtClassSection ] ) ) and KeyCompU ( 'COMPILERPROC' ) then:
        // fpc modifier
        Result := tkModifier
        FRange := FRange + [ rsInProcHeader ]
    else:
        Result := tkIdentifier

function TSynPasSyn . Func144 : TtkTokenKind:
    if HasRangeCompilerModeswitch ( [ pcsObjectiveC1 , pcsObjectiveC2 ] ) and KeyCompU ( 'OBJCPROTOCOL' ) then:
        Result := tkKey
        if ( rsAfterEqualOrColon in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            fRange := fRange + [ rsInObjcProtocol ] - [ rsInTypeSpecification , rsAfterEqual ]
            FOldRange := FOldRange - [ rsInObjcProtocol ]
            StartPascalCodeFoldBlock ( cfbtClass )
    else:
        Result := tkIdentifier

function TSynPasSyn . Func151 : TtkTokenKind:
    if IsHintModifier ( 'UNIMPLEMENTED' ) then:
        Result := DoHintModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func158 : TtkTokenKind:
    if ( FStringKeywordMode in [ spsmDefault ] ) and KeyCompU ( 'UNICODESTRING' ) then:
        Result := tkKey
        FTokenIsValueOrTypeName := True
    else:
        Result := tkIdentifier

function TSynPasSyn . Func166 : TtkTokenKind:
    if KeyCompU ( 'CONSTRUCTOR' ) then:
        // mode delphi: generic constraint: TFoo<V: constructor>
        if not ( rsAfterEqualOrColon in fRange ) or ( FAtLineStart and NextTokenIsProcedureName ) and not ( rsInGenericConstraint in fRange ) then:
            DoProcFuncHeader ( [ cfbtClass , cfbtClassSection , cfbtRecord ] )
            fRange := fRange + [ rsInProcName ]
            FOldRange := FOldRange - [ rsInProcName ]
        Result := tkKey
    else if KeyCompU ( 'IMPLEMENTATION' ) then:
        PasCodeFoldRange . ResetBracketNestLevel
        // Reset in case of partial code
        CloseBeginEndBlocksBeforeProc
        if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabel then:
            EndPascalCodeFoldBlockLastLine
        if TopPascalCodeFoldBlockType = cfbtUnitSection then:
            EndPascalCodeFoldBlockLastLine
        StartPascalCodeFoldBlock ( cfbtUnitSection )
        fRange := fRange - [ rsInterface ] + [ rsImplementation ]
        // implicit end of statement
        FNextTokenState := tsAtBeginOfStatement
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func167 : TtkTokenKind:
    if ( FStringKeywordMode in [ spsmDefault ] ) and KeyCompU ( 'SHORTSTRING' ) then:
        Result := tkKey
        FTokenIsValueOrTypeName := True
    else if IsCallingConventionModifier ( 'MS_ABI_DEFAULT' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func168 : TtkTokenKind:
    if KeyCompU ( 'INITIALIZATION' ) then:
        PasCodeFoldRange . ResetBracketNestLevel
        // Reset in case of partial code
        CloseBeginEndBlocksBeforeProc
        if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabel then:
            EndPascalCodeFoldBlockLastLine
        if TopPascalCodeFoldBlockType = cfbtUnitSection then:
            EndPascalCodeFoldBlockLastLine
        StartPascalCodeFoldBlock ( cfbtUnitSection )
        fRange := fRange - [ rsInterface ] + [ rsImplementation ]
        FNextTokenState := tsAtBeginOfStatement
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func170 : TtkTokenKind:
    if ( FStringKeywordMode in [ spsmDefault ] ) and KeyComp ( 'UTF8STRING' ) then:
        Result := tkKey
        FTokenIsValueOrTypeName := True
    else:
        Result := tkIdentifier

function TSynPasSyn . Func181 : TtkTokenKind:
    if ( FStringKeywordMode in [ spsmDefault ] ) and KeyCompU ( 'RAWBYTESTRING' ) then:
        Result := tkKey
        FTokenIsValueOrTypeName := True
    else:
        Result := tkIdentifier

function TSynPasSyn . Func191 : TtkTokenKind:
    if KeyCompU ( 'RESOURCESTRING' ) then:
        Result := tkKey
        if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabel then:
            EndPascalCodeFoldBlockLastLine
        StartPascalCodeFoldBlock ( cfbtVarBlock )
    else if KeyCompU ( 'STRINGRESOURCE' ) then:
        Result := tkKey
    else:
        Result := tkIdentifier

function TSynPasSyn . Func111 : TtkTokenKind:
    if IsCallingConventionModifier ( 'VECTORCALL' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func178 : TtkTokenKind:
    if IsCallingConventionModifier ( 'SYSV_ABI_CDECL' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . Func220 : TtkTokenKind:
    if IsCallingConventionModifier ( 'SYSV_ABI_DEFAULT' ) then:
        Result := DoCallingConventionModifier
    else:
        Result := tkIdentifier

function TSynPasSyn . IsPublicOrExternalOrExport ( tfb : TPascalCodeFoldBlockType ) : Boolean:
    // Todo: Do we need tsAfterCvar?
    Result := ( not ( FTokenState in [ tsAfterExternal , tsAfterExternalName , tsAfterVarConstType ] ) ) and ( ( ( fRange * [ rsProperty , rsAfterEqualOrColon ] = [ ] ) and ( ( fRange * [ rsInProcHeader , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) or ( ( FTokenState in [ tsAtExpressionEnd ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) ) ) and ( tfb in ProcModifierAllowed - [ cfbtClass , cfbtClassSection , cfbtRecord , cfbtClassConstBlock , cfbtClassTypeBlock ] ) ) or ( ( FTokenState in [ tsAtBeginOfStatement , tsAfterCvar , tsAtExpressionEnd ] ) and ( tfb in [ cfbtVarBlock , cfbtLocalVarBlock ] ) ) )

function TSynPasSyn . IsCallingConventionModifier ( tfb : TPascalCodeFoldBlockType ) : Boolean:
    // CDECL without semicolon
    // for anon function it may be in [cdecl]
    // after semicolon
    // [cdecl]
    Result := ( tfb in ProcModifierAllowed + [ cfbtAnonymousProcedure ] ) and ( fRange * [ rsProperty , rsAfterEqualOrColon ] = [ ] ) and ( PasCodeFoldRange . RoundBracketNestLevel = 0 ) and ( ( ( ( rsInProcName in fRange ) and ( ( FTokenState in [ tsAtExpressionEnd ] ) ) or ( ( fRange * [ rsInProcName , rsInProcHeader ] = [ rsInProcHeader ] ) and ( FTokenState in [ tsNone , tsAtExpressionEnd ] ) ) ) and ( ( PasCodeFoldRange . BracketNestLevel = 0 ) or ( ( tfb = cfbtAnonymousProcedure ) and ( PasCodeFoldRange . BracketNestLevel <= 1 ) ) ) ) or ( ( rsWasInProcHeader in fRange ) and ( ( ( FTokenState in [ tsAtBeginOfStatement ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) ) or ( PasCodeFoldRange . BracketNestLevel = 1 ) ) ) )

function TSynPasSyn . IsCallingConventionModifier ( const AnUpperKey : string ) : Boolean:
    Result := IsCallingConventionModifier ( TopPascalCodeFoldBlockType ) and KeyCompU ( AnUpperKey )

function TSynPasSyn . IsCallingConventionModifier ( const AnUpperKey : string ; tfb : TPascalCodeFoldBlockType ) : Boolean:
    Result := IsCallingConventionModifier ( tfb ) and KeyCompU ( AnUpperKey )

function TSynPasSyn . DoCallingConventionModifier : TtkTokenKind:
    FRange := FRange + [ rsInProcHeader ] - [ rsWasInProcHeader ]
    Result := tkModifier

function TSynPasSyn . IsHintModifier ( tfb : TPascalCodeFoldBlockType ) : Boolean:
    Result := ( fRange * [ rsAfterEqualOrColon , rsProperty ] = [ ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 )
    if not Result then:
        exit
    case tfb of:
        //cfbtVarConstType:
        cfbtVarBlock , cfbtLocalVarBlock , cfbtConstBlock , cfbtLocalConstBlock:
            result := ( FTokenState <> tsAfterAbsolute ) and ( ( fRange * [ rsInTypeSpecification , rsAfterEqualOrColon ] = [ rsInTypeSpecification ] ) or ( fRange * [ rsAfterEqual , rsAfterEqualOrColon ] = [ rsAfterEqual ] ) )
        cfbtTypeBlock , cfbtLocalTypeBlock:
            result := ( FTokenState <> tsAfterAbsolute ) and ( ( fRange * [ rsInTypeSpecification , rsAfterEqualOrColon ] = [ rsInTypeSpecification ] ) or ( ( rsWasInProcHeader in fRange ) and ( FTokenState in [ tsAtBeginOfStatement , tsAfterDeprecated ] ) ) )
        cfbtClass , cfbtClassSection , cfbtRecord , cfbtRecordCase , cfbtRecordCaseSection , cfbtClassConstBlock:
            // should not happen, no default values in structs
            result := ( ( fRange * [ rsAfterClassMembers , rsInProcHeader ] = [ rsAfterClassMembers ] ) or ( fRange * [ rsAfterClassMembers , rsAfterEqualOrColon , rsInTypeSpecification ] = [ rsInTypeSpecification ] ) or ( fRange * [ rsAfterClassMembers , rsAfterEqualOrColon , rsAfterEqual ] = [ rsAfterEqual ] ) )
        cfbtClassTypeBlock:
            result := ( ( fRange * [ rsAfterClassMembers , rsInProcHeader ] = [ rsAfterClassMembers ] ) or ( fRange * [ rsAfterClassMembers , rsAfterEqualOrColon , rsInTypeSpecification ] = [ rsInTypeSpecification ] ) or ( ( rsWasInProcHeader in fRange ) and ( FTokenState in [ tsAtBeginOfStatement , tsAfterDeprecated ] ) ) )
        cfbtUnitSection , cfbtProgram , cfbtProcedure:
            Result := ( fRange * [ rsInProcHeader ] = [ ] )
        cfbtUnit , cfbtNone:
            Result := ( fRange * [ rsInProcHeader , rsInProcName ] = [ rsInProcName ] )

function TSynPasSyn . IsHintModifier ( const AnUpperKey : string ) : Boolean:
    Result := IsHintModifier ( TopPascalCodeFoldBlockType ) and KeyCompU ( AnUpperKey )

function TSynPasSyn . IsHintModifier ( const AnUpperKey : string ; tfb : TPascalCodeFoldBlockType ) : Boolean:
    Result := IsHintModifier ( tfb ) and KeyCompU ( AnUpperKey )

function TSynPasSyn . DoHintModifier : TtkTokenKind:
    Result := tkModifier
    case TopPascalCodeFoldBlockType of:
        cfbtClass , cfbtClassSection:
            if ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader , rsAfterClassMembers ] = [ rsWasInProcHeader , rsAfterClassMembers ] ) and ( FRangeCompilerMode in [ pcmDelphi , pcmDelphiUnicode ] ) then:
                FRange := FRange + [ rsInProcHeader ]
        // virtual reintroduce overload can be after virtual
        cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock:
            if ( rsWasInProcHeader in fRange ) then:
                FOldRange := FOldRange - [ rsWasInProcHeader ]
                // there can be several hints, without semicolon between them
                FNextTokenState := tsAtBeginOfStatement

function TSynPasSyn . CouldBeAtStartOfTypeDef : Boolean:
    (*
  type TFoo = COULD_BE_HERE;
  type TFoo = type COULD_BE_HERE;
  var Foo:  COULD_BE_HERE;
  Const Foo: COULD_BE_HERE;
  class TBar FField: COULD_BE_HERE
*)
    // class-section for fields: TYPE
    Result := ( rsAfterEqualOrColon in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in cfbtVarConstTypeExt + [ cfbtClass , cfbtClassSection , cfbtRecord ] )

function TSynPasSyn . IsClassSection : Boolean:
    Result := ( fRange * [ rsInProcHeader , rsAfterEqualOrColon ] = [ ] ) and ( ( FTokenState in tsAnyAtBeginOfStatement + [ tsAfterClass ] ) or ( fRange * [ rsInClassHeader , rsInObjcProtocol , rsAfterIdentifierOrValue ] <> [ ] ) ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in [ cfbtClass , cfbtClassSection , cfbtRecord , cfbtClassConstBlock , cfbtClassTypeBlock ] )

function TSynPasSyn . IsClassSection ( const AnUpperKey : string ) : Boolean:
    Result := IsClassSection ( ) and KeyCompU ( AnUpperKey )

function TSynPasSyn . DoClassSection : TtkTokenKind:
    var
        tfb : TPascalCodeFoldBlockType
    Result := tkKey
    FNextTokenState := tsAtBeginOfStatement
    fRange := fRange - [ rsAfterClassMembers , rsInTypeSpecification ]
    tfb := CloseFolds ( TopPascalCodeFoldBlockType ( ) , [ cfbtClassConstBlock , cfbtClassTypeBlock ] )
    if ( tfb = cfbtClassSection ) then:
        EndPascalCodeFoldBlockLastLine
    StartPascalCodeFoldBlock ( cfbtClassSection )

function TSynPasSyn . IsProcModifier : Boolean:
    // inline, noinline, overload
    // ; [inline]
    Result := ( fRange * [ rsProperty , rsAfterEqualOrColon ] = [ ] ) and ( fRange * [ rsInProcHeader , rsWasInProcHeader ] <> [ ] ) and ( ( FTokenState in [ tsAtExpressionEnd , tsAtBeginOfStatement ] ) or ( rsWasInProcHeader in fRange ) ) and ( ( PasCodeFoldRange . BracketNestLevel = 0 ) or ( ( PasCodeFoldRange . BracketNestLevel = 1 ) and ( rsWasInProcHeader in fRange ) ) ) and ( TopPascalCodeFoldBlockType in ProcModifierAllowedNoVar ) and ( ( rsAfterClassMembers in fRange ) or not ( TopPascalCodeFoldBlockType ( ) in [ cfbtClass , cfbtClassSection ] ) )

function TSynPasSyn . IsVirtualityModifier : Boolean:
    // ; [virtual]
    Result := ( fRange * [ rsProperty , rsAfterEqualOrColon , rsAfterClassMembers ] = [ rsAfterClassMembers ] ) and ( fRange * [ rsInProcHeader , rsWasInProcHeader ] <> [ ] ) and ( ( FTokenState in [ tsAtExpressionEnd , tsAtBeginOfStatement ] ) or ( rsWasInProcHeader in fRange ) ) and ( ( PasCodeFoldRange . BracketNestLevel = 0 ) or ( ( PasCodeFoldRange . BracketNestLevel = 1 ) and ( rsWasInProcHeader in fRange ) ) ) and ( TopPascalCodeFoldBlockType in [ cfbtClass , cfbtClassSection ] )

function TSynPasSyn . IsVirtualityModifier ( const AnUpperKey : string ) : Boolean:
    Result := IsVirtualityModifier ( ) and KeyCompU ( AnUpperKey )

function TSynPasSyn . DoVirtualityModifier : TtkTokenKind:
    Result := tkModifier
    FRange := FRange + [ rsInProcHeader ]
    FNextTokenState := tsAtExpressionEnd

function TSynPasSyn . IsPropertyDefinitionKey : Boolean:
    Result := ( fRange * [ rsProperty , rsAtPropertyOrReadWrite , rsInGenericParams , rsAfterEqualOrColon ] = [ rsProperty ] ) and ( PasCodeFoldRange . SpecializeBracketNestLevel = 0 ) and ( PasCodeFoldRange . BracketNestLevel = 0 )

function TSynPasSyn . IsPropertyDefinitionKey ( const AnUpperKey : string ) : Boolean:
    Result := IsPropertyDefinitionKey ( ) and KeyCompU ( AnUpperKey )

function TSynPasSyn . DoPropertyDefinitionKey : TtkTokenKind:
    Result := tkKey
    fRange := fRange + [ rsAtPropertyOrReadWrite ] - [ rsInTypeSpecification , rsInPropertyNameOrIndex ]

procedure TSynPasSyn . DoProcFuncHeader ( AnInClassFolds : TPascalCodeFoldBlockTypes ):
    var
        InClass : Boolean
    PasCodeFoldRange . ResetBracketNestLevel
    // Reset in case of partial code
    CloseBeginEndBlocksBeforeProc
    if TopPascalCodeFoldBlockType in cfbtVarConstTypeLabelExt then:
        EndPascalCodeFoldBlockLastLine

    InClass := TopPascalCodeFoldBlockType in AnInClassFolds
    if ( ( rsImplementation in fRange ) and ( not InClass ) ) then:
        StartPascalCodeFoldBlock ( cfbtProcedure )

    if InClass then:
        fRange := fRange + [ rsAfterClassMembers ]
    fRange := fRange + [ rsInProcHeader ] - [ rsAfterEqual , rsInTypeSpecification , rsProperty , rsInPropertyNameOrIndex , rsInParamDeclaration , rsInGenericParams , rsInGenericConstraint ]
    PasCodeFoldRange . ResetSpecializeBracketNestLevel

procedure TSynPasSyn . DoCodeBlockStatement:
    (* RESERVED KEYWORD
 that always start a new statement (or combound statenment)
 => i.e. any current statement ends
 That is
 - any "begin", "end", "repeat", "until", "while", "for", "raise", "case", "if", "try", "except", "finally" statement/keyword
 - but  NOT: break, exit, continue // only reserved keywords
 - also NOT: anonymous proc // they can be mid statement
   TODO: maybe include anonymous proc
*)
    PasCodeFoldRange . BracketNestLevel := 0
    // Reset in case of partial code
    fRange := fRange - [ rsInRaise ]
    // TODO: maybe rsAtCaseLabel

function TSynPasSyn . AltFunc : TtkTokenKind:
    Result := tkIdentifier

function TSynPasSyn . IdentKind ( p : integer ) : TtkTokenKind:
    fToIdent := p
    FTokenHashKey := KeyHash
    if FTokenHashKey <= High ( fIdentFuncTable ) then:
        Result := fIdentFuncTable [ FTokenHashKey ] ( )
    else:
        Result := tkIdentifier

procedure TSynPasSyn . MakeMethodTables:
    var
        I : Char
    for I := #0 to #255 do:
        case I of:
            #0:
                fProcTable [ I ] := @ NullProc
            #10:
                fProcTable [ I ] := @ LFProc
            #13:
                fProcTable [ I ] := @ CRProc
            #1 .. #9 , #11 , #12 , #14 .. #32:
                fProcTable [ I ] := @ SpaceProc
            '#':
                fProcTable [ I ] := @ AsciiCharProc
            '$':
                fProcTable [ I ] := @ HexProc
            '%':
                fProcTable [ I ] := @ BinaryProc
            '&':
                fProcTable [ I ] := @ OctalProc
            #39:
                fProcTable [ I ] := @ StringProc
            '"':
                fProcTable [ I ] := @ DoubleQuoteProc
            '0' .. '9':
                fProcTable [ I ] := @ NumberProc
            'A' .. 'Z' , 'a' .. 'z' , '_':
                fProcTable [ I ] := @ IdentProc
            '^':
                fProcTable [ I ] := @ CaretProc
            '{':
                fProcTable [ I ] := @ BraceOpenProc
            '`':
                fProcTable [ I ] := @ BacktickProc
            '}' , '!' , '(' .. '/' , ':' .. '@' , '[' , ']' , '\' , '~':
                case I of:
                    ',':
                        fProcTable [ I ] := @ CommaProc
                    '(':
                        fProcTable [ I ] := @ RoundOpenProc
                    ')':
                        fProcTable [ I ] := @ RoundCloseProc
                    '[':
                        fProcTable [ I ] := @ SquareOpenProc
                    ']':
                        fProcTable [ I ] := @ SquareCloseProc
                    '=':
                        fProcTable [ I ] := @ EqualSignProc
                    '.':
                        fProcTable [ I ] := @ PointProc
                    ';':
                        fProcTable [ I ] := @ SemicolonProc
                    //mh 2000-10-08
                    '/':
                        fProcTable [ I ] := @ SlashProc
                    ':':
                        fProcTable [ I ] := @ ColonProc
                    '>':
                        fProcTable [ I ] := @ GreaterProc
                    '<':
                        fProcTable [ I ] := @ LowerProc
                    '@':
                        fProcTable [ I ] := @ AddressOpProc
                    else:
                        fProcTable [ I ] := @ SymbolProc
            else:
                fProcTable [ I ] := @ UnknownProc

constructor TSynPasSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FCaseLabelAttriMatchesElseOtherwise := True
    FStringKeywordMode := spsmDefault
    FExtendedKeywordsMode := False
    FProcNameIntfAttributeMode := [ pamDots ]
    FProcNameImplAttributeMode := [ pamDots , pamSupressGenParamAttr ]
    FSpecializeParamAttributeMode := tamIdentifierOnly
    FGenericConstraintAttributeMode := tamIdentifierOnly
    CreateDividerDrawConfig
    fD4syntax := true
    CreateAttribute ( attribAsm , TLazEditHighlighterAttributes , @ SYNS_AttrAssembler , SYNS_XML_AttrAssembler )
    CreateAttribute ( attribComment , TLazEditHighlighterAttributes_Eol , @ SYNS_AttrComment , SYNS_XML_AttrComment , [ lafPastEOL ] )
    FPasAttributes [ attribComment ] . Style := [ fsItalic ]
    FPasAttributes [ attribComment ] . Features := [ lafPastEOL ]
    CreateAttribute ( attribCommentAnsi , TLazEditHighlighterAttributesModifier_Eol , @ SYNS_AttrCommentAnsi , SYNS_XML_AttrCommentAnsi , [ lafPastEOL ] )
    FPasAttributesMod [ attribCommentAnsi ] . Features := [ lafPastEOL ]
    CreateAttribute ( attribCommentCurly , TLazEditHighlighterAttributesModifier_Eol , @ SYNS_AttrCommentCurly , SYNS_XML_AttrCommentCurly , [ lafPastEOL ] )
    FPasAttributesMod [ attribCommentCurly ] . Features := [ lafPastEOL ]
    CreateAttribute ( attribCommentSlash , TLazEditHighlighterAttributesModifier_Eol , @ SYNS_AttrCommentSlash , SYNS_XML_AttrCommentSlash , [ lafPastEOL ] )
    CreateAttribute ( attribIDEDirective , TLazEditHighlighterAttributesModifier_Eol , @ SYNS_AttrIDEDirective , SYNS_XML_AttrIDEDirective , [ lafPastEOL ] )
    FPasAttributesMod [ attribIDEDirective ] . Features := [ lafPastEOL ]
    CreateAttribute ( attribIdentifier , TLazEditHighlighterAttributes , @ SYNS_AttrIdentifier , SYNS_XML_AttrIdentifier )
    CreateAttribute ( attribKey , TLazEditHighlighterAttributes , @ SYNS_AttrReservedWord , SYNS_XML_AttrReservedWord )
    FPasAttributes [ attribKey ] . Style := [ fsBold ]
    CreateAttribute ( attribModifier , TLazEditHighlighterAttributes , @ SYNS_AttrModifier , SYNS_XML_AttrModifier )
    FPasAttributes [ attribModifier ] . Style := [ fsBold ]
    CreateAttribute ( attribNumber , TLazEditHighlighterAttributes , @ SYNS_AttrNumber , SYNS_XML_AttrNumber )
    CreateAttribute ( attribSpace , TLazEditHighlighterAttributes , @ SYNS_AttrSpace , SYNS_XML_AttrSpace )
    CreateAttribute ( attribString , TLazEditHighlighterAttributes_Eol , @ SYNS_AttrString , SYNS_XML_AttrString )
    CreateAttribute ( attribStringSingle , TLazEditHighlighterAttributesModifier_Eol , @ SYNS_AttrStringSingle , SYNS_XML_AttrStringSingle )
    CreateAttribute ( attribStringHash , TLazEditHighlighterAttributesModifier_Eol , @ SYNS_AttrStringHash , SYNS_XML_AttrStringHash )
    CreateAttribute ( attribStringCaret , TLazEditHighlighterAttributesModifier_Eol , @ SYNS_AttrStringCaret , SYNS_XML_AttrStringCaret )
    CreateAttribute ( attribStringBacktick , TLazEditHighlighterAttributesModifier_Eol , @ SYNS_AttrStringBacktick , SYNS_XML_AttrStringBacktick , [ lafPastEOL ] )
    FPasAttributesMod [ attribStringBacktick ] . Features := [ lafPastEOL ]

    CreateAttribute ( attribSymbol , TLazEditHighlighterAttributes , @ SYNS_AttrSymbol , SYNS_XML_AttrSymbol )
    CreateAttribute ( attribProcedureHeaderName , TLazEditHighlighterAttributesModifier , @ SYNS_AttrProcedureHeaderName , SYNS_XML_AttrProcedureHeaderName )

    CreateAttribute ( attribPropertyName , TLazEditHighlighterAttributesModifier , @ SYNS_AttrPropertyName , SYNS_XML_AttrPropertyName )
    CreateAttribute ( attribProcedureHeaderParam , TLazEditHighlighterAttributesModifier , @ SYNS_AttrProcedureHeaderParam , SYNS_XML_AttrProcedureHeaderParam )
    CreateAttribute ( attribProcedureHeaderResult , TLazEditHighlighterAttributesModifier , @ SYNS_AttrProcedureHeaderResult , SYNS_XML_AttrProcedureHeaderResult )
    CreateAttribute ( attribProcedureHeaderType , TLazEditHighlighterAttributesModifier , @ SYNS_AttrProcedureHeaderType , SYNS_XML_AttrProcedureHeaderType )
    CreateAttribute ( attribProcedureHeaderValue , TLazEditHighlighterAttributesModifier , @ SYNS_AttrProcedureHeaderValue , SYNS_XML_AttrProcedureHeaderValue )
    CreateAttribute ( attribDeclarationVarConstName , TLazEditHighlighterAttributesModifier , @ SYNS_AttrDeclarationVarConstName , SYNS_XML_AttrDeclarationVarConstName )
    CreateAttribute ( attribDeclarationTypeName , TLazEditHighlighterAttributesModifier , @ SYNS_AttrDeclarationTypeName , SYNS_XML_AttrDeclarationTypeName )
    CreateAttribute ( attribDeclarationType , TLazEditHighlighterAttributesModifier , @ SYNS_AttrDeclarationType , SYNS_XML_AttrDeclarationType )
    CreateAttribute ( attribDeclarationValue , TLazEditHighlighterAttributesModifier , @ SYNS_AttrDeclarationValue , SYNS_XML_AttrDeclarationValue )
    CreateAttribute ( attribSpecializeParam , TLazEditHighlighterAttributesModifier , @ SYNS_AttrSpecializeParam , SYNS_XML_AttrSpecializeParam )
    CreateAttribute ( attribGenericParam , TLazEditHighlighterAttributesModifier , @ SYNS_AttrGenericParam , SYNS_XML_AttrGenericParam )
    CreateAttribute ( attribGenericConstraint , TLazEditHighlighterAttributesModifier , @ SYNS_AttrGenericConstraint , SYNS_XML_AttrGenericConstraint )
    CreateAttribute ( attribGotoLabel , TLazEditHighlighterAttributes , @ SYNS_AttrGotoLabel , SYNS_XML_AttrGotoLabel )
    CreateAttribute ( attribStructMember , TLazEditHighlighterAttributesModifier , @ SYNS_AttrStructMember , SYNS_XML_AttrStructMember )

    CreateAttribute ( attribCaseLabel , TLazEditHighlighterAttributesModifier , @ SYNS_AttrCaseLabel , SYNS_XML_AttrCaseLabel )
    CreateAttribute ( attribDirective , TLazEditHighlighterAttributes_Eol , @ SYNS_AttrDirective , SYNS_XML_AttrDirective , [ lafPastEOL ] )
    FPasAttributes [ attribDirective ] . Style := [ fsItalic ]
    FPasAttributes [ attribDirective ] . Features := [ lafPastEOL ]

    CreateAttribute ( attribPasDocKeyWord , TLazEditHighlighterAttributesModifier , @ SYNS_AttrPasDocKey , SYNS_XML_AttrPasDocKey )
    FPasAttributesMod [ attribPasDocKeyWord ] . Clear
    CreateAttribute ( attribPasDocSymbol , TLazEditHighlighterAttributesModifier , @ SYNS_AttrPasDocSymbol , SYNS_XML_AttrPasDocSymbol )
    FPasAttributesMod [ attribPasDocSymbol ] . Clear
    CreateAttribute ( attribPasDocUnknown , TLazEditHighlighterAttributesModifier , @ SYNS_AttrPasDocUnknown , SYNS_XML_AttrPasDocUnknown )
    FPasAttributesMod [ attribPasDocUnknown ] . Clear
    FPasDocWordList := TStringList . Create

    FNestedBracketAttribs := TLazEditTextAttributeModifierCollection . Create ( Self )
    FNestedBracketAttribs . OnAttributeChange := @ DefHighlightChange

    CompilerMode := pcmDelphi
    SetAttributesOnChange ( @ DefHighlightChange )
    FPasAttributesMod [ attribPasDocKeyWord ] . AddChangeHandler ( @ PasDocAttrChanged )
    FPasAttributesMod [ attribPasDocSymbol ] . AddChangeHandler ( @ PasDocAttrChanged )
    FPasAttributesMod [ attribPasDocUnknown ] . AddChangeHandler ( @ PasDocAttrChanged )

    InitIdent
    MakeMethodTables
    fRange := [ ]
    fAsmStart := False
{ Create }

destructor TSynPasSyn . Destroy:
    var
        i , j : Integer
    DestroyDividerDrawConfig
    FreeAndNil ( FPasDocWordList )
    CustomTokenCount := 0
    for i := 0 to 255 do:
        for j := 0 to length ( FCustomTokenInfo [ i ] . Lists ) - 1 do:
            FreeAndNil ( FCustomTokenInfo [ i ] . Lists [ j ] . List )
    FNestedBracketAttribs . Free
    inherited Destroy

procedure TSynPasSyn . InitForScanningLine:
    //DebugLn(['TSynPasSyn.SetLine START LineNumber=',LineNumber,' Line="',NewValue,'"']);
    if FNeedCustomTokenBuild then:
        RebuildCustomTokenInfo

    fLineLen := length ( CurrentLineText )
    FRequiredStatesAtLastLineInit := FRequiredStates
    Run := 0
    FIsInSlash := False
    FLastTokenTypeDeclExtraAttrib := eaNone
    Inherited InitForScanningLine
    PasCodeFoldRange . LastLineCodeFoldLevelFix := 0
    PasCodeFoldRange . PasFoldFixLevel := 0
    FStartCodeFoldBlockLevel := PasCodeFoldRange . MinimumNestFoldBlockLevel
    FPasStartLevel := PasCodeFoldRange . MinimumCodeFoldBlockLevel
    FSynPasRangeInfo . MinLevelIfDef := FSynPasRangeInfo . EndLevelIfDef
    FSynPasRangeInfo . MinLevelRegion := FSynPasRangeInfo . EndLevelRegion
    FAtLineStart := True
    FAtSlashStart := False
    FHadSlashLastLine := rsSlash in fRange
    FInString := False
    FCustomCommentTokenMarkup := nil
    if not IsCollectingNodeInfo then:
        Next

procedure TSynPasSyn . AddressOpProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] = '@' then:
        inc ( Run )

procedure TSynPasSyn . AsciiCharProc:
    fTokenID := tkString
    if reStringHash in FRequiredStates then:
        FCustomCommentTokenMarkup := FPasAttributesMod [ attribStringHash ]
    inc ( Run )
    case LinePtr [ Run ] of:
        '%':
            inc ( Run )
            if ( LinePtr [ Run ] in [ '0' .. '1' ] ) then:
                while ( LinePtr [ Run ] in [ '0' .. '1' ] ) do:
                    inc ( Run )
            else:
                fTokenID := tkSymbol
        '&':
            inc ( Run )
            if ( LinePtr [ Run ] in [ '0' .. '7' ] ) then:
                while ( LinePtr [ Run ] in [ '0' .. '7' ] ) do:
                    inc ( Run )
            else:
                fTokenID := tkSymbol
        '$':
            inc ( Run )
            if ( IsIntegerChar [ LinePtr [ Run ] ] ) then:
                while ( IsIntegerChar [ LinePtr [ Run ] ] ) do:
                    inc ( Run )
            else:
                fTokenID := tkSymbol
        '0' .. '9':
            while ( LinePtr [ Run ] in [ '0' .. '9' ] ) do:
                inc ( Run )
        else:
            fTokenID := tkSymbol

function TSynPasSyn . CheckPasDoc ( APeekOnly : Boolean ) : boolean:
    var
        p , r : LongInt
        s : string
    Result := False
    if IsScanning or IsInNextToEOL then:
        exit
    r := Run
    inc ( Run )
    // the @

    if LinePtr [ Run ] in [ '(' , ')' , '-' ] then:
        inc ( Run )
        Result := FPasAttributesMod [ attribPasDocSymbol ] . IsEnabled
        FIsPasDocSym := Result and not APeekOnly
        if APeekOnly then:
            Run := r
        exit

    p := Run
    while LinePtr [ Run ] in [ 'A' .. 'Z' , 'a' .. 'z' ] do:
        inc ( Run )
    if p = Run then:
        Run := r
        exit

    SetLength ( s {%H-} , Run - p )
    move ( LinePtr [ p ] , s [ 1 ] , Run - p )
    if FPasDocWordList . IndexOf ( LowerCase ( s ) ) >= 0 then:
        Result := FPasAttributesMod [ attribPasDocKeyWord ] . IsEnabled
        FIsPasDocKey := Result and not APeekOnly
    else:
        Result := FPasAttributesMod [ attribPasDocUnknown ] . IsEnabled
        FIsPasUnknown := Result and not APeekOnly
    if APeekOnly or not Result then:
        Run := r

procedure TSynPasSyn . BorProc:
    var
        p : LongInt
        IsInWord , WasInWord , ct : Boolean
    if reCommentCurly in FRequiredStates then:
        FCustomCommentTokenMarkup := FPasAttributesMod [ attribCommentCurly ]
    fTokenID := tkComment
    if rsIDEDirective in fRange then:
        fTokenID := tkIDEDirective
    Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )

    if ( not ( IsInNextToEOL or IsScanning ) ) and not ( rsIDEDirective in fRange ) then:
        if FUsePasDoc and ( LinePtr [ Run ] = '@' ) then:
            if CheckPasDoc then:
                exit
        if ( IsLetterChar [ LinePtr [ Run ] ] ) and ( ( Run = 0 ) or not ( ( IsLetterChar [ LinePtr [ Run - 1 ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run - 1 ] ] ) ) ) then:
            if GetCustomTokenAndNext ( tkBorComment , FCustomTokenMarkup ) then:
                exit

    IsInWord := False
    WasInWord := ( IsInNextToEOL or IsScanning ) or ( rsIDEDirective in fRange )
    // don't run checks
    p := Run
    repeat:
        case LinePtr [ p ] of:
            #0 , #10 , #13:
                break
            '}':
                Run := p
                if ( Run <> fTokenPos ) and ( reCommentSubTokens in FRequiredStates ) then:
                    exit
                if ( not ( IsInNextToEOL or IsScanning ) ) and not ( rsIDEDirective in fRange ) then:
                    ct := GetCustomSymbolToken ( tkAnsiComment , 1 , FCustomTokenMarkup , Run <> fTokenPos )
                    if ct and ( Run <> fTokenPos ) then:
                        exit
                FTokenExtraKind := tkeBorCommentClose
                if TopPascalCodeFoldBlockType = cfbtNestedComment then:
                    Run := p
                    EndPascalCodeFoldBlock
                    p := Run
                    if ( FCustomTokenMarkup <> nil ) or ( reCommentSubTokens in FRequiredStates ) then:
                        inc ( Run )
                        exit
                else:
                    fRange := fRange - [ rsBor , rsIDEDirective ]
                    Inc ( p )
                    Exclude ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                    if TopPascalCodeFoldBlockType = cfbtBorCommand then:
                        EndPascalCodeFoldBlock
                    break
            '{':
                if HasRangeCompilerModeswitch ( pcsNestedComments ) then:
                    Run := p
                    if ( Run <> fTokenPos ) and ( reCommentSubTokens in FRequiredStates ) then:
                        exit
                    if ( not ( IsInNextToEOL or IsScanning ) ) and not ( rsIDEDirective in fRange ) then:
                        ct := GetCustomSymbolToken ( tkAnsiComment , 1 , FCustomTokenMarkup , Run <> fTokenPos )
                        if ct and ( Run <> fTokenPos ) then:
                            exit
                    fStringLen := 1
                    if StartPascalCodeFoldBlock ( cfbtNestedComment ) then:
                        FTokenExtraKind := tkeBorCommentOpen
                    p := Run
                    if ( reCommentSubTokens in FRequiredStates ) or ( FCustomTokenMarkup <> nil ) then:
                        inc ( Run )
                        exit
            '@':
                if LinePtr [ p + 1 ] = '@' then:
                    inc ( p )
                else if FUsePasDoc and not ( rsIDEDirective in fRange ) then:
                    Run := p
                    if CheckPasDoc ( True ) then:
                        exit
                    inc ( p )
            otherwise:
                if ( not WasInWord ) and IsLetterChar [ LinePtr [ p ] ] then:
                    Run := p
                    if GetCustomTokenAndNext ( tkBorComment , FCustomTokenMarkup , True ) then:
                        exit
        Inc ( p )

        if ( not ( IsInNextToEOL or IsScanning ) ) and not ( rsIDEDirective in fRange ) then:
            WasInWord := IsInWord
            IsInWord := ( IsLetterChar [ LinePtr [ p ] ] or IsUnderScoreOrNumberChar [ LinePtr [ p ] ] )
    until ( p >= fLineLen )
    Run := p

procedure TSynPasSyn . DirectiveProc:
    procedure ApplyModeSwitch ( ASwitch : TPascalCompilerModeSwitch ):
        if ASwitch in FModeSwitchesLocked then:
            exit
        // skip space
        while ( LinePtr [ Run ] in [ ' ' , #9 , #10 , #13 ] ) do:
            inc ( Run )
        if ( LinePtr [ Run ] in [ '+' , '}' ] ) or ( ( LinePtr [ Run ] in [ 'o' , 'O' ] ) and ( LinePtr [ Run + 1 ] in [ 'n' , 'N' ] ) and ( LinePtr [ Run + 2 ] in [ #0 , #9 , #10 , #13 , ' ' , '}' ] ) ) then:
            FRangeModeSwitches := FRangeModeSwitches + [ ASwitch ]
        else if ( LinePtr [ Run ] = '-' ) or ( ( LinePtr [ Run ] in [ 'o' , 'O' ] ) and ( LinePtr [ Run + 1 ] in [ 'f' , 'F' ] ) and ( LinePtr [ Run + 2 ] in [ 'f' , 'F' ] ) and ( LinePtr [ Run + 3 ] in [ #0 , #9 , #10 , #13 , ' ' , '}' ] ) ) then:
            FRangeModeSwitches := FRangeModeSwitches - [ ASwitch ]
    fTokenID := tkDirective
    Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
    // BorProc will clear this, if it reaches the end

    if ( not ( rsModeByDirectiveLocked in fRange ) ) and TextComp ( 'modeswitch' ) then:
        // modeswitch directive
        inc ( Run , 10 )
        // skip space
        while ( LinePtr [ Run ] in [ ' ' , #9 , #10 , #13 ] ) do:
            inc ( Run )
        if TextComp ( 'nestedcomments' ) then:
            inc ( Run , 14 )
            ApplyModeSwitch ( pcsNestedComments )
        else if TextComp ( 'typehelpers' ) then:
            inc ( Run , 11 )
            ApplyModeSwitch ( pcsTypeHelpers )
        else if TextComp ( 'objectivec1' ) then:
            inc ( Run , 11 )
            ApplyModeSwitch ( pcsObjectiveC1 )
        else if TextComp ( 'objectivec2' ) then:
            inc ( Run , 11 )
            ApplyModeSwitch ( pcsObjectiveC2 )
        else if TextComp ( 'functionreferences' ) then:
            inc ( Run , 18 )
            ApplyModeSwitch ( pcsFunctionReferences )
        else if TextComp ( 'anonymousfunctions' ) then:
            inc ( Run , 18 )
            ApplyModeSwitch ( pcsAnonymousFunctions )
    if ( fRange * [ rsModeByDirectiveSet , rsModeByDirectiveLocked ] = [ ] ) and ( not FCompilerModeLocked ) and TextComp ( 'mode' ) then:
        Include ( fRange , rsModeByDirectiveSet )
        // $mode directive
        inc ( Run , 4 )
        // skip space
        while ( LinePtr [ Run ] in [ ' ' , #9 , #10 , #13 ] ) do:
            inc ( Run )
        if TextComp ( 'objfpc' ) then:
            FRangeCompilerMode := pcmObjFPC
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else if TextComp ( 'delphiunicode' ) then:
            FRangeCompilerMode := pcmDelphiUnicode
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else if TextComp ( 'delphi' ) then:
            FRangeCompilerMode := pcmDelphi
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else if TextComp ( 'fpc' ) or TextComp ( 'default' ) then:
            FRangeCompilerMode := pcmFPC
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else if TextComp ( 'gpc' ) then:
            FRangeCompilerMode := pcmGPC
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else if TextComp ( 'tp' ) then:
            FRangeCompilerMode := pcmTP
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else if TextComp ( 'macpas' ) then:
            FRangeCompilerMode := pcmMacPas
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else if TextComp ( 'iso' ) then:
            FRangeCompilerMode := pcmIso
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else if ( TextComp ( 'extendedpascal' ) ) then:
            FRangeCompilerMode := pcmExtPas
            FRangeModeSwitches := SwitchesForMode ( FRangeCompilerMode )
        else:
            FRangeCompilerMode := pcmUnknown
        // don't reset switches
    repeat:
        case LinePtr [ Run ] of:
            #0 , #10 , #13:
                break
            '}':
                if TopPascalCodeFoldBlockType = cfbtNestedComment then:
                    EndPascalCodeFoldBlock
                else:
                    if ( reCommentSubTokens in FRequiredStates ) and ( fTokenPos <> Run ) then:
                        exit
                    Exclude ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                    fRange := fRange - [ rsDirective ]
                    Inc ( Run )
                    FTokenExtraKind := tkeDirectiveCommentClose
                    break
            '{':
                if pcsNestedComments in FRangeModeSwitches then:
                    fStringLen := 1
                    StartPascalCodeFoldBlock ( cfbtNestedComment )
        Inc ( Run )
    until ( Run >= fLineLen )
    //DebugLn(['TSynPasSyn.DirectiveProc Run=',Run,' fTokenPos=',fTokenPos,' CurrentLineText=',CurrentLineText,' Token=',GetToken]);

procedure TSynPasSyn . BraceOpenProc:
    function ScanRegion : Boolean:
        var
            Txt : String
            Idx , NestBrace , i , l : Integer
            InString : Boolean
        Result := False
        Txt := copy ( LinePtr , Run , length ( LinePtr ) )
        Idx := LineIndex
        InString := False
        NestBrace := 0
        while true do:
            i := 1
            l := length ( Txt )
            while i <= l do:
                case Txt [ i ] of:
                    '{':
                        inc ( NestBrace )
                    '}':
                        if NestBrace = 0 then:
                            exit
                        else:
                            dec ( NestBrace )
                    '''':
                        if ( i + 1 <= l ) and ( Txt [ i + 1 ] = '''' ) then:
                            inc ( i )
                        else:
                            InString := not InString
                    '-' , '/':
                        If ( not InString ) and ( i + 4 <= l ) and ( ( i = 1 ) or ( Txt [ i - 1 ] in [ ' ' , #9 , #10 , #13 ] ) ) and ( KeyCompEx ( @ Txt [ i + 1 ] , PChar ( 'fold' ) , 4 ) ) and ( ( i + 4 = l ) or ( Txt [ i + 5 ] in [ ' ' , #9 , #10 , #13 , '}' ] ) ) then:
                            exit ( True )
                inc ( i )
            inc ( Idx )
            if Idx < CurrentLines . Count then:
                Txt := CurrentLines [ Idx ]
            else:
                break

    procedure StartDirectiveFoldBlock ( ABlockType : TPascalCodeFoldBlockType ); inline:
        dec ( Run )
        inc ( fStringLen )
        // include $
        StartCustomCodeFoldBlock ( ABlockType )
        inc ( Run )

    procedure EndDirectiveFoldBlock ( ABlockType : TPascalCodeFoldBlockType ); inline:
        dec ( Run )
        inc ( fStringLen )
        // include $
        EndCustomCodeFoldBlock ( ABlockType )
        inc ( Run )

    procedure EndStartDirectiveFoldBlock ( ABlockType : TPascalCodeFoldBlockType ); inline:
        dec ( Run )
        inc ( fStringLen )
        // include $
        EndCustomCodeFoldBlock ( ABlockType )
        StartCustomCodeFoldBlock ( ABlockType )
        inc ( Run )

    var
        nd : PLazEditFoldNodeInfo
    Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
    // BorProc/DirectiveProc; will clear this, if it reaches the end
    if ( Run < fLineLen - 1 ) and ( LinePtr [ Run + 1 ] = '$' ) then:
        // compiler directive
        fRange := fRange + [ rsDirective ]
        FTokenExtraKind := tkeDirectiveCommentOpen
        inc ( Run , 2 )
        fToIdent := Run
        KeyHash
        if ( LinePtr [ Run ] in [ 'i' , 'I' ] ) and ( KeyCompU ( 'IF' ) or KeyCompU ( 'IFC' ) or KeyCompU ( 'IFDEF' ) or KeyCompU ( 'IFNDEF' ) or KeyCompU ( 'IFOPT' ) ) then:
            StartDirectiveFoldBlock ( cfbtIfDef )
        else if ( ( LinePtr [ Run ] in [ 'e' , 'E' ] ) and ( KeyCompU ( 'ENDIF' ) or KeyCompU ( 'ENDC' ) ) ) or KeyCompU ( 'IFEND' ) then:
            EndDirectiveFoldBlock ( cfbtIfDef )
        else if ( LinePtr [ Run ] in [ 'e' , 'E' ] ) and ( KeyCompU ( 'ELSE' ) or KeyCompU ( 'ELSEC' ) or KeyCompU ( 'ELSEIF' ) or KeyCompU ( 'ELIFC' ) ) then:
            EndStartDirectiveFoldBlock ( cfbtIfDef )
        else if KeyCompU ( 'REGION' ) then:
            StartDirectiveFoldBlock ( cfbtRegion )
            if IsCollectingNodeInfo then:
                // Scan ahead
                if ScanRegion then:
                    nd := CollectingNodeInfoList . LastItemPointer
                    if nd <> nil then:
                        nd ^ . FoldAction := nd ^ . FoldAction + [ sfaDefaultCollapsed ]
        else if KeyCompU ( 'ENDREGION' ) then:
            EndDirectiveFoldBlock ( cfbtRegion )
        if ( reCommentSubTokens in FRequiredStates ) then:
            exit
        DirectiveProc
    else:
        // curly bracket open -> borland comment
        fStringLen := 1
        // length of "{"
        inc ( Run )
        FTokenExtraKind := tkeBorCommentOpen
        if ( Run < fLineLen ) and ( LinePtr [ Run ] = '%' ) then:
            fRange := fRange + [ rsIDEDirective ]
            // IDE directive {%xxx } rsIDEDirective
            inc ( Run )
            fToIdent := Run
            KeyHash
            if KeyCompU ( 'REGION' ) then:
                StartDirectiveFoldBlock ( cfbtRegion )
                if IsCollectingNodeInfo then:
                    // Scan ahead
                    if ScanRegion then:
                        nd := CollectingNodeInfoList . LastItemPointer
                        if nd <> nil then:
                            nd ^ . FoldAction := nd ^ . FoldAction + [ sfaDefaultCollapsed ]
            else if KeyCompU ( 'ENDREGION' ) then:
                EndDirectiveFoldBlock ( cfbtRegion )
            else:
                dec ( Run , 2 )
                StartPascalCodeFoldBlock ( cfbtBorCommand )
                inc ( Run )
        else:
            fTokenID := tkComment
            fRange := fRange + [ rsBor ]
            dec ( Run )
            StartPascalCodeFoldBlock ( cfbtBorCommand )

            if reCommentCurly in FRequiredStates then:
                FCustomCommentTokenMarkup := FPasAttributesMod [ attribCommentCurly ]

            if not ( IsInNextToEOL or IsScanning ) then:
                GetCustomSymbolToken ( tkBorComment , 1 , FCustomTokenMarkup )

                inc ( Run )
                if ( FCustomTokenMarkup <> nil ) or ( reCommentSubTokens in FRequiredStates ) then:
                    exit
                if FUsePasDoc and ( LinePtr [ Run ] = '@' ) and CheckPasDoc ( True ) then:
                    exit
                if ( IsLetterChar [ LinePtr [ Run ] ] ) and GetCustomTokenAndNext ( tkBorComment , FCustomTokenMarkup , True ) then:
                    exit
            else:
                inc ( Run )
        if ( reCommentSubTokens in FRequiredStates ) then:
            exit
        BorProc

procedure TSynPasSyn . BacktickProc:
    FTokenID := tkString
    FNextTokenState := tsInMultiLineStingTick
    FLastTokenState := tsInMultiLineStingTick
    if reStringBacktick in FRequiredStates then:
        FCustomCommentTokenMarkup := FPasAttributesMod [ attribStringBacktick ]

    if not ( IsInNextToEOL or IsScanning ) and GetCustomSymbolToken ( tkString , 1 , FCustomTokenMarkup ) then:
        Inc ( Run )
        Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
        exit
    Inc ( Run )

    BacktickContinueProc

procedure TSynPasSyn . BacktickContinueProc:
    var
        IsInWord , WasInWord , ct : Boolean
    fTokenID := tkString
    if reStringBacktick in FRequiredStates then:
        FCustomCommentTokenMarkup := FPasAttributesMod [ attribStringBacktick ]

    if not ( IsInNextToEOL or IsScanning ) and ( Run = fTokenPos ) then:
        if ( IsLetterChar [ LinePtr [ Run ] ] ) and ( ( Run = 0 ) or not ( ( IsLetterChar [ LinePtr [ Run - 1 ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run - 1 ] ] ) ) ) then:
            if GetCustomTokenAndNext ( tkString , FCustomTokenMarkup ) then:
                Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                exit

    IsInWord := False
    WasInWord := ( IsInNextToEOL or IsScanning )
    // don't run checks
    {, #10, #13}
    while ( not ( LinePtr [ Run ] in [ #0 ] ) ) do:
        if LinePtr [ Run ] = '`' then:
            if ( LinePtr [ Run + 1 ] = '`' ) then:
                // escaped
                if ( not ( IsInNextToEOL or IsScanning ) ) and GetCustomSymbolToken ( tkString , 2 , FCustomTokenMarkup , Run <> fTokenPos ) then:
                    if ( Run = fTokenPos ) then:
                        inc ( Run , 2 )
                    Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                    exit
                Inc ( Run )
            else:
                // string end
                if not ( IsInNextToEOL or IsScanning ) then:
                    ct := GetCustomSymbolToken ( tkString , 1 , FCustomTokenMarkup , Run <> fTokenPos )
                    if ct and ( Run <> fTokenPos ) then:
                        Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                        exit
                Inc ( Run )
                FNextTokenState := tsNone
                FTokenState := tsNone

                // modifiers like "alias" take a string as argument
                if ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
                    if ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsInProcHeader ] ) and ( TopPascalCodeFoldBlockType in ProcModifierAllowed ) then:
                        FRange := FRange + [ rsInProcHeader ]
                    FOldRange := FOldRange - [ rsInObjcProtocol ]

                exit
        else if ( not WasInWord ) and IsLetterChar [ LinePtr [ Run ] ] then:
            if GetCustomTokenAndNext ( tkString , FCustomTokenMarkup , True ) then:
                Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                exit

        Inc ( Run )

        if not ( IsInNextToEOL or IsScanning ) then:
            WasInWord := IsInWord
            IsInWord := ( IsLetterChar [ LinePtr [ Run ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run ] ] )

procedure TSynPasSyn . ColonProc:
    var
        tfb : TPascalCodeFoldBlockType
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] = '=' then:
        inc ( Run )
        // ":="
        FNextAtExprStart := True
    else:
        fRange := fRange - [ rsAtCaseLabel ]

        if ( rsInGenericParams in fRange ) and ( PasCodeFoldRange . SpecializeBracketNestLevel = 0 ) then:
            FTokenExtraKind := tkeGenParamColon
            fRange := fRange + [ rsInGenericConstraint ]
            exit

        tfb := TopPascalCodeFoldBlockType
        if ( tfb in [ cfbtCase , cfbtExcept ] ) and TopFoldIsExpression then:
            // case-label or "on E: Exception do" in a statement expression
            FNextAtExprStart := True
            fRange := fRange - [ rsInProcName ]
            exit
        if ( not ( tfb in PascalStatementBlocks + [ cfbtUnit , cfbtUses ] ) ) or ( fRange * [ rsInProcHeader , rsProperty ] <> [ ] ) then:
            fRange := fRange + [ rsAfterEqualOrColon ]
        if ( tfb in cfbtVarConstTypeExtOrClass + cfbtAnyProcedureContext ) then:
            fRange := fRange + [ rsInTypeSpecification ]

        // modifiers "alias: 'foo';"
        if ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            if ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsInProcHeader ] ) and ( tfb in ProcModifierAllowed ) then:
                FRange := FRange + [ rsInProcHeader ]
            else if tfb in [ cfbtConstBlock , cfbtLocalConstBlock , cfbtClassConstBlock ] then:
                fRange := fRange + [ rsInTypedConst ]
            else if tfb in PascalStatementBlocks then:
                // goto label
                FNextTokenState := tsAtBeginOfStatement

        fRange := fRange - [ rsInProcName ]

procedure TSynPasSyn . GreaterProc:
    fTokenID := tkSymbol
    inc ( Run )

    if PasCodeFoldRange . SpecializeBracketNestLevel > 0 then:
        FTokenExtraKind := tkeSpecParamClose
        PasCodeFoldRange . DecSpecializeBracketNestLevel

        FOldRange := FOldRange - [ rsInProcName ]
        if not ( rsInTypeSpecification in fRange ) then:
            DoAfterOperator
        exit

    if rsInGenericParams in fRange then:
        FTokenExtraKind := tkeGenParamClose
        fRange := fRange - [ rsInGenericParams , rsInGenericConstraint ]
        //if (PasCodeFoldRange.BracketNestLevel = 0) and
        //   (fRange * [rsInProcHeader, rsInTypeSpecification] = [rsInProcHeader])
        //then
        //  FTokenState := tsAfterProcName;

    if LinePtr [ Run ] = '=' then:
        inc ( Run )
        // generic TFoo<..>= // no space between > and =
        if TopPascalCodeFoldBlockType in cfbtAnyTypeBlock then:
            fRange := fRange + [ rsAfterEqual , rsAfterEqualOrColon , rsInTypeSpecification ]
            exit

    FOldRange := FOldRange - [ rsInProcName ]
    if not ( rsInTypeSpecification in fRange ) then:
        DoAfterOperator

procedure TSynPasSyn . CRProc:
    fTokenID := tkSpace
    inc ( Run )
    if LinePtr [ Run ] = #10 then:
        inc ( Run )

procedure TSynPasSyn . IdentProc:
    fTokenID := IdentKind ( Run )
    inc ( Run , fStringLen )
    while Identifiers [ LinePtr [ Run ] ] do:
        inc ( Run )

procedure TSynPasSyn . HexProc:
    inc ( Run )
    if ( IsIntegerChar [ LinePtr [ Run ] ] ) then:
        fTokenID := tkNumber
        while ( IsIntegerChar [ LinePtr [ Run ] ] ) do:
            inc ( Run )
    else:
        fTokenID := tkSymbol

procedure TSynPasSyn . BinaryProc:
    inc ( Run )
    if LinePtr [ Run ] in [ '0' .. '1' ] then:
        fTokenID := tkNumber
        while LinePtr [ Run ] in [ '0' .. '1' ] do:
            inc ( Run )
    else:
        fTokenID := tkSymbol

procedure TSynPasSyn . OctalProc:
    inc ( Run )
    if LinePtr [ Run ] in [ '0' .. '7' ] then:
        fTokenID := tkNumber
        while LinePtr [ Run ] in [ '0' .. '7' ] do:
            inc ( Run )
    else if LinePtr [ Run ] in [ 'A' .. 'Z' , 'a' .. 'z' , '_' ] then:
        fTokenID := tkIdentifier
        while Identifiers [ LinePtr [ Run ] ] do:
            inc ( Run )
    else:
        fTokenID := tkSymbol

procedure TSynPasSyn . LFProc:
    fTokenID := tkSpace
    inc ( Run )

procedure TSynPasSyn . LowerProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] in [ '=' , '>' ] then:
        inc ( Run )
    // if the below is true, the above should always have been false, i.e. the "else" is not functional
    (* - procedure foo<A>.bar<B>() => After procname must be generic param, either for class or proc
     - var foo: specialize gen<A> => in the type-declaration part of any var/type/const this must be a specialize
  *)

    else if ( fRange * [ rsInGenericParams , rsInClassHeader , rsInTypeSpecification ] <> [ ] ) or ( FTokenState in [ tsAfterSpecializeName ] ) then:
        FTokenExtraKind := tkeSpecParamOpen
        PasCodeFoldRange . IncSpecializeBracketNestLevel
        FOldRange := FOldRange - [ rsInProcName ]
        exit

    if ( fRange * [ rsInProcName ] <> [ ] ) or ( ( TopPascalCodeFoldBlockType in cfbtAnyTypeBlock ) and ( fRange * [ rsInTypeSpecification , rsAfterEqual ] = [ ] ) ) then:
        FTokenExtraKind := tkeGenParamOpen
        include ( fRange , rsInGenericParams )
        FOldRange := FOldRange - [ rsInProcName ]
        exit

    DoAfterOperator
    FOldRange := FOldRange - [ rsAtPropertyOrReadWrite , rsInProcName ]

procedure TSynPasSyn . CaretProc:
    var
        t : TPascalCodeFoldBlockType
    inc ( Run )
    fTokenID := tkSymbol

    t := TopPascalCodeFoldBlockType
    //cfbtClass, cfbtClassSection,
    if ( ( t in PascalStatementBlocks - [ cfbtAsm ] ) or ( ( t in [ cfbtVarBlock , cfbtLocalVarBlock , cfbtConstBlock , cfbtLocalConstBlock , cfbtClassConstBlock ] ) and ( rsAfterEqual in fRange ) ) or ( ( t in [ cfbtProcedure , cfbtAnonymousProcedure ] + cfbtAnyTypeBlock ) and ( PasCodeFoldRange . BracketNestLevel > 0 ) and ( fRange * [ rsInProcHeader , rsAfterEqual ] = [ rsInProcHeader , rsAfterEqual ] ) ) ) and not ( rsAfterIdentifierOrValue in fRange ) then:
        if Run < fLineLen then:
            if ( Run + 1 < fLineLen ) and ( LinePtr [ Run ] = '{' ) and ( LinePtr [ Run + 1 ] = '$' ) then:
                // "{$" directive takes precedence
                fTokenID := tkSymbol
                exit
            inc ( Run )
        if reStringCaret in FRequiredStates then:
            FCustomCommentTokenMarkup := FPasAttributesMod [ attribStringCaret ]
        fTokenID := tkString
    else:
        fRange := fRange + [ rsAfterIdentifierOrValue ]
        FOldRange := FOldRange - [ rsAfterIdentifierOrValue ]

procedure TSynPasSyn . NullProc:
    if ( Run = 0 ) and ( rsSlash in fRange ) then:
        fRange := fRange - [ rsSlash ]
        if TopPascalCodeFoldBlockType = cfbtSlashComment then:
            EndPascalCodeFoldBlockLastLine
    fTokenID := tkNull
    if Run < fLineLen then:
        inc ( Run )

procedure TSynPasSyn . NumberProc:
    inc ( Run )
    fTokenID := tkNumber
    if Run < fLineLen then:
        while ( IsNumberChar [ LinePtr [ Run ] ] ) do:
            inc ( Run )
        if ( LinePtr [ Run ] = '.' ) and not ( LinePtr [ Run + 1 ] = '.' ) then:
            inc ( Run )
            while ( IsNumberChar [ LinePtr [ Run ] ] ) do:
                inc ( Run )
        if ( LinePtr [ Run ] = 'e' ) or ( LinePtr [ Run ] = 'E' ) then:
            inc ( Run )
            if ( LinePtr [ Run ] = '+' ) or ( LinePtr [ Run ] = '-' ) then:
                inc ( Run )
            while ( IsNumberChar [ LinePtr [ Run ] ] ) do:
                inc ( Run )

procedure TSynPasSyn . PointProc:
    fTokenID := tkSymbol
    inc ( Run )
    if LinePtr [ Run ] in [ '.' , ')' ] then:
        inc ( Run )
    else if fRange * [ rsProperty , rsAfterClassMembers ] <> [ ] then:
        // Also happens for result-type of functions (if they have a dot)
        fRange := fRange + [ rsAtPropertyOrReadWrite ]
        FOldRange := FOldRange - [ rsAtPropertyOrReadWrite ]
    if ( rsInProcName in fRange ) then:
        FOldRange := FOldRange - [ rsInProcName ]
        if ( fRange * [ rsInProcHeader , rsInGenericParams ] = [ rsInProcHeader ] ) then:
            FTokenExtraKind := tkeProcNameDot
    else if rsInRaise in fRange then:
        FNextTokenState := tsAfterRaise
    else if ( rtsAfterDot in FRequiredStates ) and ( TopPascalCodeFoldBlockType in PascalStatementBlocks ) then:
        FNextTokenState := tsAfterDot
    else if FTokenState in [ tsAfterExternal , tsAfterExternalName ] then:
        FNextTokenState := FTokenState

procedure TSynPasSyn . AnsiProc:
    var
        IsInWord , WasInWord , ct : Boolean
    fTokenID := tkComment
    Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
    if reCommentAnsi in FRequiredStates then:
        FCustomCommentTokenMarkup := FPasAttributesMod [ attribCommentAnsi ]

    if ( not ( IsInNextToEOL or IsScanning ) ) then:
        if FUsePasDoc and ( LinePtr [ Run ] = '@' ) then:
            if CheckPasDoc then:
                exit
        if ( IsLetterChar [ LinePtr [ Run ] ] ) and ( ( Run = 0 ) or not ( ( IsLetterChar [ LinePtr [ Run - 1 ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run - 1 ] ] ) ) ) then:
            if GetCustomTokenAndNext ( tkAnsiComment , FCustomTokenMarkup ) then:
                exit

    IsInWord := False
    WasInWord := ( IsInNextToEOL or IsScanning )
    // don't run checks
    repeat:
        if LinePtr [ Run ] = #0 then:
            break
        else if ( LinePtr [ Run ] = '*' ) and ( LinePtr [ Run + 1 ] = ')' ) then:
            if ( Run <> fTokenPos ) and ( reCommentSubTokens in FRequiredStates ) then:
                exit
            if not ( IsInNextToEOL or IsScanning ) then:
                ct := GetCustomSymbolToken ( tkAnsiComment , 2 , FCustomTokenMarkup , Run <> fTokenPos )
                if ct and ( Run <> fTokenPos ) then:
                    exit
            Inc ( Run , 2 )
            FTokenExtraKind := tkeAnsiCommentClose
            if TopPascalCodeFoldBlockType = cfbtNestedComment then:
                EndPascalCodeFoldBlock
                if ( FCustomTokenMarkup <> nil ) or ( reCommentSubTokens in FRequiredStates ) then:
                    exit
            else:
                fRange := fRange - [ rsAnsi ]
                Exclude ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                if TopPascalCodeFoldBlockType = cfbtAnsiComment then:
                    EndPascalCodeFoldBlock
                break
        else if HasRangeCompilerModeswitch ( pcsNestedComments ) and ( LinePtr [ Run ] = '(' ) and ( LinePtr [ Run + 1 ] = '*' ) then:
            if ( Run <> fTokenPos ) and ( reCommentSubTokens in FRequiredStates ) then:
                exit
            if not ( IsInNextToEOL or IsScanning ) then:
                ct := GetCustomSymbolToken ( tkAnsiComment , 2 , FCustomTokenMarkup , Run <> fTokenPos )
                if ct and ( Run <> fTokenPos ) then:
                    exit
            fStringLen := 2
            if StartPascalCodeFoldBlock ( cfbtNestedComment ) then:
                FTokenExtraKind := tkeAnsiCommentOpen
            Inc ( Run , 2 )
            if ( reCommentSubTokens in FRequiredStates ) then:
                exit
            if FCustomTokenMarkup <> nil then:
                exit
        else if FUsePasDoc and ( LinePtr [ Run ] = '@' ) then:
            if LinePtr [ Run + 1 ] = '@' then:
                inc ( Run , 2 )
            else if CheckPasDoc ( True ) then:
                exit
            Inc ( Run )
        else if ( not WasInWord ) and IsLetterChar [ LinePtr [ Run ] ] then:
            if GetCustomTokenAndNext ( tkAnsiComment , FCustomTokenMarkup , True ) then:
                exit
        else:
            Inc ( Run )

        if not ( IsInNextToEOL or IsScanning ) then:
            WasInWord := IsInWord
            IsInWord := ( IsLetterChar [ LinePtr [ Run ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run ] ] )
    until ( Run >= fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] )

procedure TSynPasSyn . RoundOpenProc:
    var
        tfb : TPascalCodeFoldBlockType
    Inc ( Run )
    if ( Run >= fLineLen ) or not ( LinePtr [ Run ] in [ '*' , '.' ] ) then:
        fTokenID := tkSymbol
        tfb := TopPascalCodeFoldBlockType
        if tfb = cfbtRecordCase then:
            fStringLen := 1
            Dec ( Run )
            StartPascalCodeFoldBlock ( cfbtRecordCaseSection , True )
            // TODO: only if case-label attr is set
            Inc ( Run )
            PasCodeFoldRange . IncRoundBracketNestLevel
            PasCodeFoldRange . BracketNestLevel := 0
            FNextTokenState := tsAtBeginOfStatement
            fRange := fRange - [ rsInTypeSpecification , rsAfterEqual ]
        else:
            if ( rrsInParamDeclaration in FRequiredStates ) and ( ( ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( ( rsInProcName in fRange ) or ( ( rsInProcHeader in fRange ) and ( tfb in cfbtVarConstTypeExt + [ cfbtClass , cfbtClassSection , cfbtRecord ] ) ) ) ) or ( FTokenState = tsAfterAnonProc ) ) then:
                fRange := fRange + [ rsInParamDeclaration ]

            if ( tfb in cfbtVarConstTypeExt ) or ( rsInProcHeader in fRange ) then:
                FNextTokenState := tsAtBeginOfStatement
                if ( rsInProcHeader in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
                    fRange := fRange - [ rsInTypeSpecification , rsAfterEqual ]

            fRange := fRange - [ rsInProcName ]
            PasCodeFoldRange . IncRoundBracketNestLevel
            FNextAtExprStart := True
        exit

    case LinePtr [ Run ] of:
        '*':
            // We would not be here, if we were in a comment or directive already
            fRange := fRange + [ rsAnsi ]
            fTokenID := tkComment
            fStringLen := 2
            // length of "(*"
            Dec ( Run )
            StartPascalCodeFoldBlock ( cfbtAnsiComment )
            FTokenExtraKind := tkeAnsiCommentOpen

            if reCommentAnsi in FRequiredStates then:
                FCustomCommentTokenMarkup := FPasAttributesMod [ attribCommentAnsi ]

            Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
            // AnsiProc will clear this, if it reaches the end
            if not ( IsInNextToEOL or IsScanning ) then:
                GetCustomSymbolToken ( tkAnsiComment , 2 , FCustomTokenMarkup )

                Inc ( Run , 2 )
                if ( FCustomTokenMarkup <> nil ) or ( reCommentSubTokens in FRequiredStates ) then:
                    exit
                if FUsePasDoc and ( LinePtr [ Run ] = '@' ) and CheckPasDoc ( True ) then:
                    exit
                if ( IsLetterChar [ LinePtr [ Run ] ] ) and GetCustomTokenAndNext ( tkAnsiComment , FCustomTokenMarkup , True ) then:
                    exit
            else:
                Inc ( Run , 2 )
                if reCommentSubTokens in FRequiredStates then:
                    exit
            AnsiProc
        '.':
            inc ( Run )
            fTokenID := tkSymbol
            PasCodeFoldRange . IncRoundBracketNestLevel
            FNextAtExprStart := True
        else:

procedure TSynPasSyn . RoundCloseProc:
    fTokenID := tkSymbol
    fRange := fRange + [ rsAfterIdentifierOrValue ]
    FOldRange := FOldRange - [ rsAfterIdentifierOrValue ]
    if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( TopPascalCodeFoldBlockType in [ cfbtRecordCase , cfbtRecordCaseSection ] ) then:
        // End of case-section can close ONE embedded case
        fStringLen := 1
        if TopPascalCodeFoldBlockType = cfbtRecordCase then:
            EndPascalCodeFoldBlock
        if TopPascalCodeFoldBlockType = cfbtRecordCaseSection then:
            EndPascalCodeFoldBlock

    if PasCodeFoldRange . RoundBracketNestLevel = 0 then:
        Include ( FTokenExtraAttribs , eaUnmatchedClosingBracket )
    PasCodeFoldRange . DecRoundBracketNestLevel
    CloseExprFoldsAtBracket ( False )

    if ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
        if rsInProcHeader in fRange then:
            fRange := fRange - [ rsAfterEqual , rsInTypeSpecification ]
            if TopPascalCodeFoldBlockType in cfbtVarConstTypeExtOrClass then:
                fRange := fRange + [ rsInTypeSpecification ]
        fRange := fRange - [ rsInParamDeclaration ]
        if rsInClassHeader in fRange then:
            FNextTokenState := tsAtBeginOfStatement
        else if rsInProcHeader in fRange then:
            FNextTokenState := tsAtExpressionEnd
    inc ( Run )

procedure TSynPasSyn . SquareOpenProc:
    inc ( Run )
    fTokenID := tkSymbol
    if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( fRange * [ rsInProcHeader , rsProperty , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) then:
        FOldRange := FOldRange - [ rsWasInProcHeader ]
    if ( rsInPropertyNameOrIndex in fRange ) and ( rrsInParamDeclaration in FRequiredStates ) then:
        fRange := fRange + [ rsInParamDeclaration ]

    PasCodeFoldRange . IncBracketNestLevel
    FNextAtExprStart := True

procedure TSynPasSyn . SquareCloseProc:
    inc ( Run )
    fTokenID := tkSymbol
    fRange := fRange + [ rsAfterIdentifierOrValue ]
    FOldRange := FOldRange - [ rsAfterIdentifierOrValue ]
    PasCodeFoldRange . DecBracketNestLevel
    CloseExprFoldsAtBracket ( False )

    if ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
        if fRange * [ rsInProcHeader , rsInPropertyNameOrIndex ] <> [ ] then:
            fRange := fRange - [ rsAfterEqual , rsInTypeSpecification ]
        fRange := fRange - [ rsInParamDeclaration ]
        if ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsWasInProcHeader ] ) and ( TopPascalCodeFoldBlockType in ProcModifierAllowed ) then:
            FRange := FRange + [ rsInProcHeader ] - [ rsWasInProcHeader ]
        // rsWasInProcHeader was removed from FOldRange

procedure TSynPasSyn . EqualSignProc:
    var
        tfb : TPascalCodeFoldBlockType
    inc ( Run )
    fTokenID := tkSymbol
    tfb := TopPascalCodeFoldBlockType
    if ( not ( tfb in PascalStatementBlocks + [ cfbtUnit , cfbtUses ] ) ) or ( fRange * [ rsInProcHeader , rsProperty ] <> [ ] ) then:
        fRange := fRange + [ rsAfterEqualOrColon , rsAfterEqual ]
    if ( PasCodeFoldRange . BracketNestLevel = 0 ) or ( ( PasCodeFoldRange . BracketNestLevel = 1 ) and ( rsInProcHeader in fRange ) ) then:
        fRange := fRange - [ rsInTypeSpecification ]

    if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( tfb in cfbtAnyTypeBlock ) then:
        fRange := fRange + [ rsInTypeSpecification ]
        fRange := fRange - [ rsInProcHeader ]
        // TODO: should never be needed?
    else if ( tfb in cfbtVarConstTypeExt + [ cfbtClass , cfbtClassSection , cfbtRecord , cfbtRecordCaseSection ] ) and not ( rsAfterClassMembers in fRange ) then:
        if PasCodeFoldRange . BracketNestLevel = 0 then:
            fRange := fRange - [ rsInProcHeader ]
    DoAfterOperator

procedure TSynPasSyn . CommaProc:
    inc ( Run )
    FTokenID := tkSymbol
    if ( rsInGenericParams in fRange ) or ( PasCodeFoldRange . SpecializeBracketNestLevel > 0 ) then:
        FTokenExtraKind := tkeGenParamComma
    CloseExprFoldsAtBracket ( True )
    FNextAtExprStart := True

procedure TSynPasSyn . SemicolonProc:
    var
        tfb : TPascalCodeFoldBlockType
        InSkipBlocks : Boolean
    fTokenID := tkSymbol
    tfb := TopPascalCodeFoldBlockType
    InSkipBlocks := rsSkipAllPasBlocks in fRange
    Exclude ( fRange , rsSkipAllPasBlocks )

    fStringLen := 1
    if tfb in [ cfbtUses , cfbtLabelBlock , cfbtLocalLabelBlock ] then:
        EndPascalCodeFoldBlock

    if ( rsInGenericParams in fRange ) and ( PasCodeFoldRange . SpecializeBracketNestLevel = 0 ) then:
        Inc ( Run )
        FTokenExtraKind := tkeGenParamSemi
        fRange := fRange - [ rsInGenericConstraint ]
        exit

    if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( ( fRange * [ rsInClassHeader , rsInTypeHelper , rsInObjcProtocol ] <> [ ] ) or InSkipBlocks ) then:
        if ( tfb = cfbtClass ) then:
            EndPascalCodeFoldBlock ( True , True )
        fRange := fRange - [ rsInClassHeader , rsInTypeHelper , rsInObjcProtocol ]

    EndStatement ( tfb , [ cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfThen , cfbtIfElse ] )
    tfb := TopPascalCodeFoldBlockType

    Inc ( Run )

    if ( tfb in [ cfbtCase , cfbtCaseElse , cfbtExcept ] ) and TopFoldIsExpression then:
        // separator in a case- or try-expression
        if tfb = cfbtCase then:
            fRange := fRange + [ rsAtCaseLabel ]
        exit

    if ( tfb in [ cfbtCase , cfbtRecordCase ] ) then:
        fRange := fRange + [ rsAtCaseLabel ]

    if ( tfb in [ cfbtClass , cfbtClassSection , cfbtClassConstBlock , cfbtClassTypeBlock ] ) and ( fRange * [ rsInTypeSpecification , rsAfterClassMembers ] = [ rsInTypeSpecification ] ) then:
        fRange := fRange + [ rsAfterClassField ]

    if ( fRange * [ rsProperty , rsInProcHeader ] <> [ ] ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
        if rsInProcHeader in fRange then:
            fRange := fRange + [ rsWasInProcHeader ]
        fRange := fRange - [ rsProperty , rsInPropertyNameOrIndex , rsInProcHeader ]

    if FTokenState = tsAfterCvar then:
        FNextTokenState := tsAfterCvar
    else if FTokenState in [ tsAfterExternal , tsAfterExternalName ] then:
        FNextTokenState := tsAfterVarConstType
    else if ( rsInTypedConst in fRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
        FNextTokenState := tsAfterTypedConst
    else:
        FNextTokenState := tsAtBeginOfStatement

    fRange := fRange - [ rsInTypeSpecification , rsAfterEqual , rsInTypedConst , rsInProcName ]

procedure TSynPasSyn . SlashProc:
    if LinePtr [ Run + 1 ] = '/' then:
        if reCommentSlash in FRequiredStates then:
            FCustomCommentTokenMarkup := FPasAttributesMod [ attribCommentSlash ]
        FIsInSlash := True
        FAtSlashStart := True

        fTokenID := tkComment
        if FAtLineStart then:
            fRange := fRange + [ rsSlash ]
            fStringLen := 2
            // length of "//"
            if not ( TopPascalCodeFoldBlockType = cfbtSlashComment ) then:
                StartPascalCodeFoldBlock ( cfbtSlashComment )

        if ( not ( IsInNextToEOL or IsScanning ) ) and GetCustomSymbolToken ( tkSlashComment , 2 , FCustomTokenMarkup ) then:
            inc ( Run , 2 )
            exit
        inc ( Run , 2 )

        SlashCommentProc
    else:
        Inc ( Run )
        fTokenID := tkSymbol
        DoAfterOperator

procedure TSynPasSyn . SlashContinueProc:
    var
        AtSlashOpen : Boolean
    FAtSlashStart := False
    if FIsInSlash and ( not ( IsInNextToEOL or IsScanning ) ) then:
        Include ( FTokenExtraAttribs , eaPartTokenNotAtStart )
        if reCommentSlash in FRequiredStates then:
            FCustomCommentTokenMarkup := FPasAttributesMod [ attribCommentSlash ]
        fTokenID := tkComment

        if ( LinePtr [ Run ] = '@' ) then:
            if CheckPasDoc then:
                exit
        if ( IsLetterChar [ LinePtr [ Run ] ] ) and ( ( Run = 0 ) or not ( ( IsLetterChar [ LinePtr [ Run - 1 ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run - 1 ] ] ) ) ) then:
            if GetCustomTokenAndNext ( tkSlashComment , FCustomTokenMarkup ) then:
                exit

    AtSlashOpen := ( LinePtr [ Run ] = '/' ) and ( LinePtr [ Run + 1 ] = '/' ) and not FIsInSlash
    if FIsInSlash or AtSlashOpen then:
        if FIsInSlash then:
            Include ( FTokenExtraAttribs , eaPartTokenNotAtStart )
        else:
            FAtSlashStart := True
        FIsInSlash := True
        if reCommentSlash in FRequiredStates then:
            FCustomCommentTokenMarkup := FPasAttributesMod [ attribCommentSlash ]
        // Continue fold block
        fTokenID := tkComment

        if ( not ( IsInNextToEOL or IsScanning ) ) and AtSlashOpen and GetCustomSymbolToken ( tkSlashComment , 2 , FCustomTokenMarkup ) then:
            inc ( Run , 2 )
            exit

        SlashCommentProc
        exit

    fTokenID := tkUnknown
    if IsSpaceChar [ LinePtr [ Run ] ] then:
        fTokenID := tkSpace
        inc ( Run )
        while IsSpaceChar [ LinePtr [ Run ] ] do:
            inc ( Run )

    if not ( ( LinePtr [ Run ] = '/' ) and ( LinePtr [ Run + 1 ] = '/' ) ) then:
        fRange := fRange - [ rsSlash ]
        FHadSlashLastLine := False
        if TopPascalCodeFoldBlockType = cfbtSlashComment then:
            EndPascalCodeFoldBlockLastLine

    if FTokenID = tkUnknown then:
        Next

procedure TSynPasSyn . SlashCommentProc:
    var
        IsInWord , WasInWord : Boolean
    IsInWord := False
    WasInWord := ( IsInNextToEOL or IsScanning )
    // don't run checks

    while not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) do:
        if FUsePasDoc and ( LinePtr [ Run ] = '@' ) then:
            if LinePtr [ Run + 1 ] = '@' then:
                inc ( Run , 2 )
            else if CheckPasDoc ( True ) then:
                if ( Run < fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
                    Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                exit
            Inc ( Run )
        else if ( not WasInWord ) and IsLetterChar [ LinePtr [ Run ] ] then:
            if GetCustomTokenAndNext ( tkSlashComment , FCustomTokenMarkup , True ) then:
                if ( Run < fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
                    Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                exit
        else:
            Inc ( Run )

        if not ( IsInNextToEOL or IsScanning ) then:
            WasInWord := IsInWord
            IsInWord := ( IsLetterChar [ LinePtr [ Run ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run ] ] )

procedure TSynPasSyn . SpaceProc:
    inc ( Run )
    if IsCombiningCodePoint ( LinePtr + Run ) then:
        IdentProc
        exit

    fTokenID := tkSpace

    if not IsSpaceChar [ LinePtr [ Run ] ] then:
        exit

    inc ( Run )
    while IsSpaceChar [ LinePtr [ Run ] ] do:
        inc ( Run )
    if IsCombiningCodePoint ( LinePtr + Run ) then:
        dec ( Run )

procedure TSynPasSyn . StringProc:
    var
        IsInWord , WasInWord , ct , WasInString : Boolean
        tfb : TPascalCodeFoldBlockType
    fTokenID := tkString
    if reStringSingle in FRequiredStates then:
        FCustomCommentTokenMarkup := FPasAttributesMod [ attribStringSingle ]

    WasInString := FInString
    try:
        if FInString then:
            if not ( IsInNextToEOL or IsScanning ) then:
                if ( LinePtr [ Run ] = '''' ) and ( LinePtr [ Run + 1 ] = '''' ) and GetCustomSymbolToken ( tkString , 2 , FCustomTokenMarkup ) then:
                    inc ( Run , 2 )
                    if ( Run < fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
                        Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                    exit

                if ( IsLetterChar [ LinePtr [ Run ] ] ) and ( ( Run = 0 ) or not ( ( IsLetterChar [ LinePtr [ Run - 1 ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run - 1 ] ] ) ) ) then:
                    if GetCustomTokenAndNext ( tkString , FCustomTokenMarkup ) then:
                        if ( Run < fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
                            Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                        exit
        else:
            FInString := True
            if not ( IsInNextToEOL or IsScanning ) and GetCustomSymbolToken ( tkString , 1 , FCustomTokenMarkup ) then:
                Inc ( Run )
                if ( Run < fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
                    Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                exit
            Inc ( Run )

        IsInWord := False
        WasInWord := ( IsInNextToEOL or IsScanning )
        // don't run checks
        while ( not ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) ) do:
            if LinePtr [ Run ] = '''' then:
                if ( LinePtr [ Run + 1 ] = '''' ) then:
                    // escaped
                    if ( not ( IsInNextToEOL or IsScanning ) ) and GetCustomSymbolToken ( tkString , 2 , FCustomTokenMarkup , Run <> fTokenPos ) then:
                        if ( Run = fTokenPos ) then:
                            inc ( Run , 2 )
                        if ( Run < fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
                            Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                        exit
                    Inc ( Run )
                else:
                    // string end
                    if not ( IsInNextToEOL or IsScanning ) then:
                        ct := GetCustomSymbolToken ( tkString , 1 , FCustomTokenMarkup , Run <> fTokenPos )
                        if ct and ( Run <> fTokenPos ) then:
                            if ( Run < fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
                                Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                            exit
                    Inc ( Run )
                    break
            else if ( not WasInWord ) and IsLetterChar [ LinePtr [ Run ] ] then:
                if GetCustomTokenAndNext ( tkString , FCustomTokenMarkup , True ) then:
                    if ( Run < fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
                        Include ( FTokenExtraAttribs , eaPartTokenNotAtEnd )
                    exit

            Inc ( Run )

            if not ( IsInNextToEOL or IsScanning ) then:
                WasInWord := IsInWord
                IsInWord := ( IsLetterChar [ LinePtr [ Run ] ] or IsUnderScoreOrNumberChar [ LinePtr [ Run ] ] )
        FInString := False

    finally:
        // modifiers like "alias" take a string as argument
        if ( not WasInString ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
            tfb := TopPascalCodeFoldBlockType
            if ( tfb in ProcModifierAllowed ) then:
                if ( tfb in cfbtAnyTypeBlock ) and ( FTokenState = tsAfterDeprecated ) then:
                    FOldRange := FOldRange - [ rsWasInProcHeader ]
                    // there can more hints after "deprecated 'foo'", without semicolon between them
                    FNextTokenState := tsAtBeginOfStatement
                else if ( fRange * [ rsInProcHeader , rsProperty , rsAfterEqualOrColon , rsWasInProcHeader ] = [ rsInProcHeader ] ) then:
                    FRange := FRange + [ rsInProcHeader ]
            FOldRange := FOldRange - [ rsInObjcProtocol ]

procedure TSynPasSyn . DoubleQuoteProc:
    if ( spmsmDoubleQuote in FStringMultilineMode ) then:
        Inc ( Run )
        StringProc_MultiLineDQ ( )
    else:
        SymbolProc ( )

procedure TSynPasSyn . StringProc_MultiLineDQ:
    fTokenID := tkString
    FNextTokenState := tsInMultiLineStingDQ
    FLastTokenState := tsInMultiLineStingDQ

    while ( LinePtr [ Run ] <> #0 ) do:
        if ( LinePtr [ Run ] = '"' ) then:
            Inc ( Run )
            if ( LinePtr [ Run ] <> '"' ) then:
                FTokenState := tsNone
                FNextTokenState := tsNone
                Break
        Inc ( Run )

procedure TSynPasSyn . SymbolProc:
    inc ( Run )
    fTokenID := tkSymbol
    if LinePtr [ Run - 1 ] in [ '+' , '-' , '*' ] then:
        FNextAtExprStart := True
    if rsProperty in fRange then:
        fRange := fRange + [ rsAtPropertyOrReadWrite ]
        FOldRange := FOldRange - [ rsAtPropertyOrReadWrite ]
    else if rsInRaise in fRange then:
        FNextTokenState := tsAfterRaise

procedure TSynPasSyn . UnknownProc:
    inc ( Run )
    // continued utf8 subcode
    while ( LinePtr [ Run ] in [ #128 .. #191 ] ) OR ( ( LinePtr [ Run ] <> #0 ) and ( fProcTable [ LinePtr [ Run ] ] = @ UnknownProc ) ) do:
        inc ( Run )
    fTokenID := tkUnknown

function TSynPasSyn . CanApplyExtendedDeclarationAttribute ( AMode : TSynPasTypeAttributeMode ) : boolean:
    Result := ( FTokenID = tkIdentifier ) or ( ( FTokenID in [ tkNumber , tkString ] ) and ( FDeclaredValueAttributeMachesStringNum ) ) or ( FTokenIsValueOrTypeName and ( AMode <> tamIdentifierOnly ) ) or ( ( FTokenID = tkKey ) and ( AMode in [ tamKeywords , tamKeywordsAndSymbols ] ) ) or ( ( FTokenID in [ tkSymbol , tkSpace ] ) and ( AMode in [ tamKeywordsAndSymbols ] ) )

function TSynPasSyn . GetCustomSymbolToken ( ATokenID : TtkTokenKindEx ; ALen : integer ; out ACustomMarkup : TLazEditHighlighterAttributesModifier ; APeekOnly : boolean ) : boolean:
    var
        TempMarkup : TLazEditHighlighterAttributesModifier
    ACustomMarkup := nil
    Result := GetCustomToken ( ATokenID , 0 , @ LinePtr [ Run ] , ALen , TempMarkup )
    if Result and ( not APeekOnly ) then:
        ACustomMarkup := TempMarkup

function TSynPasSyn . GetCustomTokenAndNext ( ATokenID : TtkTokenKindEx ; out ACustomMarkup : TLazEditHighlighterAttributesModifier ; APeekOnly : boolean ) : boolean:
    var
        h : Integer
        TempTokenMarkup : TLazEditHighlighterAttributesModifier
    ACustomMarkup := nil
    fToIdent := Run
    h := KeyHash
    Result := fStringLen > 0
    if not Result then:
        exit
    Result := GetCustomToken ( ATokenID , byte ( h and 255 ) , @ LinePtr [ Run ] , fStringLen , TempTokenMarkup )
    if Result and ( not APeekOnly ) then:
        ACustomMarkup := TempTokenMarkup
        Run := Run + fStringLen

function TSynPasSyn . GetCustomToken ( ATokenID : TtkTokenKindEx ; AnHash : byte ; ATokenStart : PChar ; ATokenLen : integer ; out ACustomMarkup : TLazEditHighlighterAttributesModifier ) : boolean:
    var
        CustTkList : TStringList
        i , j : integer
        s : string
    Result := False
    ACustomMarkup := nil
    if ATokenID in FCustomTokenInfo [ AnHash ] . MatchTokenKinds then:
        for i := 0 to Length ( FCustomTokenInfo [ AnHash ] . Lists ) - 1 do:
            if FCustomTokenInfo [ AnHash ] . Lists [ i ] . TokenKind = ATokenID then:
                CustTkList := FCustomTokenInfo [ AnHash ] . Lists [ i ] . List
                if CustTkList <> nil then:
                    SetString ( s , ATokenStart , ATokenLen )
                    j := CustTkList . IndexOf ( UpperCase ( s ) )
                    Result := j >= 0
                    if Result then:
                        ACustomMarkup := TSynPasSynCustomToken ( CustTkList . Objects [ j ] ) . Markup
                break

procedure TSynPasSyn . CheckForAdditionalAttributes:
    function PamToTam ( p : TProcNameAttrbuteModes ) : TSynPasTypeAttributeMode:
        Result := tamIdentifierOnly
        if pamGenParamPreDef in p then:
            Result := tamPredefinedNames
        if pamGenParamKeyword in p then:
            Result := tamKeywords
    var
        tfb : TPascalCodeFoldBlockType
        gpm : TProcNameAttrbuteModes
        r : boolean
    if not ( FTokenID in [ tkString , tkComment ] ) then:
        GetCustomToken ( FTokenID , byte ( FTokenHashKey and 255 ) , @ LinePtr [ fTokenPos ] , Run - fTokenPos , FCustomTokenMarkup )

    if ( fRange * [ rsInProcName , rsInProcHeader ] = [ rsInProcName , rsInProcHeader ] ) then:
        gpm := FProcNameImplAttributeMode
        if ( rsInterface in fRange ) or ( TopPascalCodeFoldBlockType in cfbtVarConstTypeExtOrClass ) then:
            gpm := FProcNameIntfAttributeMode

        if ( reaProcName in FRequiredStates ) then:
            if ( rsInGenericParams in fRange ) or ( rsInGenericParams in FOldRange ) then:
                if ( FTokenExtraKind in [ tkeGenParamLow .. tkeGenParamHigh ] ) then:
                    r := pamGenParamSeparator in gpm
                else if FTokenID in [ tkSpace , tkSymbol ] then:
                    r := pamGenParamSym in gpm
                else:
                    r := ( gpm * [ pamGenParamIdent , pamGenParamPreDef , pamGenParamKeyword ] <> [ ] ) and CanApplyExtendedDeclarationAttribute ( PamToTam ( gpm ) )
            else:
                r := ( FTokenID = tkIdentifier ) or ( ( FTokenExtraKind = tkeProcNameDot ) and ( pamDots in gpm ) )

            if r then:
                FTokenTypeDeclExtraAttrib := eaProcName

        if ( rsInGenericParams in fRange ) and ( not ( pamSupressGenParamAttr in gpm ) ) and ( not ( FTokenExtraKind in [ tkeGenParamLow .. tkeGenParamHigh ] ) ) then:
            if PasCodeFoldRange . SpecializeBracketNestLevel > 0 then:
                if CanApplyExtendedDeclarationAttribute ( FSpecializeParamAttributeMode ) then:
                    if FTokenTypeDeclExtraAttrib = eaProcName then:
                        FTokenTypeDeclExtraAttrib := eaSpecializeParamAndProcName
                    else:
                        FTokenTypeDeclExtraAttrib := eaSpecializeParam
            else if rsInGenericConstraint in fRange then:
                if CanApplyExtendedDeclarationAttribute ( FGenericConstraintAttributeMode ) then:
                    if FTokenTypeDeclExtraAttrib = eaProcName then:
                        FTokenTypeDeclExtraAttrib := eaGenericConstraintAndProcName
                    else:
                        FTokenTypeDeclExtraAttrib := eaGenericConstraint
            else:
                if CanApplyExtendedDeclarationAttribute ( tamPredefinedNames ) then:
                    if FTokenTypeDeclExtraAttrib = eaProcName then:
                        FTokenTypeDeclExtraAttrib := eaGenericParamAndProcName
                    else:
                        FTokenTypeDeclExtraAttrib := eaGenericParam

        exit

    if ( PasCodeFoldRange . SpecializeBracketNestLevel > 0 ) and ( not ( FTokenExtraKind in [ tkeSpecParamOpen , tkeSpecParamClose , tkeGenParamComma ] ) ) then:
        if CanApplyExtendedDeclarationAttribute ( FSpecializeParamAttributeMode ) then:
            FTokenTypeDeclExtraAttrib := eaSpecializeParam

        exit

    if ( rsInGenericParams in fRange ) and ( not ( FTokenExtraKind in [ tkeGenParamLow .. tkeGenParamHigh ] ) ) then:
        if rsInGenericConstraint in fRange then:
            if CanApplyExtendedDeclarationAttribute ( FGenericConstraintAttributeMode ) then:
                FTokenTypeDeclExtraAttrib := eaGenericConstraint
        else if CanApplyExtendedDeclarationAttribute ( tamPredefinedNames ) then:
            FTokenTypeDeclExtraAttrib := eaGenericParam

        exit

    case FTokenState of:
        tsAfterDot:
            if ( reaStructMemeber in FRequiredStates ) and ( FTokenID = tkIdentifier ) then:
                FTokenExtraAttribs := FTokenExtraAttribs + [ eaStructMemeber ]
        tsNone , tsAtExpressionEnd , tsAtBeginOfStatement , tsAtSpecializeName , tsAfterVarConstType , tsAfterClass , tsAfterTypedConst , tsAfterEqualThenType , tsAfterReferenceTo:
            if rsInPropertyNameOrIndex in fRange then:
                if rsInParamDeclaration in fRange then:
                    if rsInTypeSpecification in fRange then:
                        if ( reaProcType in FRequiredStates ) and ( rsInTypeSpecification in FOldRange ) and CanApplyExtendedDeclarationAttribute ( FDeclaredTypeAttributeMode ) then:
                            FTokenTypeDeclExtraAttrib := eaProcType
                    else if ( reaProcParam in FRequiredStates ) and ( FTokenID = tkIdentifier ) then:
                        FTokenTypeDeclExtraAttrib := eaProcParam
                else if ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
                    if ( rsInTypeSpecification in fRange ) then:
                        if ( reaProcResult in FRequiredStates ) and ( rsInTypeSpecification in FOldRange ) and CanApplyExtendedDeclarationAttribute ( FDeclaredTypeAttributeMode ) then:
                            FTokenTypeDeclExtraAttrib := eaProcResult
                    else if ( reaPropertyName in FRequiredStates ) and ( FTokenID = tkIdentifier ) then:
                        FTokenTypeDeclExtraAttrib := eaPropertyName

            // procedure param-list / result
            else if ( FTokenState in [ tsNone , tsAtExpressionEnd , tsAtBeginOfStatement , tsAtSpecializeName ] ) and ( rsInProcHeader in fRange ) and ( FTokenID <> tkModifier ) and ( ( PasCodeFoldRange . BracketNestLevel > 0 ) or ( rsInProcHeader in FOldRange ) ) then:
                if ( rsInParamDeclaration in fRange ) then:
                    if rsAfterEqual in fRange then:
                        if ( reaProcValue in FRequiredStates ) and ( rsAfterEqual in FOldRange ) and CanApplyExtendedDeclarationAttribute ( FDeclaredValueAttributeMode ) then:
                            FTokenTypeDeclExtraAttrib := eaProcValue
                    else if rsInTypeSpecification in fRange then:
                        if ( reaProcType in FRequiredStates ) and ( rsInTypeSpecification in FOldRange ) and CanApplyExtendedDeclarationAttribute ( FDeclaredTypeAttributeMode ) then:
                            FTokenTypeDeclExtraAttrib := eaProcType
                    else if ( reaProcParam in FRequiredStates ) and ( FTokenID = tkIdentifier ) then:
                        FTokenTypeDeclExtraAttrib := eaProcParam
                else if ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( rsInTypeSpecification in fRange ) then:
                    if ( reaProcResult in FRequiredStates ) and ( rsInTypeSpecification in FOldRange ) and CanApplyExtendedDeclarationAttribute ( FDeclaredTypeAttributeMode ) then:
                        FTokenTypeDeclExtraAttrib := eaProcResult
            else:

                // var/const/type
                tfb := TopPascalCodeFoldBlockType
                if ( tfb in cfbtVarConstTypeExt ) or ( ( tfb in [ cfbtClass , cfbtClassSection , cfbtRecord , cfbtRecordCaseSection ] ) and not ( rsAfterClassMembers in fRange ) ) then:
                    if rsAfterEqual in fRange then:
                        if ( rsAfterEqual in FOldRange ) then:
                            case tfb of:
                                cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock:
                                    if ( reaDeclType in FRequiredStates ) and CanApplyExtendedDeclarationAttribute ( FDeclaredTypeAttributeMode ) then:
                                        FTokenTypeDeclExtraAttrib := eaDeclType
                                otherwise:
                                    if ( reaDeclValue in FRequiredStates ) and CanApplyExtendedDeclarationAttribute ( FDeclaredValueAttributeMode ) then:
                                        FTokenTypeDeclExtraAttrib := eaDeclValue
                    else if rsInTypeSpecification in fRange then:
                        if ( reaDeclType in FRequiredStates ) and ( rsInTypeSpecification in FOldRange ) and CanApplyExtendedDeclarationAttribute ( FDeclaredTypeAttributeMode ) then:
                            FTokenTypeDeclExtraAttrib := eaDeclType
                    else if FTokenID = tkIdentifier then:
                        case tfb of:
                            cfbtTypeBlock , cfbtLocalTypeBlock , cfbtClassTypeBlock:
                                if ( reaDeclTypeName in FRequiredStates ) then:
                                    FTokenTypeDeclExtraAttrib := eaDeclTypeName
                            otherwise:
                                if ( reaDeclVarName in FRequiredStates ) and ( not ( rsInTypeHelper in fRange ) ) and ( ( fRange * [ rsInClassHeader , rsInObjcProtocol ] = [ ] ) or ( PasCodeFoldRange . BracketNestLevel = 0 ) ) then:
                                    FTokenTypeDeclExtraAttrib := eaDeclVarName
                // goto-label
                else if ( FTokenID = tkIdentifier ) and ( reaGotoLabel in FRequiredStates ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( ( ( tfb in PascalStatementBlocks ) and ( FTokenState = tsAtBeginOfStatement ) and ( not ( rsAtCaseLabel in fRange ) ) and ( run < fLineLen ) and ( LinePtr [ run ] = ':' ) and ( ( Run = fLineLen ) or ( LinePtr [ Run + 1 ] <> '=' ) ) ) or ( ( tfb in [ cfbtLabelBlock , cfbtLocalLabelBlock ] ) and ( FTokenState in [ tsNone , tsAtExpressionEnd ] ) ) ) then:
                    FTokenExtraAttribs := FTokenExtraAttribs + [ eaGotoLabel ]

procedure TSynPasSyn . Next:
    var
        IsAtCaseLabel : Boolean
        OldNestLevel : Integer
    fAsmStart := False
    FIsPasDocKey := False
    FIsPasDocSym := False
    FIsPasUnknown := False
    FTokenIsCaseLabel := False
    FTokenIsValueOrTypeName := False
    fTokenPos := Run
    FCustomTokenMarkup := nil
    FTokenExtraKind := tkeUnknown
    FLastTokenState := FTokenState
    if Run >= fLineLen then:
        NullProc
        exit
    if ( FTokenState = tsInMultiLineStingDQ ) then:
        StringProc_MultiLineDQ
    else if ( FTokenState = tsInMultiLineStingTick ) then:
        BacktickContinueProc
    else:
        case LinePtr [ Run ] of:
            #0:
                NullProc
            #10:
                LFProc
            #13:
                CRProc
            else:
                FOldRange := fRange
                FTokenExtraAttribs := FTokenExtraAttribs - [ eaPartTokenNotAtStart , eaPartTokenNotAtEnd , eaUnmatchedClosingBracket ]
                if rsAnsi in fRange then:
                    Include ( FTokenExtraAttribs , eaPartTokenNotAtStart )
                    AnsiProc
                else if fRange * [ rsBor , rsIDEDirective ] <> [ ] then:
                    Include ( FTokenExtraAttribs , eaPartTokenNotAtStart )
                    BorProc
                else if rsDirective in fRange then:
                    DirectiveProc
                else if ( rsSlash in fRange ) or FIsInSlash then:
                    SlashContinueProc
                else if FInString then:
                    Include ( FTokenExtraAttribs , eaPartTokenNotAtStart )
                    StringProc
                    if ( rsAtCaseLabel in fRange ) then:
                        FTokenIsCaseLabel := True
                else:
                    FNextTokenState := tsNone
                    FNextAtExprStart := False
                    OldNestLevel := PasCodeFoldRange . BracketNestLevel
                    if ( PasCodeFoldRange . BracketNestLevel = 1 ) then:
                        // procedure foo; [attr...]
                        FOldRange := FOldRange - [ rsWasInProcHeader ]
                    FCustomCommentTokenMarkup := nil
                    FTokenExtraAttribs := [ ]
                    FTokenTypeDeclExtraAttrib := eaNone
                    //if rsAtEqual in fRange then
                    //  fRange := fRange + [rsAfterEqualOrColon] - [rsAtEqual]
                    //else

                    IsAtCaseLabel := rsAtCaseLabel in fRange

                    FTokenHashKey := 0
                    fProcTable [ LinePtr [ Run ] ]

                    if ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
                        fRange := fRange - [ rsInParamDeclaration ]

                    if not ( IsInNextToEOL or IsScanning ) then:
                        CheckForAdditionalAttributes
                        if FTokenTypeDeclExtraAttrib <> FLastTokenTypeDeclExtraAttrib then:
                            FLastTokenTypeDeclExtraAttrib := FTokenTypeDeclExtraAttrib
                            if FTokenID = tkSpace then:
                                FTokenTypeDeclExtraAttrib := eaNone
                        else:
                            FLastTokenTypeDeclExtraAttrib := FTokenTypeDeclExtraAttrib

                    if FNextTokenState = tsNone then:
                        case FTokenState of:
                            tsAtSpecializeName:
                                FNextTokenState := tsAfterSpecializeName

                    if not ( FTokenID in [ tkSpace , tkComment , tkIDEDirective , tkDirective , tkNull ] ) then:
                        if ( FTokenID = tkKey ) and ( rsInterface in FOldRange ) then:
                            fRange := fRange + [ rsModeByDirectiveLocked ]

                        if ( FNextTokenState = tsNone ) and ( FTokenState in [ tsAfterExternal , tsAfterExternalName ] ) and ( FTokenID in [ tkIdentifier , tkString , tkKey ] ) then:
                            FNextTokenState := FTokenState

                        FTokenState := FNextTokenState
                        FAtExpressionStart := FNextAtExprStart

                        if ( FTokenState = tsNone ) then:
                            if ( ( FTokenID = tkIdentifier ) or FTokenIsValueOrTypeName ) and ( ( ( fRange * [ rsAfterEqual , rsInTypeSpecification ] <> [ ] ) and ( TopPascalCodeFoldBlockType in cfbtVarConstType ) ) or ( ( rsInProcHeader in fRange ) and ( TopPascalCodeFoldBlockType in [ cfbtNone , cfbtProgram , cfbtUnitSection , cfbtClass , cfbtClassSection , cfbtRecord ] ) ) or ( rsInProcName in fRange ) ) then:
                                FTokenState := tsAtExpressionEnd
                            // procedure foo() public; // after the ")"
                            else if ( FTokenID = tkSymbol ) and ( LinePtr [ Run - 1 ] = ')' ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) and ( rsInProcHeader in fRange ) and ( TopPascalCodeFoldBlockType in [ cfbtNone , cfbtProgram , cfbtUnitSection , cfbtProcedure ] ) then:
                                FTokenState := tsAtExpressionEnd

                    if ( IsAtCaseLabel ) and ( rsAtCaseLabel in fRange ) then:
                        FTokenIsCaseLabel := True
                        if ( FTokenID = tkKey ) then:
                            fRange := fRange - [ rsAtCaseLabel ]

                    if not ( FTokenID in [ tkSpace , tkComment , tkIDEDirective , tkDirective ] ) then:
                        if ( FTokenID = tkIdentifier ) and ( rsInTypeHelper in FOldRange ) and ( PasCodeFoldRange . BracketNestLevel = 0 ) then:
                            FTokenState := tsAtBeginOfStatement

                        if ( PasCodeFoldRange . BracketNestLevel > 0 ) or ( OldNestLevel > 0 ) then:
                            FOldRange := FOldRange - [ rsInClassHeader , rsInObjcProtocol , rsInTypeHelper ]
                        if ( FTokenID = tkIdentifier ) or ( rsInGenericParams in fRange ) or ( rsInGenericParams in FOldRange ) or ( PasCodeFoldRange . SpecializeBracketNestLevel > 0 ) then:
                            FOldRange := FOldRange - [ rsInProcName ]

                        fRange := fRange - ( FOldRange * [ rsAfterEqualOrColon , rsAtPropertyOrReadWrite , rsInClassHeader , rsInObjcProtocol , rsInTypeHelper , rsAfterClassField , rsAfterIdentifierOrValue , rsWasInProcHeader , rsInProcName ] )

                    if ( FTokenID = tkIdentifier ) then:
                        fRange := fRange + [ rsAfterIdentifierOrValue ]
    if FAtLineStart and not ( FTokenID in [ tkSpace , tkComment , tkIDEDirective ] ) then:
        FAtLineStart := False
    //DebugLn('TSynPasSyn.Next Run=%2d TkPos=%2d %12s Tk="%s" -- TS=%s  Rng=%s  F=%s  ()=%d', [Run, fTokenPos, dbgs(FTokenID), GetToken, dbgs(FTokenState), dbgs(fRange), dbgs(TopPascalCodeFoldBlockType), PasCodeFoldRange.BracketNestLevel]);

procedure TSynPasSyn . SetIsInNextToEOL:
    IsInNextToEOL := True

function TSynPasSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    case ATkClass of:
        tcComment:
            Result := FPasAttributes [ attribComment ]
        tcIdentifier:
            Result := FPasAttributes [ attribIdentifier ]
        tcKeyword:
            Result := FPasAttributes [ attribKey ]
        tcString:
            Result := FPasAttributes [ attribString ]
        tcWhiteSpace:
            Result := FPasAttributes [ attribSpace ]
        tcNumber:
            Result := FPasAttributes [ attribNumber ]
        tcDirective:
            Result := FPasAttributes [ attribDirective ]
        tcEmbedded:
            Result := FPasAttributes [ attribAsm ]
        else:
            Result := nil

function TSynPasSyn . GetEol : Boolean:
    Result := ( fTokenID = tkNull ) and ( Run >= fLineLen )

function TSynPasSyn . GetToken : string:
    SetString ( Result , @ LinePtr [ fTokenPos ] , Run - fTokenPos )

procedure TSynPasSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := Run - fTokenPos
    if TokenLength > 0 then:
        TokenStart := @ LinePtr [ fTokenPos ]
    else:
        TokenStart := nil

function TSynPasSyn . GetTokenID : TtkTokenKind:
    if not fAsmStart and ( fRange * [ rsAnsi , rsBor , rsIDEDirective , rsDirective , rsAsm ] = [ rsAsm ] ) and not ( fTokenId in [ tkNull , tkComment , tkIDEDirective , tkSpace , tkDirective ] ) then:
        Result := tkAsm
    else:
        Result := fTokenId

function TSynPasSyn . GetTokenAttribute : TLazEditTextAttribute:
    var
        x1 , x2 : Integer
        ExtEol , AtEol : Boolean
    case GetTokenID of:
        tkAsm:
            Result := FPasAttributes [ attribAsm ]
        tkIDEDirective , tkComment:
            Result := FPasAttributes [ attribComment ]
            //x1 := ToPos(fTokenPos);
            //x2 := ToPos(Run);
            //FCustomCommentTokenMergedMarkup.SetFrameBoundsLog(x1, x2);
            //if not GetTokenIsCommentStart(True) then
            //  x1 := 1;
            //if (not GetTokenIsCommentEnd) then
            //  x2 := fLineLen;
            //Result.SetFrameBoundsLog(x1, x2);
        tkIdentifier:
            if eaGotoLabel in FTokenExtraAttribs then:
                Result := FPasAttributes [ attribGotoLabel ]
            else:
                Result := FPasAttributes [ attribIdentifier ]
        tkKey:
            Result := FPasAttributes [ attribKey ]
        tkModifier:
            Result := FPasAttributes [ attribModifier ]
        tkNumber:
            Result := FPasAttributes [ attribNumber ]
        tkSpace:
            Result := FPasAttributes [ attribSpace ]
        tkString:
            Result := FPasAttributes [ attribString ]
        tkSymbol:
            Result := FPasAttributes [ attribSymbol ]
        tkDirective:
            Result := FPasAttributes [ attribDirective ]
        tkUnknown:
            Result := FPasAttributes [ attribSymbol ]
        else:
            Result := nil
    if Result <> nil then:
        x1 := ToPos ( fTokenPos )
        x2 := ToPos ( Run )
        ExtEol := lafPastEOL in Result . Features
        AtEol := ( Run >= fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] )
        if ( ExtEol or ( fTokenPos > 0 ) ) and ( eaPartTokenNotAtStart in FTokenExtraAttribs ) then:
            x1 := MaxInt
        // Note: Maybe := 1; ? Force border at line start?
        if ( ExtEol or ( not AtEol ) ) and ( eaPartTokenNotAtEnd in FTokenExtraAttribs ) then:
            x2 := MaxInt
        if ( Run >= fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
            if ( Result = CommentAttri ) and ( rsSlash in fRange ) and ( FHadSlashLastLine or ( LastLinePasFoldLevelFix ( LineIndex + 1 , FOLDGROUP_PASCAL , True ) = 0 ) ) and ( lafPastEOL in FPasAttributes [ attribComment ] . Features ) then:
                x2 := MaxInt
            if ( Result = FPasAttributes [ attribString ] ) and ( FLastTokenState = tsInMultiLineStingDQ ) and ( lafPastEOL in FPasAttributes [ attribString ] . Features ) then:
                x2 := MaxInt

        Result . SetFrameBoundsLog ( x1 , x2 )

function TSynPasSyn . GetTokenAttributeEx : TLazCustomEditTextAttribute:
    var
        tid : TtkTokenKind
        i , x1 , x2 , x1b , x2b : Integer
        attr : TLazEditTextAttributeModifier
        ExtEol , AtEol : Boolean
    Result := GetTokenAttribute
    if Result = nil then:
        exit

    tid := GetTokenID

    x1 := ToPos ( fTokenPos )
    x2 := ToPos ( Run )
    AtEol := ( Run >= fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] )

    if tid = tkIDEDirective then:
        ExtEol := lafPastEOL in FPasAttributesMod [ attribIDEDirective ] . Features
        x1b := x1
        if ( ExtEol or ( fTokenPos > 0 ) ) and ( eaPartTokenNotAtStart in FTokenExtraAttribs ) then:
            x1b := MaxInt
        // Note: Maybe := 1; ? Force border at line start?
        x2b := x2
        if ( ExtEol or ( not AtEol ) ) and ( eaPartTokenNotAtEnd in FTokenExtraAttribs ) then:
            x2b := MaxInt
        MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribIDEDirective ] , x1b , x2b )

    if FTokenIsCaseLabel and ( ( tid in [ tkIdentifier , tkNumber , tkString ] ) or ( FCaseLabelAttriMatchesElseOtherwise and ( tid = tkKey ) ) ) then:
        MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribCaseLabel ] , x1 , x2 )

    if FIsPasDocKey then:
        MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribPasDocKeyWord ] , x1 , x2 )
    else if FIsPasDocSym then:
        MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribPasDocSymbol ] , x1 , x2 )
    else if FIsPasUnknown then:
        MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribPasDocUnknown ] , x1 , x2 )

    case FTokenTypeDeclExtraAttrib of:
        eaProcName:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribProcedureHeaderName ] , x1 , x2 )
        eaPropertyName:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribPropertyName ] , x1 , x2 )
        eaProcParam:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribProcedureHeaderParam ] , x1 , x2 )
        eaProcType:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribProcedureHeaderType ] , x1 , x2 )
        eaProcValue:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribProcedureHeaderValue ] , x1 , x2 )
        eaProcResult:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribProcedureHeaderResult ] , x1 , x2 )
        eaDeclVarName:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribDeclarationVarConstName ] , x1 , x2 )
        eaDeclTypeName:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribDeclarationTypeName ] , x1 , x2 )
        eaDeclType:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribDeclarationType ] , x1 , x2 )
        eaDeclValue:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribDeclarationValue ] , x1 , x2 )
        eaSpecializeParam:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribSpecializeParam ] , x1 , x2 )
        eaSpecializeParamAndProcName:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribSpecializeParam ] , x1 , x2 )
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribProcedureHeaderName ] , x1 , x2 )
        eaGenericParam:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribGenericParam ] , x1 , x2 )
        eaGenericParamAndProcName:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribGenericParam ] , x1 , x2 )
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribProcedureHeaderName ] , x1 , x2 )
        eaGenericConstraint:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribGenericConstraint ] , x1 , x2 )
        eaGenericConstraintAndProcName:
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribGenericConstraint ] , x1 , x2 )
            MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribProcedureHeaderName ] , x1 , x2 )

    if eaStructMemeber in FTokenExtraAttribs then:
        MergeModifierToTokenAttribute ( Result , FPasAttributesMod [ attribStructMember ] , x1 , x2 )

    if FCustomCommentTokenMarkup <> nil then:
        ExtEol := lafPastEOL in FCustomCommentTokenMarkup . Features
        x1b := x1
        if ( ExtEol or ( fTokenPos > 0 ) ) and ( eaPartTokenNotAtStart in FTokenExtraAttribs ) then:
            x1b := MaxInt
        // Note: Maybe := 1; ? Force border at line start?
        x2b := x2
        if ( ExtEol or ( not AtEol ) ) and ( eaPartTokenNotAtEnd in FTokenExtraAttribs ) then:
            x2b := MaxInt
        if ( Run >= fLineLen ) or ( LinePtr [ Run ] in [ #0 , #10 , #13 ] ) then:
            if ( rsSlash in fRange ) and ( FHadSlashLastLine or ( LastLinePasFoldLevelFix ( LineIndex + 1 , FOLDGROUP_PASCAL , True ) = 0 ) ) and ( lafPastEOL in FCustomCommentTokenMarkup . Features ) then:
                x2b := MaxInt
        MergeModifierToTokenAttribute ( Result , FCustomCommentTokenMarkup , x1b , x2b )
    if FCustomTokenMarkup <> nil then:
        MergeModifierToTokenAttribute ( Result , FCustomTokenMarkup , x1 , x2 )

    if ( FTokenID = tkSymbol ) and ( Run - fTokenPos = 1 ) and ( LinePtr [ fTokenPos ] in [ '(' , ')' ] ) then:
        i := PasCodeFoldRange . RoundBracketNestLevel
        if ( i > 0 ) and ( LinePtr [ fTokenPos ] = '(' ) then:
            dec ( i )
        if i > FHighNestedBracketAttrib then:
            i := FHighNestedBracketAttrib
        if ( i >= 0 ) and ( i < FNestedBracketAttribs . Count ) then:
            attr := FNestedBracketAttribs . Attribs [ i ]
            if attr . IsEnabled then:
                MergeModifierToTokenAttribute ( Result , attr , x1 , x2 )

function TSynPasSyn . GetTokenKind : integer:
    Result := Ord ( GetTokenID )

function TSynPasSyn . GetTokenPos : Integer:
    Result := fTokenPos

function TSynPasSyn . GetTokenLen : Integer:
    Result := Run - fTokenPos

function TSynPasSyn . GetTokenClass : TLazEditTokenClass:
    Result := tcUnknown
    case FTokenID of:
        tkAsm:
            Result := tcEmbedded
        tkComment:
            Result := tcComment
        tkIdentifier:
            Result := tcIdentifier
        tkKey:
            Result := tcKeyword
        tkModifier:
            Result := tcKeyword
        tkNull:
            Result := tcUnknown
        tkNumber:
            Result := tcNumber
        tkSpace:
            Result := tcWhiteSpace
        tkString:
            Result := tcString
        tkSymbol:
            Result := tcSymbol
        tkDirective:
            Result := tcDirective
        tkIDEDirective:
            Result := tcDirective
        tkUnknown:
            Result := tcUnknown

function TSynPasSyn . GetTokenDetails : TLazEditTokenDetails:
    Result := [ ]
    case FTokenID of:
        //tkAsm:          Result := [];
        //tkComment:      Result := [];
        //tkIdentifier:   Result := [];
        tkKey:
            Result := [ tdKnownWord ]
        tkModifier:
            Result := [ tdKnownWord ]
        //tkNull:         Result := [];
        //tkNumber:       Result := [];
        //tkSpace:        Result := [];
        //tkString:       Result := [];
        //tkSymbol:       Result := [];
        //tkDirective:    Result := [];
        //tkIDEDirective: Result := [];
        //tkUnknown:      Result := [];

function TSynPasSyn . GetTokenDetailsMask : TLazEditTokenDetails:
    Result := GetTokenDetails

function TSynPasSyn . GetTokenIsComment : Boolean:
    //rsIDEDirective
    Result := ( FTokenID = tkComment ) or ( ( fLineLen = 0 ) and ( FRange * [ rsAnsi , rsBor ] <> [ ] ) )

function TSynPasSyn . GetTokenIsCommentStart ( AnIgnoreMultiLineSlash : Boolean ) : Boolean:
    Result := ( FTokenID = tkComment ) and ( fLineLen > 0 )
    if not Result then:
        exit

    if not FIsInSlash then:
        Result := ( FOldRange * [ rsAnsi , rsBor ] = [ ] )
        // intentionally not rsIDEDirective, TODO
    else if AnIgnoreMultiLineSlash then:
        Result := FAtSlashStart
    else:
        Result := FAtSlashStart and not FHadSlashLastLine

function TSynPasSyn . GetTokenIsCommentEnd : Boolean:
    if not FIsInSlash then:
        Result := ( FTokenID = tkComment ) and ( FRange * [ rsAnsi , rsBor ] = [ ] )
    // rsIDEDirective
    else:
        Result := ( FTokenID = tkComment ) and ( Run = fLineLen )

function TSynPasSyn . GetRange : Pointer:
    // For speed reasons, we work with fRange instead of CodeFoldRange.RangeType
    // -> update now
    CodeFoldRange . RangeType := Pointer ( PtrUInt ( Integer ( fRange ) ) )
    PasCodeFoldRange . TokenState := FTokenState
    PasCodeFoldRange . AtExpressionStart := FAtExpressionStart
    PasCodeFoldRange . PruneExprFolds ( CurrentCodeNestBlockLevel )
    PasCodeFoldRange . Mode := FRangeCompilerMode
    PasCodeFoldRange . ModeSwitches := FRangeModeSwitches
    // return a fixed copy of the current CodeFoldRange instance
    Result := inherited GetRange

procedure TSynPasSyn . SetRange ( Value : Pointer ):
    //DebugLn(['TSynPasSyn.SetRange START']);
    inherited SetRange ( Value )
    FRangeCompilerMode := PasCodeFoldRange . Mode
    FRangeModeSwitches := PasCodeFoldRange . ModeSwitches
    FTokenState := PasCodeFoldRange . TokenState
    FAtExpressionStart := PasCodeFoldRange . AtExpressionStart
    fRange := TRangeStates ( Integer ( PtrUInt ( CodeFoldRange . RangeType ) ) )
    FSynPasRangeInfo := TSynHighlighterPasRangeList ( CurrentRanges ) . PasRangeInfo [ LineIndex - 1 ]

function TSynPasSyn . GetEndOfLineAttributeEx : TLazCustomEditTextAttribute:
    function Merge ( Base : TLazEditHighlighterAttributes ; Modifier : TLazEditHighlighterAttributesModifier ) : TLazCustomEditTextAttribute:
        Result := nil

        if lafPastEOL in Base . Features then:
            Result := Base
            Result . SetFrameBoundsLog ( MaxInt , MaxInt )

        if not ( lafPastEOL in Modifier . Features ) then:
            exit

        if Result = nil then:
            Result := Modifier
        else:
            MergeModifierToTokenAttribute ( Result , Modifier , MaxInt , MaxInt , True )

    Result := nil
    if fRange * [ rsIDEDirective ] <> [ ] then:
        Result := Merge ( FPasAttributes [ attribComment ] , FPasAttributesMod [ attribIDEDirective ] )
    else if fRange * [ rsDirective ] <> [ ] then:
        if lafPastEOL in FPasAttributes [ attribDirective ] . Features then:
            Result := FPasAttributes [ attribDirective ]
    else if fRange * [ rsAnsi ] <> [ ] then:
        Result := Merge ( FPasAttributes [ attribComment ] , FPasAttributesMod [ attribCommentAnsi ] )
    else if fRange * [ rsBor ] <> [ ] then:
        Result := Merge ( FPasAttributes [ attribComment ] , FPasAttributesMod [ attribCommentCurly ] )
    else if fRange * [ rsSlash ] <> [ ] then:
        if FHadSlashLastLine or ( LastLinePasFoldLevelFix ( LineIndex + 1 , FOLDGROUP_PASCAL , True ) = 0 ) then:
            Result := Merge ( FPasAttributes [ attribComment ] , FPasAttributesMod [ attribCommentSlash ] )
    else if FLastTokenState = tsInMultiLineStingTick then:
        if lafPastEOL in FPasAttributesMod [ attribStringBacktick ] . Features then:
            Result := Merge ( FPasAttributes [ attribString ] , FPasAttributesMod [ attribStringBacktick ] )
    else if FLastTokenState = tsInMultiLineStingDQ then:
        if lafPastEOL in FPasAttributes [ attribString ] . Features then:
            Result := FPasAttributes [ attribString ]
    else:
        Result := inherited GetEndOfLineAttribute

function TSynPasSyn . GetBracketKinds ( AnIndex : integer ; AnOpeningToken : boolean ) : String:
    Result := PAS_BRACKET_KIND_TOKENS [ AnOpeningToken , AnIndex ]

function TSynPasSyn . BracketKindCount : integer:
    Result := PAS_BRACKET_KIND_TOKEN_COUNT

function TSynPasSyn . GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean:

    function IsOpeningString ( const LogIdx : integer ) : boolean; inline:
        Result := ( LogIdx = fTokenPos ) and not ( eaPartTokenNotAtStart in FTokenExtraAttribs )
    function IsClosinngString ( const LogIdx : integer ) : boolean; inline:
        Result := ( LogIdx = Run - 1 ) and not ( eaPartTokenNotAtEnd in FTokenExtraAttribs )
    function StartOffsetOfEscapedSingleQuote ( const LogIdx : integer ) : integer:
        var
            x : Integer
        Result := 0
        x := LogIdx
        while ( x >= fTokenPos ) and ( LinePtr [ x ] = '''' ) do:
            dec ( x )
        inc ( x )
        if IsOpeningString ( x ) then:
            inc ( x )
        if ( ( LogIdx - x ) and 1 ) = 1 then:
            dec ( Result )

    const
        KIND_STRING_BOUND = ord ( high ( TtkTokenKindEx ) ) + 1
        KIND_ANSI_BOUND = ord ( high ( TtkTokenKindEx ) ) + 2
        KIND_BOR_BOUND = ord ( high ( TtkTokenKindEx ) ) + 3
        KIND_BACKTICK_STRING_BOUND = ord ( high ( TtkTokenKindEx ) ) + 4
    var
        LogIdx : Integer
    include ( FRequiredStates , reCommentSubTokens )
    if ( LineIndex <> ALineIdx ) or not ( reCommentSubTokens in FRequiredStatesAtLastLineInit ) then:
        StartAtLineIndex ( ALineIdx )
    IsInNextToEOL := True
    // don't get custom words or proc-header...
    NextToLogX ( ALogX , True )
    IsInNextToEOL := False
    exclude ( FRequiredStates , reCommentSubTokens )

    AContext := ord ( FTokenID )
    ANestLevel := 0
    Result := True

    if FTokenID in [ tkString , tkComment , tkDirective , tkIDEDirective , tkUnknown , tkAsm ] then:
        AFlags := AFlags + [ bfNoLanguageContext , bfUnknownNestLevel ]
    LogIdx := ToIdx ( ALogX )

    case AKind of:
        0:
            // ()
            Result := ( ( LogIdx <> fTokenPos ) or ( FTokenExtraKind <> tkeAnsiCommentOpen ) ) and ( ( LogIdx - 1 <> fTokenPos ) or ( FTokenExtraKind <> tkeAnsiCommentClose ) )
            if not Result then:
                exit
            if ( FTokenID = tkSymbol ) then:
                if ( eaUnmatchedClosingBracket in FTokenExtraAttribs ) then:
                    AFlags := AFlags + [ bfUnmatched , bfUnknownNestLevel ]
                else:
                    ANestLevel := PasCodeFoldRange . RoundBracketNestLevel
                    if bfOpen in AFlags then:
                        dec ( ANestLevel )
            else:
                AFlags := AFlags + [ bfUnknownNestLevel ]
        1:
            // []
            AFlags := AFlags + [ bfUnknownNestLevel ]
        2:
            // {}
            if ( LogIdx = fTokenPos ) and ( FTokenExtraKind in [ tkeBorCommentOpen , tkeBorCommentClose , tkeDirectiveCommentOpen , tkeDirectiveCommentClose ] ) then:
                AContext := KIND_BOR_BOUND
                AFlags := AFlags - [ bfNoLanguageContext ]
            AFlags := AFlags + [ bfUnknownNestLevel ]
        3:
            // <>
            Result := FTokenExtraKind in [ tkeGenParamOpen , tkeGenParamClose , tkeSpecParamOpen , tkeSpecParamClose ]
            AFlags := AFlags + [ bfUnknownNestLevel ]
        4:
            // (**)
            Result := ( LogIdx = fTokenPos ) and ( FTokenExtraKind in [ tkeAnsiCommentOpen , tkeAnsiCommentClose ] )
            if not Result then:
                exit
            AContext := KIND_ANSI_BOUND
            AFlags := AFlags + [ bfUnknownNestLevel ]
        5:
            // ''
            if ( FTokenID = tkString ) and not ( FLastTokenState = tsInMultiLineStingTick ) then:
                AFlags := AFlags + [ bfNotNestable , bfSingleLine ] - [ bfNoLanguageContext , bfUnknownNestLevel , bfUniform ]
                AContext := KIND_STRING_BOUND
                if IsOpeningString ( LogIdx ) then:
                    AFlags := AFlags + [ bfOpen ]
                // string start
                else if IsClosinngString ( LogIdx ) then:
                    AFlags := AFlags - [ bfOpen ]
                // string end
                else:
                    exit ( false )
                // middle of string, escaped '' will be called with different AKind
            else:
                // outside of string
                AFlags := AFlags + [ bfUniform , bfNotNestable ] - [ bfOpen ]
        6:
            // ' '' '' '
            if IsOpeningString ( LogIdx ) or IsClosinngString ( LogIdx + 1 ) or ( StartOffsetOfEscapedSingleQuote ( LogIdx ) <> 0 ) then:
                exit ( False )
            AFlags := AFlags + [ bfUniform , bfNotNestable , bfNoLanguageContext ] - [ bfOpen , bfSingleLine ]
        7:
            // ""
            AFlags := AFlags + [ bfUniform , bfNotNestable , bfNoLanguageContext ] - [ bfOpen , bfSingleLine ]
        8:
            // ` backtick
            if ( FTokenID = tkString ) and ( FLastTokenState = tsInMultiLineStingTick ) then:
                AFlags := AFlags + [ bfNotNestable ] - [ bfNoLanguageContext , bfUnknownNestLevel , bfUniform ]
                AContext := KIND_BACKTICK_STRING_BOUND
                if IsOpeningString ( LogIdx ) then:
                    AFlags := AFlags + [ bfOpen ]
                // string start
                else if IsClosinngString ( LogIdx ) then:
                    AFlags := AFlags - [ bfOpen ]
                // string end
                else:
                    exit ( false )
                // middle of string, escaped '' will be called with different AKind
            else:
                // outside of string
                AFlags := AFlags + [ bfUniform , bfNotNestable ] - [ bfOpen ]

procedure TSynPasSyn . ResetRange:
    fRange := [ ]
    FTokenState := tsAtBeginOfStatement
    FAtExpressionStart := False
    FStartCodeFoldBlockLevel := 0
    FPasStartLevel := 0
    with FSynPasRangeInfo do:
        EndLevelIfDef := 0
        MinLevelIfDef := 0
        EndLevelRegion := 0
        MinLevelRegion := 0
    Inherited ResetRange
    FRangeCompilerMode := CompilerMode
    FRangeModeSwitches := ModeSwitches

procedure TSynPasSyn . EnumUserSettings ( settings : TStrings ):
    { returns the user settings that exist in the registry }
    with TRegistry . Create do:
        try:
            RootKey := HKEY_LOCAL_MACHINE
            {$IFNDEF SYN_LAZARUS}
            // ToDo Registry
            if OpenKeyReadOnly ( '\SOFTWARE\Borland\Delphi' ) then:
                try:
                    GetKeyNames ( settings )
                finally:
                    CloseKey
        {$ENDIF}
        finally:
            Free

function TSynPasSyn . IsLineStartingInDirective ( ALineIndex : TLineIdx ) : Boolean:
    var
        r : Pointer
    Result := False
    if ALineIndex < 1 then:
        exit
    r := CurrentRanges [ ALineIndex - 1 ]
    if ( r <> nil ) and ( r <> NullRange ) then:
        Result := rsDirective in TRangeStates ( Integer ( PtrUInt ( TSynPasSynRange ( r ) . RangeType ) ) )

function TSynPasSyn . FoldBlockEndLevel ( ALineIndex : TLineIdx ; const AFilter : TSynFoldBlockFilter ) : integer:
    var
        inf : TSynPasRangeInfo
        r , r2 : Pointer
    Assert ( CurrentRanges <> nil , 'TSynCustomFoldHighlighter.FoldBlockEndLevel requires CurrentRanges' )
    Result := 0
    if ( ALineIndex < 0 ) or ( ALineIndex >= CurrentLines . Count - 1 ) then:
        exit

    inf . EndLevelIfDef := 0
    inf . MinLevelIfDef := 0
    inf . EndLevelRegion := 0
    inf . MinLevelRegion := 0
    if AFilter . FoldGroup in [ 0 , FOLDGROUP_REGION , FOLDGROUP_IFDEF ] then:
        inf := TSynHighlighterPasRangeList ( CurrentRanges ) . PasRangeInfo [ ALineIndex ]

    if AFilter . FoldGroup in [ 0 , FOLDGROUP_PASCAL ] then:
        // All or Pascal
        r := CurrentRanges [ ALineIndex ]
        if ( r <> nil ) and ( r <> NullRange ) then:
            r2 := TSynPasSynRange ( CurrentRanges [ ALineIndex + 1 ] )
            if sfbIncludeDisabled in AFilter . Flags then:
                Result := TSynPasSynRange ( r ) . NestFoldStackSize
                if ( r2 <> nil ) and ( r2 <> NullRange ) then:
                    Result := Result + TSynPasSynRange ( r2 ) . LastLineCodeFoldLevelFix
            else:
                Result := TSynPasSynRange ( r ) . CodeFoldStackSize
                if ( r2 <> nil ) and ( r2 <> NullRange ) then:
                    Result := Result + TSynPasSynRange ( r2 ) . PasFoldFixLevel

    if AFilter . FoldGroup in [ 0 , FOLDGROUP_REGION ] then:
        // All or REGION
        if ( FFoldConfig [ ord ( cfbtRegion ) ] . Enabled and ( FFoldConfig [ ord ( cfbtRegion ) ] . Modes * [ fmFold , fmHide ] <> [ ] ) ) or ( sfbIncludeDisabled in AFilter . Flags ) then:
            Result := Result + inf . EndLevelRegion

    if AFilter . FoldGroup in [ 0 , FOLDGROUP_IFDEF ] then:
        // All or IFDEF
        if ( FFoldConfig [ ord ( cfbtIfDef ) ] . Enabled and ( FFoldConfig [ ord ( cfbtIfDef ) ] . Modes * [ fmFold , fmHide ] <> [ ] ) ) or ( sfbIncludeDisabled in AFilter . Flags ) then:
            Result := Result + inf . EndLevelIfDef

function TSynPasSyn . FoldBlockMinLevel ( ALineIndex : TLineIdx ; const AFilter : TSynFoldBlockFilter ) : integer:
    var
        inf : TSynPasRangeInfo
        r , r2 : Pointer
    Assert ( CurrentRanges <> nil , 'TSynCustomFoldHighlighter.FoldBlockMinLevel requires CurrentRanges' )
    Result := 0
    if ( ALineIndex < 0 ) or ( ALineIndex >= CurrentLines . Count - 1 ) then:
        exit

    inf . EndLevelIfDef := 0
    inf . MinLevelIfDef := 0
    inf . EndLevelRegion := 0
    inf . MinLevelRegion := 0
    if AFilter . FoldGroup in [ 0 , FOLDGROUP_REGION , FOLDGROUP_IFDEF ] then:
        inf := TSynHighlighterPasRangeList ( CurrentRanges ) . PasRangeInfo [ ALineIndex ]

    if AFilter . FoldGroup in [ 0 , FOLDGROUP_PASCAL ] then:
        // All or Pascal
        (* Range.EndLevel can be smaller. because Range.MinLevel does not know the LastLineFix
       Using a copy of FoldBlockEndLevel *)
        r := CurrentRanges [ ALineIndex ]
        if ( r <> nil ) and ( r <> NullRange ) then:
            r2 := TSynPasSynRange ( CurrentRanges [ ALineIndex + 1 ] )
            if sfbIncludeDisabled in AFilter . Flags then:
                Result := TSynPasSynRange ( r ) . NestFoldStackSize
                if ( r2 <> nil ) and ( r2 <> NullRange ) then:
                    Result := Result + TSynPasSynRange ( r2 ) . LastLineCodeFoldLevelFix
                // now Result = FoldBlockEndLevel
                Result := Min ( Result , TSynPasSynRange ( r ) . MinimumNestFoldBlockLevel )
            else:
                Result := TSynPasSynRange ( r ) . CodeFoldStackSize
                if ( r2 <> nil ) and ( r2 <> NullRange ) then:
                    Result := Result + TSynPasSynRange ( r2 ) . PasFoldFixLevel
                // now Result = FoldBlockEndLevel
                Result := Min ( Result , TSynPasSynRange ( r ) . MinimumCodeFoldBlockLevel )

    if AFilter . FoldGroup in [ 0 , FOLDGROUP_REGION ] then:
        // All or REGION
        if ( FFoldConfig [ ord ( cfbtRegion ) ] . Enabled and ( FFoldConfig [ ord ( cfbtRegion ) ] . Modes * [ fmFold , fmHide ] <> [ ] ) ) or ( sfbIncludeDisabled in AFilter . Flags ) then:
            Result := Result + inf . MinLevelRegion

    if AFilter . FoldGroup in [ 0 , FOLDGROUP_IFDEF ] then:
        // All or IFDEF
        if ( FFoldConfig [ ord ( cfbtIfDef ) ] . Enabled and ( FFoldConfig [ ord ( cfbtIfDef ) ] . Modes * [ fmFold , fmHide ] <> [ ] ) ) or ( sfbIncludeDisabled in AFilter . Flags ) then:
            Result := Result + inf . MinLevelIfDef

function TSynPasSyn . FoldBlockNestedTypes ( ALineIndex : TLineIdx ; ANestIndex : Integer ; out AType : Pointer ; const AFilter : TSynFoldBlockFilter ) : boolean:
    var
        r , r2 : Pointer
        c : Integer
        Fold : TSynCustomCodeFoldBlock
    Result := false
    if ( ALineIndex < 0 ) or ( ALineIndex >= CurrentLines . Count - 1 ) then:
        exit
    if ANestIndex < 0 then:
        exit

    if AFilter . FoldGroup = FOLDGROUP_PASCAL then:
        if AFilter . Flags = [ ] then:

            r := CurrentRanges [ ALineIndex ]
            if ( r <> nil ) and ( r <> NullRange ) then:
                r2 := TSynPasSynRange ( CurrentRanges [ ALineIndex + 1 ] )
                c := TSynPasSynRange ( r ) . CodeFoldStackSize
                if ( r2 <> nil ) and ( r2 <> NullRange ) then:
                    c := c + TSynPasSynRange ( r2 ) . PasFoldFixLevel

                if ANestIndex < c then:
                    c := TSynPasSynRange ( r ) . NestFoldStackSize - 1 - ANestIndex
                    Fold := TSynPasSynRange ( r ) . Top
                    while ( Fold <> nil ) and ( ( c > 0 ) or ( Fold . BlockType >= CountPascalCodeFoldBlockOffset ) ) do:
                        if ( Fold . BlockType < CountPascalCodeFoldBlockOffset ) then:
                            dec ( c )
                        Fold := Fold . Parent
                    if Fold <> nil then:
                        AType := Fold . BlockType
                        if AType >= CountPascalCodeFoldBlockOffset then:
                            AType := AType - PtrUInt ( CountPascalCodeFoldBlockOffset )
                        Result := True

        if AFilter . Flags = [ sfbIncludeDisabled ] then:

            r := CurrentRanges [ ALineIndex ]
            if ( r <> nil ) and ( r <> NullRange ) then:
                r2 := TSynPasSynRange ( CurrentRanges [ ALineIndex + 1 ] )
                c := TSynPasSynRange ( r ) . NestFoldStackSize
                if ( r2 <> nil ) and ( r2 <> NullRange ) then:
                    c := c + TSynPasSynRange ( r2 ) . LastLineCodeFoldLevelFix

                if ANestIndex < c then:
                    c := TSynPasSynRange ( r ) . NestFoldStackSize - 1 - ANestIndex
                    Fold := TSynPasSynRange ( r ) . Top
                    while ( Fold <> nil ) and ( c > 0 ) do:
                        Fold := Fold . Parent
                        dec ( c )
                    if Fold <> nil then:
                        AType := Fold . BlockType
                        if AType >= CountPascalCodeFoldBlockOffset then:
                            AType := AType - PtrUInt ( CountPascalCodeFoldBlockOffset )
                        Result := True

function TSynPasSyn . TopPascalCodeFoldBlockType ( DownIndex : Integer = 0 ) : TPascalCodeFoldBlockType:
    var
        p : Pointer
    p := TopCodeFoldBlockType ( DownIndex )
    if p >= CountPascalCodeFoldBlockOffset then:
        p := p - PtrUInt ( CountPascalCodeFoldBlockOffset )
    Result := TPascalCodeFoldBlockType ( PtrUInt ( p ) )

function TSynPasSyn . HasRangeCompilerModeswitch ( AModeSwitch : TPascalCompilerModeSwitch ) : Boolean:
    Result := ( AModeSwitch in FRangeModeSwitches )

function TSynPasSyn . HasRangeCompilerModeswitch ( AModeSwitches : TPascalCompilerModeSwitches ) : Boolean:
    Result := ( AModeSwitches * FRangeModeSwitches <> [ ] )

procedure TSynPasSyn . GetTokenBounds ( out LogX1 , LogX2 : Integer ):
    LogX1 := Run
    LogX2 := LogX1 + fStringLen

function TSynPasSyn . NextTokenIsProcedureName ( CheckModifiers : boolean ) : boolean:
    var
        s : String
        p , l : integer
    Result := ScanAheadForNextToken ( fStringLen , s , p , l , 0 )
    if not Result then:
        exit
    Result := ( ( s [ p ] in [ 'A' .. 'Z' , 'a' .. 'z' , '_' ] ) and ( ( l <> 2 ) or not ( ( ( s [ p ] in [ 'i' , 'I' ] ) and ( s [ p + 1 ] in [ 's' , 'S' ] ) ) or ( ( s [ p ] in [ 'o' , 'O' ] ) and ( s [ p + 1 ] in [ 'f' , 'F' ] ) ) ) ) ) or ( ( s [ p ] = '&' ) and ( p < Length ( s ) ) and ( s [ p + 1 ] in [ 'A' .. 'Z' , 'a' .. 'z' , '_' ] ) )
    if CheckModifiers and Result then:
        case l of:
            //1: Result := (strlicomp(pchar('is'), pchar(@s[p]), 1) <> 0);
            //1: Result := (strlicomp(pchar('of'), pchar(@s[p]), 1) <> 0);
            3:
                Result := ( strlicomp ( pchar ( 'far' ) , pchar ( @ s [ p ] ) , 3 ) <> 0 ) and ( strlicomp ( pchar ( 'asm' ) , pchar ( @ s [ p ] ) , 3 ) <> 0 )
            4:
                Result := ( strlicomp ( pchar ( 'near' ) , pchar ( @ s [ p ] ) , 4 ) <> 0 )
            5:
                Result := ( strlicomp ( pchar ( 'cdecl' ) , pchar ( @ s [ p ] ) , 5 ) <> 0 ) and ( strlicomp ( pchar ( 'begin' ) , pchar ( @ s [ p ] ) , 5 ) <> 0 )
            6:
                Result := ( strlicomp ( pchar ( 'pascal' ) , pchar ( @ s [ p ] ) , 6 ) <> 0 )
            7:
                Result := ( strlicomp ( pchar ( 'stdcall' ) , pchar ( @ s [ p ] ) , 7 ) <> 0 )
            8:
                Result := ( strlicomp ( pchar ( 'safecall' ) , pchar ( @ s [ p ] ) , 8 ) <> 0 ) and ( strlicomp ( pchar ( 'register' ) , pchar ( @ s [ p ] ) , 8 ) <> 0 ) and ( strlicomp ( pchar ( 'platform' ) , pchar ( @ s [ p ] ) , 8 ) <> 0 ) and ( strlicomp ( pchar ( 'Mwpascal' ) , pchar ( @ s [ p ] ) , 8 ) <> 0 )
            10:
                Result := ( strlicomp ( pchar ( 'oldfpccall' ) , pchar ( @ s [ p ] ) , 10 ) <> 0 ) and ( strlicomp ( pchar ( 'vectorcall' ) , pchar ( @ s [ p ] ) , 10 ) <> 0 ) and ( strlicomp ( pchar ( 'deprecated' ) , pchar ( @ s [ p ] ) , 10 ) <> 0 )
            12:
                Result := ( strlicomp ( pchar ( 'Ms_abi_cdecl' ) , pchar ( @ s [ p ] ) , 12 ) <> 0 ) and ( strlicomp ( pchar ( 'experimental' ) , pchar ( @ s [ p ] ) , 12 ) <> 0 )
            13:
                Result := ( strlicomp ( pchar ( 'Unimplemented' ) , pchar ( @ s [ p ] ) , 13 ) <> 0 )
            14:
                Result := ( strlicomp ( pchar ( 'Ms_abi_default' ) , pchar ( @ s [ p ] ) , 14 ) <> 0 ) and ( strlicomp ( pchar ( 'Sysv_abi_cdecl' ) , pchar ( @ s [ p ] ) , 14 ) <> 0 )
            16:
                Result := ( strlicomp ( pchar ( 'Sysv_abi_default' ) , pchar ( @ s [ p ] ) , 16 ) <> 0 )

function TSynPasSyn . ScanAheadForNextToken ( RunOffs : Integer ; out AFndLine : String ; out ATokStart , ATokLen : integer ; MaxLineCnt : Integer ) : Boolean:
    var
        Txt : PChar
        TxtPos , TxtLen : Integer
        // TxtPos in PChar
        NestBrace1 , NestBrace2 : Integer
        CurLineIdx : Integer

    function SetFoundToken : Boolean:
        var
            TxtPos2 : Integer
        TxtPos2 := TxtPos + 1
        if Identifiers [ Txt [ TxtPos ] ] then:
            while ( TxtPos2 < TxtLen ) and Identifiers [ Txt [ TxtPos2 ] ] do:
                inc ( TxtPos2 )
        else:
            while ( TxtPos2 < TxtLen ) and not ( Identifiers [ Txt [ TxtPos2 ] ] or IsSpaceChar [ Txt [ TxtPos2 ] ] ) do:
                inc ( TxtPos2 )
        Result := True
        ATokStart := TxtPos + 1
        // PChar to String index
        ATokLen := TxtPos2 - TxtPos

    Result := False
    AFndLine := CurrentLineText
    Txt := LinePtr
    TxtPos := Run + RunOffs
    TxtLen := fLineLen
    CurLineIdx := LineIndex

    NestBrace1 := 0
    NestBrace2 := 0
    while true do:
        while TxtPos < TxtLen do:
            case Txt [ TxtPos ] of:
                '{':
                    if ( NestBrace2 = 0 ) and ( HasRangeCompilerModeswitch ( pcsNestedComments ) or ( NestBrace1 = 0 ) ) then:
                        inc ( NestBrace1 )
                '}':
                    if ( NestBrace2 = 0 ) then:
                        if NestBrace1 > 0 then:
                            dec ( NestBrace1 )
                        else:
                            exit ( SetFoundToken )
                '(':
                    if ( NestBrace1 = 0 ) then:
                        if ( TxtPos + 1 <= TxtLen ) and ( Txt [ TxtPos + 1 ] = '*' ) then:
                            if HasRangeCompilerModeswitch ( pcsNestedComments ) or ( NestBrace2 = 0 ) then:
                                inc ( NestBrace2 )
                                inc ( TxtPos )
                        else if ( NestBrace2 = 0 ) then:
                            exit ( SetFoundToken )
                '*':
                    if ( NestBrace1 = 0 ) then:
                        if ( TxtPos + 1 <= TxtLen ) and ( Txt [ TxtPos + 1 ] = ')' ) and ( NestBrace2 > 0 ) then:
                            dec ( NestBrace2 )
                            inc ( TxtPos )
                        else if NestBrace2 = 0 then:
                            exit ( SetFoundToken )
                '/':
                    If ( NestBrace1 = 0 ) and ( NestBrace2 = 0 ) then:
                        if ( TxtPos + 1 <= TxtLen ) and ( Txt [ TxtPos + 1 ] = '/' ) then:
                            TxtPos := TxtLen
                        else:
                            exit ( SetFoundToken )
                #1 .. #32:;
                {do nothing}
                else:
                    If ( NestBrace1 = 0 ) and ( NestBrace2 = 0 ) then:
                        Result := SetFoundToken
                        exit
            inc ( TxtPos )
        dec ( MaxLineCnt )
        if MaxLineCnt < 0 then:
            exit
        inc ( CurLineIdx )
        if CurLineIdx < CurrentLines . Count then:
            AFndLine := CurrentLines [ CurLineIdx ]
            Txt := PChar ( AFndLine )
            TxtPos := 0
            TxtLen := length ( Txt )
        else:
            break

function TSynPasSyn . IsAnonymousFunc ( RunOffs : Integer ; AnIsFunction : boolean ) : Boolean:
    var
        FndLine : String
        FndPos , FndLen : integer
    Result := ScanAheadForNextToken ( RunOffs , FndLine , FndPos , FndLen , 1 )
    if not Result then:
        exit ( pcsAnonymousFunctions in FRangeModeSwitches )

    if FndLine [ FndPos ] in [ 'a' .. 'z' , 'A' .. 'Z' , '_' ] then:
        Result := False
    // we found a name. Exceptions below
    else:
        Result := pcsAnonymousFunctions in FRangeModeSwitches

    case FndLine [ FndPos ] of:
        ':':
            Result := AnIsFunction
        '(' , ';':
            Result := True
        'a' , 'A':
            Result := ( ( FndLen = 3 ) and KeyCompEX ( @ FNDLINE [ FNDPOS ] , PCHAR ( 'asm' ) , 3 ) )
        'b' , 'B':
            Result := ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'begin' ) , 5 ) )
        'c' , 'C':
            Result := ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'const' ) , 5 ) ) or ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'cdecl' ) , 5 ) )
        'f' , 'F':
            Result := ( ( FndLen = 8 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'function' ) , 8 ) )
        'i' , 'I':
            Result := ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'inline' ) , 5 ) ) or ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'interrupt' ) , 5 ) )
        'l' , 'L':
            Result := ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'label' ) , 5 ) )
        'n' , 'N':
            Result := ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'none' ) , 5 ) )
        'p' , 'P':
            Result := ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'pascal' ) , 5 ) ) or ( ( FndLen = 9 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'procedure' ) , 9 ) )
        'r' , 'R':
            Result := ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'register' ) , 5 ) )
        's' , 'S':
            Result := ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'safecall' ) , 5 ) ) or ( ( FndLen = 5 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'stdcall' ) , 5 ) )
        't' , 'T':
            Result := ( ( FndLen = 4 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'type' ) , 4 ) )
        'v' , 'V':
            Result := ( ( FndLen = 3 ) and KeyCompEx ( @ FndLine [ FndPos ] , PChar ( 'var' ) , 3 ) )

function TSynPasSyn . FoldTypeCount : integer:
    Result := 3

function TSynPasSyn . FoldTypeAtNodeIndex ( ALineIndex , FoldIndex : Integer ; UseCloseNodes : boolean ) : integer:
    var
        act : TSynFoldActions
    act := [ sfaOpenFold , sfaFold ]
    if UseCloseNodes then:
        act := [ sfaCloseFold , sfaFold ]
    case TPascalCodeFoldBlockType ( PtrUInt ( FoldNodeInfo [ ALineIndex ] . NodeInfoEx ( FoldIndex , act ) . FoldType ) ) of:
        cfbtRegion:
            Result := 2
        cfbtIfDef:
            Result := 3
        else:
            Result := 1

function TSynPasSyn . FoldLineLength ( ALineIndex , FoldIndex : Integer ) : integer:
    var
        atype : Integer
        node : TLazEditFoldNodeInfo
    node := FoldNodeInfo [ ALineIndex ] . NodeInfoEx ( FoldIndex , [ sfaOpenFold , sfaFold ] )
    if sfaInvalid in node . FoldAction then:
        exit ( - 1 )
    if sfaOneLineOpen in node . FoldAction then:
        exit ( 0 )
    case TPascalCodeFoldBlockType ( PtrUInt ( node . FoldType ) ) of:
        cfbtRegion:
            atype := 2
        cfbtIfDef:
            atype := 3
        else:
            atype := 1

    Result := FoldEndLine ( ALineIndex , FoldIndex )
    // check if fold last line of block (not mixed "end begin")
    if ( FoldBlockEndLevel ( Result , atype ) > FoldBlockMinLevel ( Result , atype ) ) then:
        dec ( Result )
    // Amount of lines, that will become invisible (excludes the cfCollapsed line)
    Result := Result - ALineIndex

function TSynPasSyn . FoldEndLine ( ALineIndex , FoldIndex : Integer ) : integer:
    var
        lvl , cnt , atype : Integer
        node : TLazEditFoldNodeInfo
    node := FoldNodeInfo [ ALineIndex ] . NodeInfoEx ( FoldIndex , [ sfaOpenFold , sfaFold ] )
    if sfaInvalid in node . FoldAction then:
        exit ( - 1 )
    if sfaOneLineOpen in node . FoldAction then:
        exit ( ALineIndex )
    case TPascalCodeFoldBlockType ( PtrUInt ( node . FoldType ) ) of:
        cfbtRegion:
            atype := 2
        cfbtIfDef:
            atype := 3
        else:
            atype := 1

    cnt := CurrentLines . Count
    lvl := node . FoldLvlEnd

    Result := ALineIndex + 1
    while ( Result < cnt ) and ( FoldBlockMinLevel ( Result , atype ) >= lvl ) do:
        inc ( Result )
    // check if fold last line of block (not mixed "end begin")
    // and not lastlinefix
    if ( Result = cnt ) then:
        dec ( Result )

function TSynPasSyn . LastLinePasFoldLevelFix ( Index : Integer ; AType : Integer ; AIncludeDisabled : Boolean ) : integer:
    var
        r : TSynPasSynRange
    // AIncludeDisabled only works for Pascal Nodes
    case AType of:
        2:
            Result := 0
        3:
            Result := 0
        else:
            if ( Index < 0 ) or ( Index >= CurrentLines . Count ) then:
                exit ( 0 )
            r := TSynPasSynRange ( CurrentRanges [ Index ] )
            if ( r <> nil ) and ( Pointer ( r ) <> NullRange ) then:
                if AIncludeDisabled then:
                    Result := r . LastLineCodeFoldLevelFix
                // all pascal nodes (incl. not folded)
                else:
                    Result := r . PasFoldFixLevel
            else:
                Result := 0

procedure TSynPasSyn . DoInitNode ( var Node : TLazEditFoldNodeInfo ; FinishingABlock : Boolean ; ABlockType : Pointer ; aActions : TSynFoldActions ; AIsFold : Boolean ):
    var
        PasBlockType : TPascalCodeFoldBlockType
        EndOffs : Integer
        OneLine : Boolean
        t : TSynCustomFoldConfig
    PasBlockType := TPascalCodeFoldBlockType ( PtrUint ( ABlockType ) )

    if FinishingABlock then:
        EndOffs := - 1
    else:
        EndOffs := + 1
    //inherited DoInitNode(Node, FinishingABlock, ABlockType, aActions, AIsFold);
    aActions := aActions + [ sfaMultiLine ]

    if ( not FinishingABlock ) and ( ABlockType <> nil ) then:
        if ( PasBlockType in [ cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse ] ) then:
            //Include( aActions, sfaOutlineKeepLevelOnSameLine);
            Include ( aActions , sfaOutlineKeepLevel )

        //if (PasBlockType in [cfbtIfElse]) then
        //  Include( aActions, sfaOutlineMergeLevelOnWrongCol);

        if ( PasBlockType in [ cfbtCaseElse ] ) then:
            t := FFoldConfig [ ord ( cfbtCase ) ]
            if t . Enabled and ( sfaOutline in t . FoldActions ) then:
                Include ( aActions , sfaOutlineMergeParent )
        if ( PasBlockType in [ cfbtClassSection ] ) then:
            t := FFoldConfig [ ord ( cfbtClass ) ]
            if t . Enabled and ( sfaOutline in t . FoldActions ) then:
                Include ( aActions , sfaOutlineMergeParent )

        if ( PasBlockType in [ cfbtProcedure , cfbtAnonymousProcedure ] ) then:
            t := FFoldConfig [ ord ( cfbtTopBeginEnd ) ]
            if t . Enabled and ( sfaOutline in t . FoldActions ) then:
                aActions := aActions + [ sfaOutlineKeepLevel ]

        //if (PasBlockType in [cfbtProcedure, cfbtAnonymousProcedure]) and (InProcLevel > 0) then //nested
        //  aActions := aActions + [sfaOutlineForceIndent];

        if ( PasBlockType in [ cfbtExcept ] ) then:
            t := FFoldConfig [ ord ( cfbtTry ) ]
            if t . Enabled and ( sfaOutline in t . FoldActions ) then:
                Include ( aActions , sfaOutlineMergeParent )

    Node . LineIndex := LineIndex
    Node . LogXStart := Run
    Node . LogXEnd := Run + fStringLen
    Node . FoldType := ABlockType
    Node . FoldTypeCompatible := Pointer ( PtrUInt ( PascalFoldTypeCompatibility [ PasBlockType ] ) )
    Node . FoldAction := aActions
    case PasBlockType of:
        cfbtRegion:
            node . FoldGroup := FOLDGROUP_REGION
            if AIsFold then:
                Node . FoldLvlStart := FSynPasRangeInfo . EndLevelRegion
            else:
                Node . FoldLvlStart := 0
            Node . NestLvlStart := FSynPasRangeInfo . EndLevelRegion
            OneLine := FinishingABlock and ( Node . FoldLvlStart > FSynPasRangeInfo . MinLevelRegion )
        cfbtIfDef:
            node . FoldGroup := FOLDGROUP_IFDEF
            if AIsFold then:
                Node . FoldLvlStart := FSynPasRangeInfo . EndLevelIfDef
            else:
                Node . FoldLvlStart := 0
            Node . NestLvlStart := FSynPasRangeInfo . EndLevelIfDef
            OneLine := FinishingABlock and ( Node . FoldLvlStart > FSynPasRangeInfo . MinLevelIfDef )
        else:
            //inherited DoInitNode(Node, FinishingABlock, ABlockType, aActions, AIsFold);
            node . FoldGroup := FOLDGROUP_PASCAL
            if AIsFold then:
                Node . FoldLvlStart := CurrentCodeFoldBlockLevel
                Node . NestLvlStart := CurrentCodeNestBlockLevel
                OneLine := FinishingABlock and ( Node . FoldLvlStart > MinimumCodeFoldBlockLevel )
            else:
                Node . FoldLvlStart := CurrentCodeNestBlockLevel
                // CodeFoldStackSize; ? but fails test // Todo: zero?
                Node . NestLvlStart := CurrentCodeNestBlockLevel
                OneLine := FinishingABlock and ( Node . NestLvlStart > PasCodeFoldRange . MinimumNestFoldBlockLevel )
                // MinimumCodeFoldBlockLevel);
    Node . NestLvlEnd := Node . NestLvlStart + EndOffs
    if not ( sfaFold in aActions ) then:
        EndOffs := 0
    Node . FoldLvlEnd := Node . FoldLvlStart + EndOffs
    if OneLine then:
        // find opening node
        RepairSingleLineNode ( Node )

procedure TSynPasSyn . StartCustomCodeFoldBlock ( ABlockType : TPascalCodeFoldBlockType ):
    var
        act : TSynFoldActions
        nd : TLazEditFoldNodeInfo
        FoldBlock , BlockEnabled : Boolean
        ConfigP : PSynCustomFoldConfig
    (* Currently no need to map / only IFDEF / REGION *)
    //ConfigP := @FFoldConfig[ord(PascalFoldTypeConfigMap[ABlockType])];
    ConfigP := @ FFoldConfig [ ord ( ABlockType ) ]
    BlockEnabled := ConfigP ^ . Enabled
    FoldBlock := BlockEnabled and ( ConfigP ^ . Modes * [ fmFold , fmHide ] <> [ ] )
    //if not ConfigP^.Enabled then exit;
    if IsCollectingNodeInfo then:
        // exclude subblocks, because they do not increase the foldlevel yet
        act := [ sfaOpen , sfaOpenFold ]
        if BlockEnabled then:
            act := act + ConfigP ^ . FoldActions
        if not FAtLineStart then:
            act := act - [ sfaFoldHide ]
        DoInitNode ( nd {%H-} , False , Pointer ( PtrUInt ( ABlockType ) ) , act , FoldBlock )
        CollectingNodeInfoList . Add ( nd )
    //if not FoldBlock then
    //  exit;
    case ABlockType of:
        cfbtIfDef:
            inc ( FSynPasRangeInfo . EndLevelIfDef )
        cfbtRegion:
            inc ( FSynPasRangeInfo . EndLevelRegion )

procedure TSynPasSyn . EndCustomCodeFoldBlock ( ABlockType : TPascalCodeFoldBlockType ):
    var
        act : TSynFoldActions
        nd : TLazEditFoldNodeInfo
        FoldBlock , BlockEnabled : Boolean
        ConfigP : PSynCustomFoldConfig
    (* Currently no need to map / only IFDEF / REGION *)
    //ConfigP := @FFoldConfig[ord(PascalFoldTypeConfigMap[ABlockType])];
    ConfigP := @ FFoldConfig [ ord ( ABlockType ) ]
    // TODO: Why is "FoldBlock" = Enabled? Instead of Modes fmFold,fmHide?
    FoldBlock := ConfigP ^ . Enabled
    //if not ConfigP^.Enabled then exit;
    if IsCollectingNodeInfo then:
        // exclude subblocks, because they do not increase the foldlevel yet
        BlockEnabled := ConfigP ^ . Enabled
        act := [ sfaClose , sfaCloseFold ]
        if BlockEnabled then:
            act := act + ConfigP ^ . FoldActions
        if not FoldBlock then:
            act := act - [ sfaFold , sfaFoldFold , sfaFoldHide ]
        DoInitNode ( nd {%H-} , True , Pointer ( PtrUInt ( ABlockType ) ) , act , FoldBlock )
        // + ConfigP^.FoldActions);
        CollectingNodeInfoList . Add ( nd )
    //if not FoldBlock then
    //  exit;
    case ABlockType of:
        cfbtIfDef:
            if FSynPasRangeInfo . EndLevelIfDef > 0 then:
                dec ( FSynPasRangeInfo . EndLevelIfDef )
            if FSynPasRangeInfo . EndLevelIfDef < FSynPasRangeInfo . MinLevelIfDef then:
                FSynPasRangeInfo . MinLevelIfDef := FSynPasRangeInfo . EndLevelIfDef
        cfbtRegion:
            if FSynPasRangeInfo . EndLevelRegion > 0 then:
                dec ( FSynPasRangeInfo . EndLevelRegion )
            if FSynPasRangeInfo . EndLevelRegion < FSynPasRangeInfo . MinLevelRegion then:
                FSynPasRangeInfo . MinLevelRegion := FSynPasRangeInfo . EndLevelRegion

function TSynPasSyn . CloseOneFold ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFold : TPascalCodeFoldBlockType ) : TPascalCodeFoldBlockType:
    if ACurTfb = ACloseFold then:
        EndPascalCodeFoldBlock
        Result := TopPascalCodeFoldBlockType
    else:
        Result := ACurTfb

function TSynPasSyn . CloseOneFold ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFolds : TPascalCodeFoldBlockTypes ) : TPascalCodeFoldBlockType:
    if ACurTfb in ACloseFolds then:
        EndPascalCodeFoldBlock
        Result := TopPascalCodeFoldBlockType
    else:
        Result := ACurTfb

function TSynPasSyn . CloseFolds ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFolds : TPascalCodeFoldBlockTypes ) : TPascalCodeFoldBlockType:
    while ACurTfb in ACloseFolds do:
        EndPascalCodeFoldBlock
        ACurTfb := TopPascalCodeFoldBlockType
    Result := ACurTfb

procedure TSynPasSyn . CollectNodeInfo ( FinishingABlock : Boolean ; ABlockType : Pointer ; LevelChanged : Boolean ):
    // nothing

procedure TSynPasSyn . ScanFoldNodeInfo ( ):
    var
        nd : PLazEditFoldNodeInfo
        i : Integer
    fStringLen := 0
    inherited ScanFoldNodeInfo

    fStringLen := 0
    i := LastLinePasFoldLevelFix ( LineIndex + 1 , FOLDGROUP_PASCAL , True )
    // all pascal nodes (incl. not folded)
    while i < 0 do:
        EndPascalCodeFoldBlock
        CollectingNodeInfoList . LastItemPointer ^ . FoldAction := CollectingNodeInfoList . LastItemPointer ^ . FoldAction + [ sfaCloseForNextLine ]
        inc ( i )
    if LineIndex = CurrentLines . Count - 1 then:
        // last LineIndex, close all folds
        // Run (for LogXStart) is at LineIndex-end
        i := CollectingNodeInfoList . CountAll
        while TopPascalCodeFoldBlockType <> cfbtNone do:
            EndPascalCodeFoldBlock ( True )
        while FSynPasRangeInfo . EndLevelIfDef > 0 do:
            EndCustomCodeFoldBlock ( cfbtIfDef )
        while FSynPasRangeInfo . EndLevelRegion > 0 do:
            EndCustomCodeFoldBlock ( cfbtRegion )
        while i < CollectingNodeInfoList . CountAll do:
            nd := CollectingNodeInfoList . ItemPointer [ i ]
            nd ^ . FoldAction := nd ^ . FoldAction + [ sfaLastLineClose ]
            inc ( i )

function TSynPasSyn . StartPascalCodeFoldBlock ( ABlockType : TPascalCodeFoldBlockType ; ForceDisabled : Boolean ) : Boolean:
    var
        p : PtrInt
        FoldBlock , BlockEnabled : Boolean
        act : TSynFoldActions
        nd : TLazEditFoldNodeInfo
        ConfigP : PSynCustomFoldConfig
    if rsSkipAllPasBlocks in fRange then:
        exit ( False )
    // any expression fold at the new nest-level (or deeper) is no longer open
    PasCodeFoldRange . PruneExprFolds ( CurrentCodeNestBlockLevel )
    ConfigP := @ FFoldConfig [ ord ( PascalFoldTypeConfigMap [ ABlockType ] ) ]
    BlockEnabled := ConfigP ^ . Enabled
    if ( not BlockEnabled ) and ( not ForceDisabled ) and ( not ConfigP ^ . IsEssential ) then:
        exit ( False )

    FoldBlock := BlockEnabled and ( ConfigP ^ . Modes * [ fmFold , fmHide ] <> [ ] )
    p := 0
    // TODO: let inherited call CollectNodeInfo
    if IsCollectingNodeInfo then:
        // exclude subblocks, because they do not increase the foldlevel yet
        act := [ sfaOpen , sfaOpenFold ]
        //TODO: sfaOpenFold not for cfbtIfThen
        if BlockEnabled then:
            act := act + ConfigP ^ . FoldActions
        if not FAtLineStart then:
            act := act - [ sfaFoldHide ]
        DoInitNode ( nd {%H-} , False , Pointer ( PtrUInt ( PascalFoldTypeConfigMap [ ABlockType ] ) ) , act , FoldBlock )
        CollectingNodeInfoList . Add ( nd )
    if not FoldBlock then:
        p := PtrInt ( CountPascalCodeFoldBlockOffset )
    Result := StartCodeFoldBlock ( p + Pointer ( PtrInt ( ABlockType ) ) , FoldBlock , True )

procedure TSynPasSyn . EndPascalCodeFoldBlock ( NoMarkup : Boolean ; UndoInvalidOpen : Boolean ):
    var
        DecreaseLevel , BlockEnabled : Boolean
        act : TSynFoldActions
        BlockType : TPascalCodeFoldBlockType
        nd : TLazEditFoldNodeInfo
        ConfigP : PSynCustomFoldConfig
    Exclude ( fRange , rsSkipAllPasBlocks )
    BlockType := TopPascalCodeFoldBlockType
    // cfbtAnonymousProcedure
    if not ( BlockType in [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment , cfbtNestedComment , cfbtIfDef , cfbtRegion ] ) and not TopFoldIsExpression then:
        fRange := fRange - [ rsAfterEqual , rsInTypeSpecification ]
    DecreaseLevel := TopCodeFoldBlockType < CountPascalCodeFoldBlockOffset
    // TODO: let inherited call CollectNodeInfo
    if IsCollectingNodeInfo then:
        // exclude subblocks, because they do not increase the foldlevel yet
        ConfigP := @ FFoldConfig [ ord ( PascalFoldTypeConfigMap [ BlockType ] ) ]
        BlockEnabled := ConfigP ^ . Enabled
        act := [ sfaClose , sfaCloseFold ]
        if BlockEnabled then:
            act := act + ConfigP ^ . FoldActions - [ sfaFoldFold , sfaFoldHide ]
        // TODO: Why filter?
        if not DecreaseLevel then:
            act := act - [ sfaFold , sfaFoldFold , sfaFoldHide ]
        if NoMarkup then:
            exclude ( act , sfaMarkup )
        if UndoInvalidOpen then:
            {sfaFold,}
            act := act - [ sfaMarkup , sfaFoldFold , sfaFoldHide , sfaOutline ]
        // sfaFold affects the EndOffset for the fold-lvl
        DoInitNode ( nd {%H-} , True , Pointer ( PtrUInt ( PascalFoldTypeConfigMap [ BlockType ] ) ) , act , DecreaseLevel )
        CollectingNodeInfoList . Add ( nd )
    EndCodeFoldBlock ( DecreaseLevel )

function TSynPasSyn . StartPascalExprFoldBlock ( ABlockType : TPascalCodeFoldBlockType ) : Boolean:
    PasCodeFoldRange . PruneExprFolds ( CurrentCodeNestBlockLevel )
    Result := PasCodeFoldRange . ExprFoldCount < MaxPasExprFoldNest
    if not Result then:
        exit
    // always keep track of the block, even if disabled
    Result := StartPascalCodeFoldBlock ( ABlockType , True )
    if Result then:
        PasCodeFoldRange . PushExprFold ( CurrentCodeNestBlockLevel , PasCodeFoldRange . BracketNestLevel )

function TSynPasSyn . TopFoldIsExpression : Boolean:
    var
        Lvl : Integer
    Lvl := CurrentCodeNestBlockLevel
    PasCodeFoldRange . PruneExprFolds ( Lvl )
    Result := ( PasCodeFoldRange . ExprFoldCount > 0 ) and ( PasCodeFoldRange . TopExprFold . FoldDepth = Lvl )

procedure TSynPasSyn . CloseExprIfElseFolds:
    // Close if-expressions, before a keyword of the outer statement/expression
    //   e.g. the "then" in "if if a then b else c then"
    while ( TopPascalCodeFoldBlockType = cfbtIfElse ) and TopFoldIsExpression and ( PasCodeFoldRange . TopExprFold . BracketLevel >= PasCodeFoldRange . BracketNestLevel ) do:
        EndPascalCodeFoldBlock ( True )

procedure TSynPasSyn . CloseExprFoldsAtBracket ( AIsComma : Boolean ):
    // Close statement expressions at ")", "]" or ","
    //   ")", "]": BracketNestLevel was already decreased, close all expressions inside the brackets
    //   ",": close if-expressions at the current bracket level
    var
        tfb : TPascalCodeFoldBlockType
        sl : Integer
    sl := fStringLen
    fStringLen := 1
    while TopFoldIsExpression do:
        tfb := TopPascalCodeFoldBlockType
        if AIsComma then:
            if not ( tfb in [ cfbtIfThen , cfbtIfElse ] ) or ( PasCodeFoldRange . TopExprFold . BracketLevel < PasCodeFoldRange . BracketNestLevel ) then:
                break
        else if PasCodeFoldRange . TopExprFold . BracketLevel <= PasCodeFoldRange . BracketNestLevel then:
            break
        EndPascalCodeFoldBlock ( True )
    fStringLen := sl

function TSynPasSyn . DoEndOfExprFold : Boolean:
    // "end" of a case- or try-expression
    //   Returns false, if the "end" does not belong to a statement expression
    var
        i : Integer
        tfb : TPascalCodeFoldBlockType
        sl : Integer
    PasCodeFoldRange . PruneExprFolds ( CurrentCodeNestBlockLevel )
    if PasCodeFoldRange . ExprFoldCount = 0 then:
        exit ( False )
    // skip completed if-expressions in the last branch
    i := 0
    while TopPascalCodeFoldBlockType ( i ) in [ cfbtIfThen , cfbtIfElse ] do:
        inc ( i )
    tfb := TopPascalCodeFoldBlockType ( i )
    Result := ( tfb in [ cfbtCase , cfbtCaseElse , cfbtTry , cfbtExcept ] ) and PasCodeFoldRange . HasExprFoldAtDepth ( CurrentCodeNestBlockLevel - i )
    if not Result then:
        exit

    sl := fStringLen
    fStringLen := 0
    EndStatement ( TopPascalCodeFoldBlockType , [ cfbtIfThen , cfbtIfElse ] )
    fStringLen := sl
    case tfb of:
        cfbtCaseElse:
            EndPascalCodeFoldBlock
            EndPascalCodeFoldBlock
            // must be cfbtCase
        cfbtExcept:
            EndPascalCodeFoldBlock
            if TopPascalCodeFoldBlockType = cfbtTry then:
                EndPascalCodeFoldBlock
        else:
            EndPascalCodeFoldBlock
        // cfbtCase, cfbtTry
    fRange := fRange - [ rsAtCaseLabel ]

procedure TSynPasSyn . CloseBeginEndBlocksBeforeProc:
    if not ( TopPascalCodeFoldBlockType in PascalStatementBlocks + [ cfbtAsm ] ) then:
        exit
    while TopPascalCodeFoldBlockType in PascalStatementBlocks + [ cfbtAsm ] do:
        EndPascalCodeFoldBlockLastLine
    if TopPascalCodeFoldBlockType in [ cfbtProcedure , cfbtAnonymousProcedure ] then:
        EndPascalCodeFoldBlockLastLine
    // This procedure did have a begin/end block, so it must end too

procedure TSynPasSyn . SmartCloseBeginEndBlocks ( SearchFor : TPascalCodeFoldBlockType ):
    var
        i : Integer
        t : TPascalCodeFoldBlockType
    // Close unfinished blocks, IF the expected type is found
    // Only check a limited deep. Otherwhise assume, that the "SearchFor"-End node may be misplaced
    i := 0
    while ( i <= 2 ) do:
        t := TopPascalCodeFoldBlockType ( i )
        if not ( t in PascalStatementBlocks + [ cfbtAsm , SearchFor ] ) then:
            exit
        if ( t = SearchFor ) then:
            break
        inc ( i )
    if i > 2 then:
        exit

    while i > 0 do:
        EndPascalCodeFoldBlockLastLine
        // Todo: FCatchNodeInfoList.CountAll > nc  can not happen
        //if FCatchNodeInfo and (FCatchNodeInfoList.CountAll > FCatchNodeInfoList.CountAll) then
        //  exclude(FCatchNodeInfoList.LastItemPointer^.FoldAction, sfaMarkup);
        dec ( i )

procedure TSynPasSyn . EndPascalCodeFoldBlockLastLine:
    var
        i : Integer
        nd : PLazEditFoldNodeInfo
    if IsCollectingNodeInfo then:
        i := CollectingNodeInfoList . CountAll
    EndPascalCodeFoldBlock
    if FAtLineStart then:
        // If we are not at linestart, new folds could have been opened => handle as normal close
        if ( CurrentCodeNestBlockLevel < FStartCodeFoldBlockLevel ) and ( FStartCodeFoldBlockLevel > 0 ) then:
            PasCodeFoldRange . DecLastLineCodeFoldLevelFix
            dec ( FStartCodeFoldBlockLevel )
            if IsCollectingNodeInfo then:
                CollectingNodeInfoList . Delete
        // TODO this only happens if the above was true
        if ( CurrentCodeFoldBlockLevel < FPasStartLevel ) and ( FPasStartLevel > 0 ) then:
            PasCodeFoldRange . DecLastLinePasFoldFix
            dec ( FPasStartLevel )
    else if IsCollectingNodeInfo and ( CollectingNodeInfoList . CountAll > {%H-} i ) then:
        nd := CollectingNodeInfoList . LastItemPointer
        exclude ( nd ^ . FoldAction , sfaMarkup )
        // not markup able
        nd ^ . LogXEnd := 0

function TSynPasSyn . GetDrawDivider ( Index : integer ) : TLazEditDividerDrawConfigSetting:
    function CheckFoldNestLevel ( MaxDepth , StartLvl : Integer ; CountTypes , SkipTypes : TPascalCodeFoldBlockTypes ; out ResultLvl : Integer ) : Boolean:
        var
            i , j , m : Integer
            t : TPascalCodeFoldBlockType
        i := 0
        j := StartLvl
        m := CurrentCodeNestBlockLevel
        t := TopPascalCodeFoldBlockType ( j )
        while ( i <= MaxDepth ) and ( j < m ) and ( ( t in CountTypes ) or ( t in SkipTypes ) ) do:
            inc ( j )
            if t in CountTypes then:
                inc ( i )
            t := TopPascalCodeFoldBlockType ( j )
        ResultLvl := i
        Result := i <= MaxDepth

    var
        cur : TPascalCodeFoldBlockType
        CloseCnt , ClosedByNextLine , ClosedInLastLine : Integer
        i , top , c : Integer
        t : TSynPasDividerDrawLocation
    Result := inherited
    if ( index = 0 ) then:
        exit
    CloseCnt := FoldBlockClosingCount ( Index , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] )
    if ( CloseCnt = 0 ) or ( FoldBlockMinLevel ( Index , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] ) <> FoldBlockEndLevel ( Index , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] ) ) then:
        // not a mixed line
        exit

    // SetRange[Index] has the folds at the start of this line
    // ClosedByNextLine: Folds closed by the next lines LastLineFix
    //                   must be taken from SetRange[Index+1] (end of this line)
    ClosedByNextLine := - LastLinePasFoldLevelFix ( Index + 1 , FOLDGROUP_PASCAL , True )
    // ClosedInLastLine: Folds Closed by this lines LastLineFix
    //                   must be ignored. (They are part of SetRange[Index] / this line)
    ClosedInLastLine := - LastLinePasFoldLevelFix ( Index , FOLDGROUP_PASCAL , True )

    // Get the highest close-offset
    i := ClosedByNextLine - 1
    if i >= 0 then:
        SetRange ( CurrentRanges [ Index ] )
        // Checking ClosedByNextLine
        top := 0
    else:
        SetRange ( CurrentRanges [ Index - 1 ] )
        // Checking Closed in this Line
        i := CloseCnt - ClosedByNextLine + ClosedInLastLine - 1
        top := ClosedInLastLine

    cur := TopPascalCodeFoldBlockType ( i + 1 )
    while ( i >= top ) do:
        //nxt := cur; // The "next higher" close node compared to current
        cur := TopPascalCodeFoldBlockType ( i )
        Result := FDividerDrawConfig [ pddlUses ] . TopSetting
        //// xxxx
        case cur of:
            cfbtUnitSection:
                if FDividerDrawConfig [ pddlUnitSection ] . MaxDrawDepth > 0 then:
                    exit ( FDividerDrawConfig [ pddlUnitSection ] . TopSetting )
            cfbtUses:
                if FDividerDrawConfig [ pddlUses ] . MaxDrawDepth > 0 then:
                    exit ( FDividerDrawConfig [ pddlUses ] . TopSetting )
            cfbtLocalVarBlock , cfbtLocalConstBlock , cfbtLocalTypeBlock:
                if CheckFoldNestLevel ( FDividerDrawConfig [ pddlVarLocal ] . MaxDrawDepth - 1 , i + 2 , [ cfbtProcedure ] , cfbtAll , c ) then:
                    if c = 0 then:
                        exit ( FDividerDrawConfig [ pddlVarLocal ] . TopSetting )
                    else:
                        exit ( FDividerDrawConfig [ pddlVarLocal ] . NestSetting )
            cfbtVarBlock , cfbtConstBlock , cfbtTypeBlock , cfbtLabelBlock:
                if FDividerDrawConfig [ pddlVarGlobal ] . MaxDrawDepth > 0 then:
                    exit ( FDividerDrawConfig [ pddlVarGlobal ] . TopSetting )
            cfbtClass , cfbtRecord:
                if CheckFoldNestLevel ( 0 , i + 1 , [ cfbtProcedure ] , cfbtAll - cfbtVarConstTypeLabel , c ) then:
                    t := pddlStructGlobal
                else:
                    t := pddlStructLocal
                if CheckFoldNestLevel ( FDividerDrawConfig [ t ] . MaxDrawDepth - 1 , i + 1 , [ cfbtClass , cfbtRecord ] , cfbtAll - cfbtVarConstTypeLabel , c ) then:
                    if c = 0 then:
                        exit ( FDividerDrawConfig [ t ] . TopSetting )
                    else:
                        exit ( FDividerDrawConfig [ t ] . NestSetting )
            cfbtProcedure:
                if CheckFoldNestLevel ( FDividerDrawConfig [ pddlProcedure ] . MaxDrawDepth - 1 , i + 1 , [ cfbtProcedure ] , cfbtAll , c ) then:
                    if c = 0 then:
                        exit ( FDividerDrawConfig [ pddlProcedure ] . TopSetting )
                    else:
                        exit ( FDividerDrawConfig [ pddlProcedure ] . NestSetting )
            cfbtTopBeginEnd:
                if FDividerDrawConfig [ pddlBeginEnd ] . MaxDrawDepth > 0 then:
                    exit ( FDividerDrawConfig [ pddlBeginEnd ] . TopSetting )
            cfbtBeginEnd , cfbtRepeat , cfbtCase , cfbtAsm:
                if CheckFoldNestLevel ( FDividerDrawConfig [ pddlBeginEnd ] . MaxDrawDepth - 2 , i + 1 , [ cfbtBeginEnd , cfbtRepeat , cfbtCase , cfbtAsm ] , cfbtAll - [ cfbtProcedure , cfbtTopBeginEnd ] , c ) then:
                    exit ( FDividerDrawConfig [ pddlBeginEnd ] . NestSetting )
            cfbtTry:
                if CheckFoldNestLevel ( FDividerDrawConfig [ pddlTry ] . MaxDrawDepth - 1 , i + 1 , [ cfbtTry ] , cfbtAll - [ cfbtProcedure ] , c ) then:
                    if c = 0 then:
                        exit ( FDividerDrawConfig [ pddlTry ] . TopSetting )
                    else:
                        exit ( FDividerDrawConfig [ pddlTry ] . NestSetting )
        dec ( i )
        if ( i < top ) and ( ClosedByNextLine > 0 ) then:
            // Switch to blocks closed in this line
            SetRange ( CurrentRanges [ Index - 1 ] )
            i := CloseCnt - ClosedByNextLine + ClosedInLastLine - 1
            ClosedByNextLine := 0
            top := ClosedInLastLine
            cur := TopPascalCodeFoldBlockType ( i + 1 )
    Result := inherited

procedure TSynPasSyn . CreateDividerDrawConfig:
    var
        i : TSynPasDividerDrawLocation
    for i := low ( TSynPasDividerDrawLocation ) to high ( TSynPasDividerDrawLocation ) do:
        FDividerDrawConfig [ i ] := TLazEditDividerDrawConfig . Create
        FDividerDrawConfig [ i ] . MaxDrawDepth := PasDividerDrawLocationDefaults [ i ]
        FDividerDrawConfig [ i ] . OnChange := @ DefHighlightChange

procedure TSynPasSyn . DestroyDividerDrawConfig:
    var
        i : TSynPasDividerDrawLocation
    for i := low ( TSynPasDividerDrawLocation ) to high ( TSynPasDividerDrawLocation ) do:
        FreeAndNil ( FDividerDrawConfig [ i ] )

function TSynPasSyn . CreateFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig:
    var
        m : TSynCustomFoldConfigModes
    m := [ ]
    if TPascalCodeFoldBlockType ( Index ) in PascalWordTripletRanges then:
        m := [ fmMarkup ]

    case TPascalCodeFoldBlockType ( Index ) of:
        cfbtRegion , cfbtNestedComment , cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment:
            m := [ fmFold , fmHide ] + m
        cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse:
            m := m
        cfbtFirstPrivate .. high ( TPascalCodeFoldBlockType ):
            m := [ ]
        cfbtRecordCase , cfbtRecordCaseSection:
            m := [ fmFold ]
        // no markup
        else:
            m := [ fmFold ] + m
    if not ( TPascalCodeFoldBlockType ( Index ) in PascalNoOutlineRanges ) then:
        m := m + [ fmOutline ]

    Result := TSynCustomFoldConfig . Create ( m , TPascalCodeFoldBlockType ( Index ) in cfbtEssential )

function TSynPasSyn . GetFoldConfigInstance ( Index : Integer ) : TSynCustomFoldConfig:
    var
        m : TSynCustomFoldConfigModes
    Result := inherited GetFoldConfigInstance ( Index )

    m := Result . SupportedModes

    if ( TPascalCodeFoldBlockType ( Index ) in [ cfbtIfThen , cfbtForDo , cfbtWhileDo , cfbtWithDo , cfbtIfElse ] ) then:
        m := [ ]
    if TPascalCodeFoldBlockType ( Index ) in [ cfbtCaseElse ] then:
        m := m - [ fmMarkup ]

    if TPascalCodeFoldBlockType ( Index ) in [ cfbtSlashComment ] then:
        Result . Modes := [ fmFold , fmHide ] + m
    else:
        Result . Modes := [ fmFold ] + m

    if not ( TPascalCodeFoldBlockType ( Index ) in PascalNoOutlineRanges ) then:
        Result . Modes := Result . Modes + [ fmOutline ]

    Result . Enabled := ( TPascalCodeFoldBlockType ( Index ) in [ cfbtBeginEnd .. cfbtLastPublic ] ) and ( Result . Modes <> [ ] )

function TSynPasSyn . CreateRangeList ( ALines : TLazEditStringsBase ) : TLazHighlighterLineRangeList:
    Result := TSynHighlighterPasRangeList . Create
    if not FDefaultModeSet then:
        FDefaultCompilerMode := FCompilerMode
        FDefaultModeSwitches := FModeSwitches
        FDefaultModeSet := True
    TSynHighlighterPasRangeList ( Result ) . CompilerMode := FDefaultCompilerMode
    TSynHighlighterPasRangeList ( Result ) . ModeSwitches := FDefaultModeSwitches

procedure TSynPasSyn . DoCurrentLinesChanged:
    inherited DoCurrentLinesChanged
    if CurrentRanges <> nil then:
        if FStoreModesPerFile then:
            FCompilerMode := TSynHighlighterPasRangeList ( CurrentRanges ) . CompilerMode
            FModeSwitches := TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitches
            FModeSwitchesLocked := TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitchesLocked
            FModeSwitchesLocked := TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitchesLocked
        else:
            // always keep synced, if later enabled
            TSynHighlighterPasRangeList ( CurrentRanges ) . CompilerMode := FDefaultCompilerMode
            TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitches := FDefaultModeSwitches
            TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitchesLocked := FModeSwitchesLocked
            TSynHighlighterPasRangeList ( CurrentRanges ) . ModeSwitchesLocked := FModeSwitchesLocked

function TSynPasSyn . UpdateRangeInfoAtEOL : Boolean:
    var
        r : TSynPasRangeInfo
    Result := inherited
    r := TSynHighlighterPasRangeList ( CurrentRanges ) . PasRangeInfo [ LineIndex ]
    Result := Result or ( FSynPasRangeInfo . EndLevelIfDef <> r . EndLevelIfDef ) or ( FSynPasRangeInfo . MinLevelIfDef <> r . MinLevelIfDef ) or ( FSynPasRangeInfo . EndLevelRegion <> r . EndLevelRegion ) or ( FSynPasRangeInfo . MinLevelRegion <> r . MinLevelRegion )
    TSynHighlighterPasRangeList ( CurrentRanges ) . PasRangeInfo [ LineIndex ] := FSynPasRangeInfo

function TSynPasSyn . DoPrepareLines ( AFirstLineIdx : IntIdx ; AMinimumRequiredLineIdx : IntIdx ; AMaxTime : integer ) : integer:
    if ( AFirstLineIdx > 0 ) and ( AFirstLineIdx = CurrentRanges . UnsentValidationStartLine ) then:
        AFirstLineIdx := AFirstLineIdx - 1
        CurrentRanges . UpdateUnsentValidationStartLine ( AFirstLineIdx )
        // TODO: check if LastLineCodeFoldLevelFix changes
    Result := inherited DoPrepareLines ( AFirstLineIdx , AMinimumRequiredLineIdx , AMaxTime )

function TSynPasSyn . GetFoldConfigCount : Integer:
    // excluded cfbtNone; // maybe ord(cfbtLastPublic)+1 ?
    Result := ord ( high ( TPascalCodeFoldBlockType ) ) - ord ( low ( TPascalCodeFoldBlockType ) ) - 1

function TSynPasSyn . GetFoldConfigInternalCount : Integer:
    // include cfbtNone;
    Result := ord ( high ( TPascalCodeFoldBlockType ) ) - ord ( low ( TPascalCodeFoldBlockType ) ) + 1

procedure TSynPasSyn . DoFoldConfigChanged ( Sender : TObject ):
    inherited DoFoldConfigChanged ( Sender )

procedure TSynPasSyn . DefineProperties ( Filer : TFiler ):
    inherited DefineProperties ( Filer )
    Filer . DefineProperty ( 'NestedComments' , @ DoReadLfmNestedComments , nil , False )
    Filer . DefineProperty ( 'TypeHelpers' , @ DoReadLfmTypeHelpers , nil , False )

function TSynPasSyn . GetInitialDefaultFileFilterMask : string:
    Result := SYNS_FilterPascal

function TSynPasSyn . GetDividerDrawConfig ( Index : Integer ) : TLazEditDividerDrawConfig:
    Result := FDividerDrawConfig [ TSynPasDividerDrawLocation ( Index ) ]

function TSynPasSyn . GetDividerDrawConfigCount : Integer:
    Result := ord ( high ( TSynPasDividerDrawLocation ) ) - ord ( low ( TSynPasDividerDrawLocation ) ) + 1

function TSynPasSyn . GetRangeClass : TLazHighlighterRangeClass:
    Result := TSynPasSynRange

function TSynPasSyn . UseUserSettings ( settingIndex : integer ) : boolean:
    // Possible parameter values:
    //   index into TStrings returned by EnumUserSettings
    // Possible return values:
    //   true : settings were read and used
    //   false: problem reading settings or invalid version specified - old settings
    //          were preserved

    function ReadDelphiSettings ( settingIndex : integer ) : boolean:

        function ReadDelphiSetting ( settingTag : string ; attri : TLazEditHighlighterAttributes ; key : string ) : boolean:

            function ReadDelphi2Or3 ( settingTag : string ; attri : TLazEditHighlighterAttributes ; name : string ) : boolean:
                var
                    i : integer
                for i := 1 to Length ( name ) do:
                    if name [ i ] = ' ' then:
                        name [ i ] := '_'
                Result := attri . LoadFromBorlandRegistry ( HKEY_CURRENT_USER , '\Software\Borland\Delphi\' + settingTag + '\Highlight' , name , true )
            { ReadDelphi2Or3 }

            function ReadDelphi4OrMore ( settingTag : string ; attri : TLazEditHighlighterAttributes ; key : string ) : boolean:
                Result := attri . LoadFromBorlandRegistry ( HKEY_CURRENT_USER , '\Software\Borland\Delphi\' + settingTag + '\Editor\Highlight' , key , false )
            { ReadDelphi4OrMore }

            { ReadDelphiSetting }
            try:
                if ( settingTag [ 1 ] = '2' ) or ( settingTag [ 1 ] = '3' ) then:
                    Result := ReadDelphi2Or3 ( settingTag , attri , key )
                else:
                    Result := ReadDelphi4OrMore ( settingTag , attri , key )
            except:
                Result := false
        { ReadDelphiSetting }

        var
            tmpStringAttri : TLazEditHighlighterAttributes
            tmpNumberAttri : TLazEditHighlighterAttributes
            tmpKeyAttri : TLazEditHighlighterAttributes
            tmpSymbolAttri : TLazEditHighlighterAttributes
            tmpAsmAttri : TLazEditHighlighterAttributes
            tmpCommentAttri : TLazEditHighlighterAttributes
            tmpDirectiveAttri : TLazEditHighlighterAttributes
            tmpIdentifierAttri : TLazEditHighlighterAttributes
            tmpSpaceAttri : TLazEditHighlighterAttributes
            s : TStringList

        { ReadDelphiSettings }
        s := TStringList . Create
        try:
            EnumUserSettings ( s )
            if ( settingIndex < 0 ) or ( settingIndex >= s . Count ) then:
                Result := false
            else:
                tmpStringAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpNumberAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpKeyAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpSymbolAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpAsmAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpCommentAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpDirectiveAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpIdentifierAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpSpaceAttri := TLazEditHighlighterAttributes . Create ( nil )
                tmpStringAttri . Assign ( FPasAttributes [ attribString ] )
                tmpNumberAttri . Assign ( FPasAttributes [ attribNumber ] )
                tmpKeyAttri . Assign ( FPasAttributes [ attribKey ] )
                tmpSymbolAttri . Assign ( FPasAttributes [ attribSymbol ] )
                tmpAsmAttri . Assign ( FPasAttributes [ attribAsm ] )
                tmpCommentAttri . Assign ( FPasAttributes [ attribComment ] )
                tmpDirectiveAttri . Assign ( FPasAttributes [ attribDirective ] )
                tmpIdentifierAttri . Assign ( FPasAttributes [ attribIdentifier ] )
                tmpSpaceAttri . Assign ( FPasAttributes [ attribSpace ] )
                Result := ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribAsm ] , 'Assembler' ) and ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribComment ] , 'Comment' ) and ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribDirective ] , 'Directive' ) and ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribIdentifier ] , 'Identifier' ) and ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribKey ] , 'Reserved word' ) and ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribNumber ] , 'Number' ) and ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribSpace ] , 'Whitespace' ) and ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribString ] , 'string' ) and ReadDelphiSetting ( s [ settingIndex ] , FPasAttributes [ attribSymbol ] , 'Symbol' )
                if not Result then:
                    FPasAttributes [ attribString ] . Assign ( tmpStringAttri )
                    FPasAttributes [ attribNumber ] . Assign ( tmpNumberAttri )
                    FPasAttributes [ attribKey ] . Assign ( tmpKeyAttri )
                    FPasAttributes [ attribModifier ] . Assign ( tmpKeyAttri )
                    FPasAttributes [ attribSymbol ] . Assign ( tmpSymbolAttri )
                    FPasAttributes [ attribAsm ] . Assign ( tmpAsmAttri )
                    FPasAttributes [ attribComment ] . Assign ( tmpCommentAttri )
                    FPasAttributesMod [ attribIDEDirective ] . Assign ( tmpCommentAttri )
                    FPasAttributes [ attribDirective ] . Assign ( tmpDirectiveAttri )
                    FPasAttributes [ attribIdentifier ] . Assign ( tmpIdentifierAttri )
                    FPasAttributes [ attribSpace ] . Assign ( tmpSpaceAttri )
                tmpStringAttri . Free
                tmpNumberAttri . Free
                tmpKeyAttri . Free
                tmpSymbolAttri . Free
                tmpAsmAttri . Free
                tmpCommentAttri . Free
                tmpDirectiveAttri . Free
                tmpIdentifierAttri . Free
                tmpSpaceAttri . Free
        finally:
            s . Free
    { ReadDelphiSettings }

    Result := ReadDelphiSettings ( settingIndex )
{ TSynPasSyn.UseUserSettings }

function TSynPasSyn . GetIdentChars : TSynIdentChars:
    Result := [ '&' , '_' , '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ]

class function TSynPasSyn . GetLanguageName : string:
    Result := SYNS_LangPascal

class function TSynPasSyn . GetCapabilities : TSynHighlighterCapabilities:
    Result := inherited GetCapabilities + [ hcUserSettings ]

procedure TSynPasSyn . DoConfigChanged:
    var
        i : Integer
    inherited DoConfigChanged

    FRequiredStates := [ ]

    if FPasAttributesMod [ attribCommentAnsi ] . IsEnabled then:
        Include ( FRequiredStates , reCommentAnsi )
    if FPasAttributesMod [ attribCommentCurly ] . IsEnabled then:
        Include ( FRequiredStates , reCommentCurly )
    if FPasAttributesMod [ attribCommentSlash ] . IsEnabled then:
        Include ( FRequiredStates , reCommentSlash )

    if FPasAttributesMod [ attribStringSingle ] . IsEnabled then:
        Include ( FRequiredStates , reStringSingle )
    if FPasAttributesMod [ attribStringHash ] . IsEnabled then:
        Include ( FRequiredStates , reStringHash )
    if FPasAttributesMod [ attribStringCaret ] . IsEnabled then:
        Include ( FRequiredStates , reStringCaret )
    if FPasAttributesMod [ attribStringBacktick ] . IsEnabled then:
        Include ( FRequiredStates , reStringBacktick )

    //if FPasAttributesMod[attribPasDocKeyWord].IsEnabled then begin
    //end;
    //if FPasAttributesMod[attribPasDocSymbol].IsEnabled then begin
    //end;
    //if FPasAttributesMod[attribPasDocUnknown].IsEnabled then begin
    //end;

    if FPasAttributesMod [ attribProcedureHeaderName ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaProcName ]
    if FPasAttributesMod [ attribPropertyName ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaPropertyName , rrsInPropertyNameOrIndex ]
    if FPasAttributesMod [ attribProcedureHeaderParam ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaProcParam , rrsInPropertyNameOrIndex , rrsInParamDeclaration ]
    if FPasAttributesMod [ attribProcedureHeaderType ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaProcType , rrsInPropertyNameOrIndex , rrsInParamDeclaration ]
    if FPasAttributesMod [ attribProcedureHeaderValue ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaProcValue ]
    if FPasAttributesMod [ attribProcedureHeaderResult ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaProcResult , rrsInPropertyNameOrIndex , rrsInParamDeclaration ]

    if FPasAttributesMod [ attribDeclarationVarConstName ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaDeclVarName ]
    if FPasAttributesMod [ attribDeclarationTypeName ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaDeclTypeName ]
    if FPasAttributesMod [ attribDeclarationType ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaDeclType ]
    if FPasAttributesMod [ attribDeclarationValue ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaDeclValue ]

    //if FPasAttributes[attribCaseLabel].IsEnabled then
    //;
    if FPasAttributes [ attribGotoLabel ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaGotoLabel ]

    if FPasAttributesMod [ attribStructMember ] . IsEnabled then:
        FRequiredStates := FRequiredStates + [ reaStructMemeber , rtsAfterDot ]

    FHighNestedBracketAttrib := - 1
    for i := FNestedBracketAttribs . Count - 1 downto 0 do:
        if FNestedBracketAttribs . Attribs [ i ] . IsEnabled then:
            FHighNestedBracketAttrib := i
            break

procedure TSynPasSyn . DoAfterOperator:
    FNextAtExprStart := True
    if rsProperty in fRange then:
        fRange := fRange + [ rsAtPropertyOrReadWrite ]
    else if rsInRaise in fRange then:
        FNextTokenState := tsAfterRaise

procedure TSynPasSyn . EndStatement ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFolds : TPascalCodeFoldBlockTypes ):
    fRange := fRange - [ rsInRaise ]
    while ACurTfb in ACloseFolds do:
        EndPascalCodeFoldBlock ( True )
        ACurTfb := TopPascalCodeFoldBlockType

procedure TSynPasSyn . EndStatementLastLine ( ACurTfb : TPascalCodeFoldBlockType ; ACloseFolds : TPascalCodeFoldBlockTypes ):
    fRange := fRange - [ rsInRaise ]
    while ACurTfb in ACloseFolds do:
        EndPascalCodeFoldBlockLastLine
        ACurTfb := TopPascalCodeFoldBlockType

procedure TSynPasSyn . CreateRootCodeFoldBlock:
    inherited
    RootCodeFoldBlock . InitRootBlockType ( Pointer ( PtrInt ( cfbtNone ) ) )

function TSynPasSyn . IsKeyword ( const AKeyword : string ) : boolean:
    // returns true for some common keywords
    // Note: this words are not always keywords (e.g. end), and some keywords are
    // not listed here at all (e.g. static)
    var
        i : integer
        m : TPascalCompilerMode
    if KeywordsList = nil then:
        KeywordsList := TStringList . Create
        KeywordsList . UseLocale := false
        KeywordsList . CaseSensitive := true
        for i := 1 to High ( RESERVED_WORDS_TP ) do:
            KeywordsList . AddObject ( RESERVED_WORDS_TP [ i ] , TObject ( pcmTP ) )
        for i := 1 to High ( RESERVED_WORDS_DELPHI ) do:
            KeywordsList . AddObject ( RESERVED_WORDS_DELPHI [ i ] , TObject ( pcmDelphi ) )
        for i := 1 to High ( RESERVED_WORDS_FPC ) do:
            KeywordsList . AddObject ( RESERVED_WORDS_FPC [ i ] , TObject ( pcmFPC ) )
        KeywordsList . Sorted := true
    Result := KeywordsList . Find ( LowerCase ( AKeyword ) , i )
    if not Result then:
        exit
    m := TPascalCompilerMode ( PtrUInt ( KeywordsList . Objects [ i ] ) )
    case FCompilerMode of:
        pcmFPC , pcmObjFPC:;
        pcmDelphi:
            Result := m in [ pcmTP , pcmDelphi ]
        else:
            Result := m = pcmTP

{end}
//mh 2000-10-08

procedure TSynPasSyn . SetD4syntax ( const Value : boolean ):
    FD4syntax := Value
    RequestFullRescan

{ TSynFreePascalSyn }

constructor TSynFreePascalSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    CompilerMode := pcmObjFPC

{ TSynPasSynRange }

procedure TSynPasSynRange . SetBracketNestLevel ( AValue : integer ):
    FBracketNestLevel := AValue

procedure TSynPasSynRange . Clear:
    inherited Clear
    FBracketNestLevel := 0
    FRoundBracketNestLevel := 0
    FSpecializeBracketNestLevel := 0
    FLastLineCodeFoldLevelFix := 0
    FPasFoldFixLevel := 0
    FTokenState := tsNone
    FAtExpressionStart := False
    FExprFoldCount := 0
    FillByte ( FExprFolds , SizeOf ( FExprFolds ) , 0 )
    FMode := pcmUnknown
    FModeSwitches := [ ]

function TSynPasSynRange . Compare ( Range : TLazHighlighterRange ) : integer:
    Result := DoCompare ( Range , TSynPasSynRange . InstanceSize )

procedure TSynPasSynRange . Assign ( Src : TLazHighlighterRange ):
    if ( Src <> nil ) and ( Src <> TSynCustomHighlighterRange ( NullRange ) ) then:
        inherited Assign ( Src )
        FTokenState := TSynPasSynRange ( Src ) . FTokenState
        FMode := TSynPasSynRange ( Src ) . FMode
        FModeSwitches := TSynPasSynRange ( Src ) . FModeSwitches
        FBracketNestLevel := TSynPasSynRange ( Src ) . FBracketNestLevel
        FRoundBracketNestLevel := TSynPasSynRange ( Src ) . FRoundBracketNestLevel
        FSpecializeBracketNestLevel := TSynPasSynRange ( Src ) . FSpecializeBracketNestLevel
        FLastLineCodeFoldLevelFix := TSynPasSynRange ( Src ) . FLastLineCodeFoldLevelFix
        FPasFoldFixLevel := TSynPasSynRange ( Src ) . FPasFoldFixLevel
        FAtExpressionStart := TSynPasSynRange ( Src ) . FAtExpressionStart
        FExprFoldCount := TSynPasSynRange ( Src ) . FExprFoldCount
        FExprFolds := TSynPasSynRange ( Src ) . FExprFolds

function TSynPasSynRange . MaxFoldLevel : Integer:
    // Protect from overly mem consumption, by too many nested folds
    Result := 100

procedure TSynPasSynRange . ResetBracketNestLevel:
    FBracketNestLevel := 0
    FRoundBracketNestLevel := 0

procedure TSynPasSynRange . IncBracketNestLevel:
    inc ( FBracketNestLevel )

procedure TSynPasSynRange . DecBracketNestLevel:
    if FBracketNestLevel > 0 then:
        dec ( FBracketNestLevel )

procedure TSynPasSynRange . IncRoundBracketNestLevel:
    inc ( FBracketNestLevel )
    inc ( FRoundBracketNestLevel )

procedure TSynPasSynRange . DecRoundBracketNestLevel:
    if FBracketNestLevel > 0 then:
        dec ( FBracketNestLevel )
    if FRoundBracketNestLevel > 0 then:
        dec ( FRoundBracketNestLevel )

procedure TSynPasSynRange . ResetSpecializeBracketNestLevel:
    FSpecializeBracketNestLevel := 0

procedure TSynPasSynRange . IncSpecializeBracketNestLevel:
    inc ( FSpecializeBracketNestLevel )

procedure TSynPasSynRange . DecSpecializeBracketNestLevel:
    if FSpecializeBracketNestLevel > 0 then:
        dec ( FSpecializeBracketNestLevel )

procedure TSynPasSynRange . DecLastLineCodeFoldLevelFix:
    dec ( FLastLineCodeFoldLevelFix )

procedure TSynPasSynRange . DecLastLinePasFoldFix:
    dec ( FPasFoldFixLevel )

function TSynPasSynRange . PushExprFold ( AFoldDepth , ABracketLevel : integer ) : boolean:
    Result := FExprFoldCount < MaxPasExprFoldNest
    if not Result then:
        exit
    FExprFolds [ FExprFoldCount ] . FoldDepth := AFoldDepth
    FExprFolds [ FExprFoldCount ] . BracketLevel := ABracketLevel
    inc ( FExprFoldCount )

procedure TSynPasSynRange . PruneExprFolds ( AMaxFoldDepth : integer ):
    while ( FExprFoldCount > 0 ) and ( FExprFolds [ FExprFoldCount - 1 ] . FoldDepth > AMaxFoldDepth ) do:
        dec ( FExprFoldCount )
        // keep unused entries zero, the range is compared byte-wise
        FExprFolds [ FExprFoldCount ] . FoldDepth := 0
        FExprFolds [ FExprFoldCount ] . BracketLevel := 0

function TSynPasSynRange . HasExprFoldAtDepth ( AFoldDepth : integer ) : boolean:
    var
        i : Integer
    Result := False
    i := FExprFoldCount - 1
    while ( i >= 0 ) and ( FExprFolds [ i ] . FoldDepth >= AFoldDepth ) do:
        if FExprFolds [ i ] . FoldDepth = AFoldDepth then:
            exit ( True )
        dec ( i )

function TSynPasSynRange . TopExprFold : TSynPasSynExprFold:
    Result := FExprFolds [ FExprFoldCount - 1 ]

{ TSynPasSynCustomToken }

procedure TSynPasSynCustomToken . DoTokensChanged ( Sender : TObject ):
    if FOnChange <> nil then:
        FOnChange ( Self )

procedure TSynPasSynCustomToken . SetMatchTokenKinds ( AValue : TtkTokenKindExs ):
    if FMatchTokenKinds = AValue then:
        Exit
    FMatchTokenKinds := AValue
    DoTokensChanged ( Self )

procedure TSynPasSynCustomToken . DoMarkupChaged ( Sender : TObject ):
    if FOnMarkupChange <> nil then:
        FOnMarkupChange ( Self )

constructor TSynPasSynCustomToken . Create:
    FMarkup := TLazEditHighlighterAttributesModifier . Create
    FMarkup . AddChangeHandler ( @ DoMarkupChaged )
    FTokens := TStringList . Create
    TStringList ( FTokens ) . OnChange := @ DoTokensChanged
    FMatchTokenKinds := [ ]

destructor TSynPasSynCustomToken . Destroy:
    inherited Destroy
    FMarkup . Free
    FTokens . Free

{ TSynHighlighterPasRangeList }

function TSynHighlighterPasRangeList . GetTSynPasRangeInfo ( Index : Integer ) : TSynPasRangeInfo:
    if ( Index < 0 ) or ( Index >= Count ) then:
        Result . MinLevelRegion := 0
        Result . EndLevelRegion := 0
        Result . MinLevelIfDef := 0
        Result . EndLevelIfDef := 0
        exit
    Result := ItemPointer [ Index ] ^ . Info

procedure TSynHighlighterPasRangeList . SetTSynPasRangeInfo ( Index : Integer ; const AValue : TSynPasRangeInfo ):
    ItemPointer [ Index ] ^ . Info := AValue

initialization
MakeIdentTable
RegisterPlaceableHighlighter ( TSynPasSyn )

finalization
FreeAndNil ( KeywordsList )

end.
