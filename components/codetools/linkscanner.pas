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
    TLinkScanner scans a source file, reacts to compiler directives, replaces
    macros and reads include files. It builds one source and a link list. The
    resulting source is called the cleaned source. A link points from a position
    of the cleaned source to its position in the real source.
    The link list makes it possible to find scanned code in the source files.
}
unit LinkScanner

{$mode objfpc}
{$H+}

{$I codetools.inc}

{ $DEFINE ShowIgnoreErrorAfter}

// debugging
{ $DEFINE ShowUpdateCleanedSrc}
{ $DEFINE VerboseIncludeSearch}
{ $DEFINE VerboseUpdateNeeded}

interface

// RTL + FCL
// CodeTools
// LazUtils
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , Math , AVL_Tree , CodeToolsStrConsts , CodeToolMemManager , FileProcs , ExprEval , SourceLog , KeywordFuncLists , BasicCodeTools , DirectoryCacher , LazFileUtils , LazUtilities , LazDbgLog

var
    FPCSystemUnitName : String = 'system'
    DelphiSystemUnitName : String = 'System'

const
    PascalCompilerDefine = ExternalMacroStart + 'Compiler'
    MacroUseHeapTrc = ExternalMacroStart + 'UseHeapTrcUnit'
    MacroUseLineInfo = ExternalMacroStart + 'UseLineInfo'
    MacroUselnfodwrf = ExternalMacroStart + 'Uselnfodwrf'
    MacroUseValgrind = ExternalMacroStart + 'UseValgrind'
    MacroUseProfiler = ExternalMacroStart + 'UseProfiler'
    MacroUseFPCylix = ExternalMacroStart + 'UseFPCylix'
    MacroUseSysThrds = ExternalMacroStart + 'UseSysThrds'
    MacroControllerUnit = ExternalMacroStart + 'ControllerUnit'

type
    TLinkScanner = class

    //----------------------------------------------------------------------------
    TOnGetSource = function ( Sender : TObject ; Code : Pointer ) : TSourceLog of object
    TOnLoadSource = function ( Sender : TObject ; const AFilename : string ; OnlyIfExists : boolean ) : TSourceLog of object
    TOnGetSourceStatus = procedure ( Sender : TObject ; Code : TSourceLog ; var ReadOnly : boolean ) of object
    TOnDeleteSource = procedure ( Sender : TObject ; Code : TSourceLog ; Pos , Len : integer ) of object
    TOnGetFileName = function ( Sender : TObject ; Code : TSourceLog ) : string of object
    TOnCheckFileOnDisk = function ( Code : TSourceLog ) : boolean of object
    TOnGetInitValues = function ( Scanner : TLinkScanner ; Code : TSourceLog ; out ChangeStep : integer ) : TExpressionEvaluator of object
    TOnIncludeCode = procedure ( ParentCode , IncludeCode : TSourceLog ) of object
    TOnSetWriteLock = procedure ( Lock : boolean ) of object
    TLSOnGetGlobalChangeSteps = procedure ( out SourcesChangeStep , FilesChangeStep : int64 ; out InitValuesChangeStep : integer ) of object
    TLinkScannerProgress = function ( Sender : TLinkScanner ) : boolean of object
    TOnFindIncFileInFPCSrc = function ( Sender : TLinkScanner ; const IncName : string ; out ExpFilename : string ) : boolean of object

    { TSourceLink is used to map between the codefiles and the cleaned source }
    // start of skipped code due to IFDEFs {#3
    // end of skipped code due to IFDEFs #3}
    // e.g. {$I %FPCVERSION%}
    TSourceLinkKind = ( slkCode , slkMissingIncludeFile , slkSkipStart , slkSkipEnd , slkCompilerString )
    TSourceLinkKinds = set of TSourceLinkKind
    PSourceLink = ^ TSourceLink
    TSourceLink = record:
        CleanedPos : integer
        SrcPos : integer
        Code : TSourceLog
        Kind : TSourceLinkKind
        Next : PSourceLink

    TSourceLinkMacro = record:
        Name : PChar
        Code : TSourceLog
        Src : string
        SrcFilename : string
        StartPos , EndPos : integer
    PSourceLinkMacro = ^ TSourceLinkMacro

    { TSourceChangeStep is used to save the ChangeStep of every used file
    A ChangeStep is switching to or from an include file }
    PSourceChangeStep = ^ TSourceChangeStep
    TSourceChangeStep = record:
        Code : TSourceLog
        ChangeStep : integer
        Next : PSourceChangeStep

    // undefined
    // init, but do not scan any code
    // read till source type (e.g. keyword program or unit)
    // read till source name
    // read till keyword interface
    // uses section of interface/program
    // uses section of interface/program
    // scan at least to interface end (e.g. till implementation keyword)
    // uses section of implementation
    // uses section of implementation
    // scan till 'end.'
    TLinkScannerRange = ( lsrNone , lsrInit , lsrSourceType , lsrSourceName , lsrInterfaceStart , lsrMainUsesSectionStart , lsrMainUsesSectionEnd , lsrImplementationStart , lsrImplementationUsesSectionStart , lsrImplementationUsesSectionEnd , lsrInitializationStart , lsrFinalizationStart , lsrEnd )

    // {}
    // (* *)
    // //
    TCommentStyle = ( CommentNone , CommentCurly , CommentRound , CommentLine )

    TCompilerMode = ( cmFPC , cmDELPHI , cmDELPHIUNICODE , cmTP , cmOBJFPC , cmMacPas , cmISO , cmExtPas )
const
    // upper case
    CompilerModeNames : array [ TCompilerMode ] of string = ( 'FPC' , 'DELPHI' , 'DELPHIUNICODE' , 'TP' , 'OBJFPC' , 'MACPAS' , 'ISO' , 'EXTENDEDPASCAL' )
type

    { TCompilerModeSwitch - see fpc/compiler/globtype.pas  tmodeswitch }
    //cms_FPC,cms_ObjFPC,cms_Delphi,cms_TP7,cms_Mac,cms_ISO,cms_ExtPas,
    { ? }
    { delphi class model }
    { load objpas unit }
    { result in functions }
    { pchar 2 string conversion }
    { cvar variable directive }
    { nested comments }
    { tp style procvars (no @ needed) }
    { macpas style procvars }
    { repeating forward declarations is needed }
    { allows the assignement of pointers to  procedure variables }
    { does auto dereferencing of struct. vars, e.g. a.b -> a^.b }
    { initialization/finalization for units }
    { ansistring turned on by default }
    { support the calling convention OUT }
    { support default parameters }
    { support hint directives }
    { allow locals/paras to have duplicate names of globals }
    { allow properties }
    { allow inline proc directive }
    { allow exception-related keywords }
    { support interfacing with Objective-C (1.0) }
    { support interfacing with Objective-C (2.0), includes cmsObjectiveC1 }
    { support nested procedural variables }
    { support non local gotos (like iso pascal) }
    { advanced record syntax with visibility sections, methods and properties }
    { unary minus like in iso pascal: same precedence level as binary minus/plus }
    { use system codepage as compiler codepage by default, emit ansistrings with system codepage }
    { allows declaring fields as "final", which means they must be initialised
                             in the (class) constructor and are constant from then on (same as final
                             fields in Java) }
    { makes the default string type in $h+ mode unicodestring rather than
                                ansistring; similarly, char becomes unicodechar rather than ansichar }
    { allows the declaration of "type helper" (non-Delphi) or "record helper"
                                  (Delphi) for primitive types }
    { support for http://en.wikipedia.org/wiki/Blocks_(C_language_extension) }
    { I/O as it required by an ISO compatible compiler }
    { program parameters as it required by an ISO compatible compiler }
    { mod operation as it is required by an iso compatible compiler }
    { use Delphi compatible array operators instead of custom ones ("+") }
    { helpers can appear in multiple scopes simultaneously }
    { regular arrays can be implicitly converted to dynamic arrays }
    { enable attributes that are defined before the type they belong to }
    { _ can be used as separator to group digits in numbers }
    { infer types on calls of generic functions }
    { allow "reference to" function types }
    { allow anonymous functions }
    { Multiline strings }
    { allow if-, case- and try-except-expressions }
    { allow "not in" and "is not" operators}
    { allow "type of" operator }
    { pas2js: allow  class external [pkgname] name [symbol] }
    { pas2js: ignore attributes }
    { pas2js: treat class section 'published' as 'public' and typeinfo does not work on symbols declared with this switch }
    TCompilerModeSwitch = ( cmsAdd_pointer , cmsClass , cmsObjpas , cmsResult , cmsString_pchar , cmsCvar_support , cmsNested_comment , cmsTp_procvar , cmsMac_procvar , cmsRepeat_forward , cmsPointer_2_procedure , cmsAutoderef , cmsInitfinal , cmsDefault_ansistring , cmsOut , cmsDefault_para , cmsHintdirective , cmsDuplicate_names , cmsProperty , cmsDefault_inline , cmsExcept , cmsObjectiveC1 , cmsObjectiveC2 , cmsNestedProcVars , cmsNonLocalGoto , cmsAdvancedRecords , cmsISOLike_unary_minus , cmsSystemcodepage , cmsFinalFields , cmsDefault_unicodestring , cmsTypeHelpers , cmsCBlocks , cmsISOlike_IO , cmsISOLike_Program_Para , cmsISOLike_Mod , cmsArrayOperators , cmsMultiHelpers , cmsArray2dynarray , cmsPrefixedAttributes , cmsUnderscoreIsSeparator , cmsImplicitFunctionSpecialization , cmsFunctionReferences , cmsAnonymousFunctions , cmsMultiLineStrings , cmsStatementExpressions , cmsReorderedoperators , cmsTypeInquiry , cmsExternalClass , cmsIgnoreAttributes , cmsOmitRTTI )
    TCompilerModeSwitches = set of TCompilerModeSwitch
const
    // see fpc/compiler/globals.pp
    // cmFPC
    // cmDELPHI
    // cmDELPHIUNICODE
    // cmTP
    // cmOBJFPC
    // cmMacPas
    // cmISO
    // cmExtPas
    DefaultCompilerModeSwitches : array [ TCompilerMode ] of TCompilerModeSwitches = ( [ cmsString_pchar , cmsNested_comment , cmsRepeat_forward , cmsCvar_support , cmsInitfinal , cmsHintdirective , cmsProperty , cmsDefault_inline ] , [ cmsClass , cmsObjpas , cmsResult , cmsString_pchar , cmsPointer_2_procedure , cmsAutoderef , cmsTp_procvar , cmsInitfinal , cmsDefault_ansistring , cmsOut , cmsDefault_para , cmsDuplicate_names , cmsHintdirective , cmsProperty , cmsDefault_inline , cmsExcept , cmsAdvancedRecords , cmsPrefixedAttributes , cmsArrayOperators , cmsUnderscoreIsSeparator , cmsFunctionReferences , cmsAnonymousFunctions , cmsStatementExpressions ] , [ cmsClass , cmsObjpas , cmsResult , cmsString_pchar , cmsPointer_2_procedure , cmsAutoderef , cmsTp_procvar , cmsInitfinal , cmsOut , cmsDefault_para , cmsDuplicate_names , cmsHintdirective , cmsProperty , cmsDefault_inline , cmsExcept , cmsAdvancedRecords , cmsSystemcodepage , cmsDefault_unicodestring , cmsPrefixedAttributes , cmsArrayOperators , cmsUnderscoreIsSeparator , cmsFunctionReferences , cmsAnonymousFunctions , cmsStatementExpressions ] , [ cmsTp_procvar , cmsDuplicate_names ] , [ cmsClass , cmsObjpas , cmsResult , cmsString_pchar , cmsNested_comment , cmsRepeat_forward , cmsCvar_support , cmsInitfinal , cmsOut , cmsDefault_para , cmsHintdirective , cmsProperty , cmsDefault_inline , cmsExcept , cmsTypeInquiry ] , [ cmsCvar_support , cmsMac_procvar , cmsNestedProcVars , cmsNonLocalGoto , cmsISOLike_unary_minus , cmsDefault_inline ] , [ cmsTp_procvar , cmsDuplicate_names , cmsNestedProcVars , cmsNonLocalGoto , cmsISOLike_unary_minus ] , [ cmsTp_procvar , cmsDuplicate_names , cmsNestedProcVars , cmsNonLocalGoto , cmsISOLike_unary_minus , cmsISOlike_IO , cmsISOLike_Program_Para , cmsISOLike_Mod , cmsTypeInquiry ] )
    cmAllModesWithGeneric = [ cmDELPHI , cmDELPHIUNICODE , cmOBJFPC ]
    Pas2jsFixedModeswitches = [ cmsArray2dynarray , cmsArrayOperators , cmsFunctionReferences , cmsAnonymousFunctions ]

    // upper case (see fpc/compiler/globtype.pas  modeswitchstr )
    CompilerModeSwitchNames : array [ TCompilerModeSwitch ] of string = ( 'POINTERARITHMETICS' , 'CLASS' , 'OBJPAS' , 'RESULT' , 'PCHARTOSTRING' , 'CVAR' , 'NESTEDCOMMENTS' , 'CLASSICPROCVARS' , 'MACPROCVARS' , 'REPEATFORWARD' , 'POINTERTOPROCVAR' , 'AUTODEREF' , 'INITFINAL' , 'ANSISTRINGS' , 'OUT' , 'DEFAULTPARAMETERS' , 'HINTDIRECTIVE' , 'DUPLICATELOCALS' , 'PROPERTIES' , 'ALLOWINLINE' , 'EXCEPTIONS' , 'OBJECTIVEC1' , 'OBJECTIVEC2' , 'NESTEDPROCVARS' , 'NONLOCALGOTO' , 'ADVANCEDRECORDS' , 'ISOUNARYMINUS' , 'SYSTEMCODEPAGE' , 'FINALFIELDS' , 'UNICODESTRINGS' , 'TYPEHELPERS' , 'CBLOCKS' , 'ISOIO' , 'ISOPROGRAMPARAS' , 'ISOMOD' , 'ARRAYOPERATORS' , 'MULTIHELPERS' , 'ARRAYTODYNARRAY' , 'PREFIXEDATTRIBUTES' , 'UNDERSCOREISSEPARATOR' , 'IMPLICITFUNCTIONSPECIALIZATION' , 'FUNCTIONREFERENCES' , 'ANONYMOUSFUNCTIONS' , 'MULTILINESTRINGS' , 'STATEMENTEXPRESSIONS' , 'REORDEREDOPERATORS' , 'TYPEINQUIRY' , 'EXTERNALCLASS' , 'IGNOREATTRIBUTES' , 'OMITRTTI' )

type
    TPascalCompiler = ( pcFPC , pcDelphi , pcPas2js )
const
    // upper case
    PascalCompilerNames : array [ TPascalCompiler ] of string = ( 'FPC' , 'DELPHI' , 'PAS2JS' )
    // + p  if TCompilerMode=cmMacPas
    PascalCompilerUnitExt : array [ TPascalCompiler ] of string = ( 'pp;pas;ppu' , 'pas;dcu' , 'pas;pp;pcu;pju' )
    // + p  if TCompilerMode=cmMacPas
    PascalCompilerSrcExt : array [ TPascalCompiler ] of string = ( 'pp;pas' , 'pas' , 'pas;pp' )

type
    TLSSkippingDirective = ( lssdNone , lssdTillElse , lssdTillEndIf )

    // if
    // else
    // end
    // misc
    TLSDirectiveKind = ( lsdkNone , lsdkIf , lsdkIfC , lsdkIfDef , lsdkIfNDef , lsdkIfOpt , lsdkElIfC , lsdkElse , lsdkElseC , lsdkElseIf , lsdkEndC , lsdkEndif , lsdkIfEnd , lsdkDefine , lsdkInclude , lsdkIncludePath , lsdkLongSwitch , lsdkMacro , lsdkMode , lsdkModeSwitch , lsdkSetC , lsdkShortSwitch , lsdkThreading , lsdkUndef )
    TLSDirectiveKinds = set of TLSDirectiveKind
const
    lsdkAllIf = [ lsdkIf , lsdkIfC , lsdkIfDef , lsdkIfNDef , lsdkIfOpt ]
    lsdkAllElse = [ lsdkElIfC , lsdkElse , lsdkElseC , lsdkElseIf ]
    lsdkAllEnd = [ lsdkEndC , lsdkEndif , lsdkIfEnd ]

type
    // was executed
    // was executed, but expression result was false and following code was skipped
    // was not executed
    TLSDirectiveState = ( lsdsActive , lsdsInactive , lsdsSkipped )
    TLSDirectiveStates = set of TLSDirectiveState

    TLSDirective = record:
        CleanPos : integer
        Level : integer
        State : TLSDirectiveState
        Code : Pointer
        // TCodeBuffer
        SrcPos : integer
        // 1-based position in Code
        Kind : TLSDirectiveKind
    PLSDirective = ^ TLSDirective
    PPLSDirective = ^ PLSDirective

type
    { TMissingIncludeFile is a missing include file together with all
    params involved in the search }
    TMissingIncludeFile = class:
        public
        IncludePath : string
        Filename : string
        constructor Create ( const AFilename , AIncludePath : string )
        function CalcMemSize : PtrUInt

    { TMissingIncludeFiles is a list of TMissingIncludeFile }
    TMissingIncludeFiles = class ( TList ):
        private
        function GetIncFile ( Index : Integer ) : TMissingIncludeFile
        procedure SetIncFile ( Index : Integer ; const AValue : TMissingIncludeFile )
        public
        procedure Clear; override;
        procedure Delete ( Index : Integer )
        function CalcMemSize : PtrUInt
        property Items [ Index : Integer ] : TMissingIncludeFile read GetIncFile write SetIncFile
        default

    TDirectiveSequenceItemValue = record:
        CleanPos : integer
        Value : string

    TSequenceDirective = ( sdScopedEnums )

    TDirectiveSequenceItem = class:
        private
        FItems : array of TDirectiveSequenceItemValue
        FLastItem : integer
        public
        constructor Create
        procedure Add ( const AValue : string ; ACleanPos : integer )
        function FindValue ( const ACleanPos : integer ; out Value : string ) : Boolean
        procedure Clear ( FreeMemory : boolean )
        function CalcMemSize : PtrUInt

    TDirectiveSequence = class:
        private
        FDirectives : array [ TSequenceDirective ] of TDirectiveSequenceItem
        public
        constructor Create
        destructor Destroy; override;
        procedure Add ( ADirective : TSequenceDirective ; const ADirectiveValue : string ; ACleanPos : Integer )
        function FindValue ( ADirective : TSequenceDirective ; ACleanPos : Integer ; out Value : string ) : Boolean
        procedure Clear ( FreeMemory : boolean )

        function CalcMemSize : PtrUInt

    { LinkScanner Token Types }
    // no more tokens
    TLSTokenType = ( lsttNone , lsttSrcEnd , lsttWord , lsttEqual , lsttPoint , lsttSemicolon , lsttComma , lsttStringConstant , lsttEnd )

    { Error handling }

    { ELinkScannerError }

    ELinkScannerError = class ( Exception ):
        Sender : TLinkScanner
        Id : int64
        constructor Create ( ASender : TLinkScanner ; TheId : int64 ; const AMessage : string )

    ELinkScannerErrors = class of ELinkScannerError

    ELinkScannerAbort = class ( ELinkScannerError )
    ELinkScannerConsistency = class ( ELinkScannerError )

    { ELinkScannerEditError }

    ELinkScannerEditError = class ( ELinkScannerError ):
        Buffer : Pointer
        BufferPos : integer
        constructor Create ( ASender : TLinkScanner ; TheId : int64 ; const AMessage : string ; ABuffer : Pointer ; ABufferPos : integer )

    // used source buffers changed
    // used init values changed
    // used files on disk changed
    TLinkScannerState = ( lssSourcesChanged , lssInitValuesChanged , lssFilesChanged , lssIgnoreMissingIncludeFiles )
    TLinkScannerStates = set of TLinkScannerState

    { TLinkScanner }

    TLinkScanner = class ( TObject ):
        private
        FLinks : PSourceLink
        // list of TSourceLink, sorted for CleanedPos
        FLinkCount : integer
        FLinkCapacity : integer
        FCleanedSrc : string
        FLastCleanedSrcLen : integer
        FOnGetFileName : TOnGetFileName
        FOnGetSourceStatus : TOnGetSourceStatus
        FOnLoadSource : TOnLoadSource
        FOnDeleteSource : TOnDeleteSource
        FOnCheckFileOnDisk : TOnCheckFileOnDisk
        FOnGetInitValues : TOnGetInitValues
        FOnIncludeCode : TOnIncludeCode
        FOnProgress : TLinkScannerProgress
        FIgnoreErrorAfterCode : TSourceLog
        FIgnoreErrorAfterCursorPos : integer
        FInitValues : TExpressionEvaluator
        FInitValuesChangeStep : integer
        FSourceChangeSteps : TFPList
        // list of PSourceChangeStep sorted with Code
        FChangeStep : integer
        FMainSourceFilename : string
        FMainCode : TSourceLog
        FScanTill : TLinkScannerRange
        FNestedComments : boolean
        // for speed reasons keep this flag redundant with the CompilerModeSwitches
        FStates : TLinkScannerStates
        FHiddenUsedUnits : string
        // comma separated
        // global write lock
        FOnSetGlobalWriteLock : TOnSetWriteLock
        FGlobalSourcesChangeStep : int64
        FGlobalFilesChangeStep : int64
        FGlobalInitValuesChangeStep : integer
        function GetLinks ( Index : integer ) : TSourceLink; inline;
        function GetLinkP ( Index : integer ) : PSourceLink; inline;
        procedure SetLinks ( Index : integer ; const Value : TSourceLink )
        procedure SetSource ( ACode : TSourceLog )
        // set current source
        procedure AddSourceChangeStep ( ACode : TSourceLog ; AChangeStep : integer )
        procedure AddLink ( ASrcPos : integer ; ACode : TSourceLog ; AKind : TSourceLinkKind = slkCode )
        procedure IncreaseChangeStep; inline;
        procedure SetMainCode ( const Value : TSourceLog )
        procedure SetScanTill ( const Value : TLinkScannerRange )
        function GetIgnoreMissingIncludeFiles : boolean
        procedure SetIgnoreMissingIncludeFiles ( const Value : boolean )
        function TokenIs ( const AToken : string ) : boolean
        function UpTokenIs ( const AToken : string ) : boolean
        private
        // parsing
        CommentStyle : TCommentStyle
        CommentLevel : integer
        CommentStartPos : integer
        // position of '{', '(*', '//'
        CommentInnerStartPos : integer
        // position after '{', '(*', '//'
        CommentInnerEndPos : integer
        // position of '}', '*)', #10
        CommentEndPos : integer
        // postion after '}', '*)', #10
        CopiedSrcPos : integer
        IfLevel : integer
        procedure ReadNextToken
        function ReturnFromIncludeFileAndIsEnd : boolean
        function ReadIdentifier : string
        function ReadUpperIdentifier : string
        procedure ReadSpace; inline;
        procedure ReadCurlyComment
        procedure ReadLineComment
        procedure ReadRoundComment
        procedure CommentEndNotFound ( id : int64 )
        procedure EndComment; inline;
        procedure IncCommentLevel; inline;
        procedure DecCommentLevel; inline;
        procedure HandleDirective
        procedure UpdateCleanedSource ( NewCopiedSrcPos : integer )
        function ReturnFromIncludeFile : boolean
        function ParseKeyWord ( StartPos : integer ; LastTokenType : TLSTokenType ) : boolean
        function DoEndToken : boolean; inline;
        function DoSourceTypeToken : boolean; inline;
        function DoInterfaceToken : boolean; inline;
        function DoImplementationToken : boolean; inline;
        function DoFinalizationToken : boolean; inline;
        function DoInitializationToken : boolean; inline;
        function DoUsesToken : boolean; inline;
        function TokenIsWord ( p : PChar ) : boolean; inline;
        private
        // directives
        FDirectives : PLSDirective
        FDirectivesCount : integer
        FDirectivesCapacity : integer
        FDirectivesSorted : PPLSDirective
        // array of PLSDirective to items of FDirectives
        FDirectiveName : string
        FDirectiveCleanPos : integer
        FDirectivesStored : boolean
        FDirectoryCachePool : TCTDirectoryCachePool
        FIsDelphiMode : boolean
        FMacrosOn : boolean
        FMissingIncludeFiles : TMissingIncludeFiles
        FIncludeStack : TFPList
        // list of TSourceLink
        FOnFindIncFileInFPCSrcDir : TOnFindIncFileInFPCSrc
        FOnGetGlobalChangeSteps : TLSOnGetGlobalChangeSteps
        FSkippingDirectives : TLSSkippingDirective
        FSkipIfLevel : integer
        FStoreDirectives : integer
        FCompilerMode : TCompilerMode
        FCompilerModeSwitches : TCompilerModeSwitches
        FPascalCompiler : TPascalCompiler
        FMacros : PSourceLinkMacro
        FMacroCount , fMacroCapacity : integer
        FDirectiveSequence : TDirectiveSequence
        function GetDirectives ( Index : integer ) : PLSDirective; inline;
        function GetDirectivesSorted ( Index : integer ) : PLSDirective; inline;
        procedure SetCompilerMode ( const AValue : TCompilerMode )
        procedure SetPascalCompiler ( const AValue : TPascalCompiler )
        procedure SkipTillEndifElse ( SkippingUntil : TLSSkippingDirective )
        procedure SortDirectives
        function InternalIfDirective : boolean
        procedure EndSkipping
        procedure AddSkipComment ( IsStart : boolean )
        procedure SetDirectiveValueWithSequence ( ADirective : TSequenceDirective ; const ADirectiveValue : string )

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
        function UndefDirective : boolean
        function SetCDirective : boolean
        function IncludeDirective : boolean
        function IncludePathDirective : boolean
        function ShortSwitchDirective : boolean
        function ReadNextSwitchDirective : boolean
        function LongSwitchDirective : boolean
        function LongSwitchDirectiveWithSequence ( const ADirective : TSequenceDirective ) : boolean
        function MacroDirective : boolean
        function ModeDirective : boolean
        function ModeSwitchDirective : boolean
        function ThreadingDirective : boolean
        function DoDirective ( StartPos , DirLen : integer ) : boolean

        function IncludeFile ( const AFilename : string ) : boolean
        procedure PushIncludeLink ( ACleanedPos , ASrcPos : integer ; ACode : TSourceLog )
        function PopIncludeLink : TSourceLink
        function GetIncludeFileIsMissing : boolean
        function MissingIncludeFilesNeedsUpdate : boolean
        procedure ClearMissingIncludeFiles

        // code macros
        procedure AddMacroValue ( MacroName : PChar ; ValueStart , ValueEnd : integer )
        procedure ClearMacros
        function IndexOfMacro ( MacroName : PChar ; InsertPos : boolean ) : integer
        procedure AddMacroSource ( MacroID : integer )
        protected
        // error: the error is in range Succ(ScannedRange)
        LastErrorMessage : string
        LastErrorSrcPos : integer
        LastErrorCode : TSourceLog
        LastErrorIsValid : boolean
        LastErrorBehindIgnorePosition : boolean
        LastErrorCheckedForIgnored : boolean
        LastErrorId : int64
        CleanedIgnoreErrorAfterPosition : integer
        // ignore if valid and >=
        procedure RaiseExceptionFmt ( id : int64 ; const AMessage : string ; const Args : array of const )
        procedure RaiseException ( id : int64 ; const AMessage : string )
        procedure RaiseExceptionClass ( id : int64 ; const AMessage : string ; ExceptionClass : ELinkScannerErrors )
        procedure RaiseEditException ( id : int64 ; const AMessage : string ; ABuffer : Pointer ; ABufferPos : integer )
        procedure RaiseConsistencyException ( id : int64 ; const AMessage : string )
        procedure ClearLastError
        procedure RaiseLastError
        procedure DoCheckAbort
        public
        // current values, positions, source, flags
        CleanedLen : integer
        Src : string
        // current parsed source (= TCodeBuffer(Code).Source)
        SrcPos : integer
        // current position (1-based in Src)
        TokenStart : integer
        // start position of current token
        TokenType : TLSTokenType
        SrcLen : integer
        // length of current source
        Code : TSourceLog
        // current code object (TCodeBuffer)
        Values : TExpressionEvaluator
        SrcFilename : string
        // current parsed filename (= TCodeBuffer(Code).Filename)
        IsUnit : boolean
        SourceName : string

        ScannedRange : TLinkScannerRange
        // excluding the section with a syntax error

        function MainFilename : string
        property ChangeStep : integer read FChangeStep
        // see CTInvalidChangeStamp

        // links
        property Links [ Index : integer ] : TSourceLink read GetLinks write SetLinks
        property LinkP [ Index : integer ] : PSourceLink read GetLinkP
        property LinkCount : integer read FLinkCount
        function LinkIndexAtCleanPos ( ACleanPos : integer ) : integer
        function LinkIndexAtCursorPos ( ACursorPos : integer ; ACode : TSourceLog ) : integer
        function LinkSize ( Index : integer ) : integer
        function LinkSize_Inline ( Index : integer ) : integer; inline;
        function LinkCleanedEndPos ( Index : integer ) : integer
        function LinkCleanedEndPos_Inline ( Index : integer ) : integer; inline;
        function LinkSourceLog ( Index : integer ) : TSourceLog
        function FindFirstSiblingLink ( LinkIndex : integer ) : integer
        function FindParentLink ( LinkIndex : integer ) : integer
        function LinkIndexNearCursorPos ( ACursorPos : integer ; ACode : TSourceLog ; var CursorInLink : boolean ) : integer
        function CreateTreeOfSourceCodes : TAVLTree

        // directives
        property Directives [ Index : integer ] : PLSDirective read GetDirectives
        property DirectivesSorted [ Index : integer ] : PLSDirective read GetDirectivesSorted
        // sorted for Code and SrcPos
        property DirectiveCount : integer read FDirectivesCount
        procedure ClearDirectives ( FreeMemory : boolean )
        // store directives on next Scan
        function StoreDirectives : boolean; inline;
        procedure DemandStoreDirectives
        // increase internal counter to StoreDirectives
        procedure ReleaseStoreDirectives
        // decrease internal counter to StoreDirectives
        property DirectivesStored : boolean read FDirectivesStored
        // directives were stored on last scan
        function FindDirective ( aCode : Pointer ; aSrcPos : integer ; out FirstSortedIndex , LastSortedIndex : integer ) : boolean
        function FindFirstDirective ( aCode : Pointer ; aSrcPos : integer ; const AllowedStates : TLSDirectiveStates ) : PLSDirective
        function GetDirectiveValueAt ( ADirective : TSequenceDirective ; ACleanPos : integer ) : string

        // source mapping (Cleaned <-> Original)
        function CleanedSrc : string
        function CursorToCleanPos ( ACursorPos : integer ; ACode : TSourceLog ; out ACleanPos : integer ) : integer
        // 0=valid CleanPos
        //-1=CursorPos was skipped, CleanPos between two links
        // 1=CursorPos beyond scanned code
        function CleanedPosToCursor ( ACleanedPos : integer ; out ACursorPos : integer ; out ACode : Pointer ) : boolean
        function CleanedPosToStr ( ACleanedPos : integer ) : string
        function LastErrorIsInFrontOfCleanedPos ( ACleanedPos : integer ) : boolean
        procedure RaiseLastErrorIfInFrontOfCleanedPos ( ACleanedPos : integer )

        // ranges
        function WholeRangeIsWritable ( CleanStartPos , CleanEndPos : integer ; ErrorOnFail : boolean ) : boolean
        procedure FindCodeInRange ( CleanStartPos , CleanEndPos : integer ; UniqueSortedCodeList : TFPList )
        procedure DeleteRange ( CleanStartPos , CleanEndPos : integer )

        // scanning
        procedure Scan ( Range : TLinkScannerRange ; CheckFilesOnDisk : boolean )
        function UpdateNeeded ( Range : TLinkScannerRange ; CheckFilesOnDisk : boolean ) : boolean
        procedure SetIgnoreErrorAfter ( ACursorPos : integer ; ACode : TSourceLog )
        procedure ClearIgnoreErrorAfter
        function IgnoreErrAfterPositionIsInFrontOfLastErrMessage : boolean
        function IgnoreErrorAfterCleanedPos : integer
        // before using this, check if valid!
        function IgnoreErrorAfterValid : boolean
        function CleanPosIsAfterIgnorePos ( CleanPos : integer ) : boolean
        function LoadSourceCaseLoUp ( const AFilename : string ; AllowVirtual : boolean = false ) : TSourceLog
        // epxanded filename or virtual file
        function LoadIncludeFile ( const AFilename : string ; AllowVirtual : boolean = false ) : TSourceLog
        // trying different case and extensions, does not search in include path
        class function GetPascalCompiler ( Evals : TExpressionEvaluator ) : TPascalCompiler

        function SearchIncludeFile ( AFilename : string ; out NewCode : TSourceLog ; var MissingIncludeFile : TMissingIncludeFile ) : boolean
        // search in includepath
        {$IFDEF GuessMisplacedIfdef}
        function GuessMisplacedIfdefEndif ( StartCursorPos : integer ; StartCode : pointer ; out EndCursorPos : integer ; out EndCode : Pointer ) : boolean
        {$ENDIF}
        function GetHiddenUsedUnits : string
        // comma separated

        // global write lock
        procedure ActivateGlobalWriteLock
        procedure DeactivateGlobalWriteLock
        property OnGetGlobalChangeSteps : TLSOnGetGlobalChangeSteps read FOnGetGlobalChangeSteps write FOnGetGlobalChangeSteps
        property OnSetGlobalWriteLock : TOnSetWriteLock read FOnSetGlobalWriteLock write FOnSetGlobalWriteLock

        // properties
        property DirectoryCachePool : TCTDirectoryCachePool read FDirectoryCachePool write FDirectoryCachePool
        property OnLoadSource : TOnLoadSource read FOnLoadSource write FOnLoadSource
        property OnDeleteSource : TOnDeleteSource read FOnDeleteSource write FOnDeleteSource
        property OnGetSourceStatus : TOnGetSourceStatus read FOnGetSourceStatus write FOnGetSourceStatus
        property OnGetFileName : TOnGetFileName read FOnGetFileName write FOnGetFileName
        property OnCheckFileOnDisk : TOnCheckFileOnDisk read FOnCheckFileOnDisk write FOnCheckFileOnDisk
        property OnGetInitValues : TOnGetInitValues read FOnGetInitValues write FOnGetInitValues
        property OnIncludeCode : TOnIncludeCode read FOnIncludeCode write FOnIncludeCode
        property OnProgress : TLinkScannerProgress read FOnProgress write FOnProgress
        property OnFindIncFileInFPCSrcDir : TOnFindIncFileInFPCSrc read FOnFindIncFileInFPCSrcDir write FOnFindIncFileInFPCSrcDir
        property IgnoreMissingIncludeFiles : boolean read GetIgnoreMissingIncludeFiles write SetIgnoreMissingIncludeFiles
        property InitialValues : TExpressionEvaluator read FInitValues write FInitValues
        property MainCode : TSourceLog read FMainCode write SetMainCode
        property IncludeFileIsMissing : boolean read GetIncludeFileIsMissing
        property NestedComments : boolean read FNestedComments
        property CompilerMode : TCompilerMode read FCompilerMode write SetCompilerMode
        property CompilerModeSwitches : TCompilerModeSwitches read FCompilerModeSwitches write FCompilerModeSwitches
        property PascalCompiler : TPascalCompiler read FPascalCompiler write SetPascalCompiler
        property IsDelphiMode : boolean read FIsDelphiMode
        property ScanTill : TLinkScannerRange read FScanTill write SetScanTill

        procedure Clear
        procedure ConsistencyCheck
        procedure WriteDebugReport
        procedure CalcMemSize ( Stats : TCTMemStats )
        constructor Create
        destructor Destroy; override;

    //----------------------------------------------------------------------------

    // memory system for PSourceLink(s)
    TPSourceLinkMemManager = class ( TCodeToolMemManager ):
        protected
        procedure FreeFirstItem; override;
        public
        procedure DisposePSourceLink ( Link : PSourceLink )
        function NewPSourceLink : PSourceLink

    // memory system for PSourceLink(s)
    TPSourceChangeStepMemManager = class ( TCodeToolMemManager ):
        protected
        procedure FreeFirstItem; override;
        public
        procedure DisposePSourceChangeStep ( Step : PSourceChangeStep )
        function NewPSourceChangeStep : PSourceChangeStep

const
    DirectiveSequenceName : array [ TSequenceDirective ] of string = ( 'SCOPEDENUMS' )
var
    CompilerModeVars : array [ TCompilerMode ] of string

    PSourceLinkMemManager : TPSourceLinkMemManager
    PSourceChangeStepMemManager : TPSourceChangeStepMemManager

function StrToCompilerMode ( const aName : string ) : TCompilerMode
function StrToPascalCompiler ( const aName : string ) : TPascalCompiler

procedure AddCodeToUniqueList ( ACode : Pointer ; UniqueSortedCodeList : TFPList )
function IndexOfCodeInUniqueList ( ACode : Pointer ; UniqueSortedCodeList : TList ) : integer
function IndexOfCodeInUniqueList ( ACode : Pointer ; UniqueSortedCodeList : TFPList ) : integer
function dbgs ( r : TLinkScannerRange ) : string; overload;
function dbgs ( const ModeSwitches : TCompilerModeSwitches ) : string; overload;
function dbgs ( k : TSourceLinkKind ) : string; overload;
function dbgs ( s : TLSDirectiveState ) : string; overload;
function dbgs ( s : TLSDirectiveKind ) : string; overload;
implementation

// useful procs ----------------------------------------------------------------

function IndexOfCodeInUniqueList ( ACode : Pointer ; UniqueSortedCodeList : TList ) : integer:
    var
        l , m , r : integer
    l := 0
    r := UniqueSortedCodeList . Count - 1
    m := 0
    while r >= l do:
        m := ( l + r ) shr 1
        if ACode < UniqueSortedCodeList [ m ] then:
            r := m - 1
        else if ACode > UniqueSortedCodeList [ m ] then:
            l := m + 1
        else:
            Result := m
            exit
    Result := - 1

function IndexOfCodeInUniqueList ( ACode : Pointer ; UniqueSortedCodeList : TFPList ) : integer:
    var
        l , m , r : integer
    l := 0
    r := UniqueSortedCodeList . Count - 1
    m := 0
    while r >= l do:
        m := ( l + r ) shr 1
        if ACode < UniqueSortedCodeList [ m ] then:
            r := m - 1
        else if ACode > UniqueSortedCodeList [ m ] then:
            l := m + 1
        else:
            Result := m
            exit
    Result := - 1

function dbgs ( r : TLinkScannerRange ) : string; overload:
    WriteStr ( Result , r )

function dbgs ( const ModeSwitches : TCompilerModeSwitches ) : string:
    var
        ms : TCompilerModeSwitch
    Result := ''
    for ms := Low ( TCompilerModeSwitches ) to high ( TCompilerModeSwitches ) do:
        if ms in ModeSwitches then:
            Result := Result + CompilerModeSwitchNames [ ms ] + ','
    System . Delete ( Result , length ( Result ) , 1 )
    // cut comma
    Result := '[' + Result + ']'

function dbgs ( k : TSourceLinkKind ) : string:
    case k of:
        slkCode:
            Result := 'Code'
        slkMissingIncludeFile:
            Result := 'MissingInc'
        slkSkipStart:
            Result := 'SkipStart'
        slkSkipEnd:
            Result := 'SkipEnd'
        else:
            Result := '?'

function dbgs ( s : TLSDirectiveState ) : string:
    case s of:
        lsdsActive:
            Result := 'Active'
        lsdsInactive:
            Result := 'Inactive'
        lsdsSkipped:
            Result := 'Skipped'

function dbgs ( s : TLSDirectiveKind ) : string:
    WriteStr ( Result , s )

function StrToCompilerMode ( const aName : string ) : TCompilerMode:
    for Result := low ( Result ) to high ( Result ) do:
        if SysUtils . CompareText ( aName , CompilerModeNames [ Result ] ) = 0 then:
            exit
    Result := cmFPC

function StrToPascalCompiler ( const aName : string ) : TPascalCompiler:
    for Result := low ( Result ) to high ( Result ) do:
        if SysUtils . CompareText ( aName , PascalCompilerNames [ Result ] ) = 0 then:
            exit
    Result := pcFPC

procedure AddCodeToUniqueList ( ACode : Pointer ; UniqueSortedCodeList : TFPList ):
    var
        l , m , r : integer
    l := 0
    r := UniqueSortedCodeList . Count - 1
    m := 0
    while r >= l do:
        m := ( l + r ) shr 1
        if ACode < UniqueSortedCodeList [ m ] then:
            r := m - 1
        else if ACode > UniqueSortedCodeList [ m ] then:
            l := m + 1
        else:
            exit
    if ( m < UniqueSortedCodeList . Count ) and ( ACode > UniqueSortedCodeList [ m ] ) then:
        inc ( m )
    UniqueSortedCodeList . Insert ( m , ACode )

function CompareUpToken ( const UpToken : string ; const Txt : string ; TxtStartPos , TxtEndPos : integer ) : boolean:
    var
        len , i : integer
    Result := false
    len := TxtEndPos - TxtStartPos
    if len <> length ( UpToken ) then:
        exit
    i := 1
    while i < len do:
        if ( UpToken [ i ] <> UpChars [ Txt [ TxtStartPos ] ] ) then:
            exit
        inc ( i )
        inc ( TxtStartPos )
    Result := true

function CompareLSDirectiveCodeSrcPos ( Item1 , Item2 : Pointer ) : Integer:
    var
        Dir1 : PLSDirective absolute Item1
        Dir2 : PLSDirective absolute Item2
    Result := ComparePointers ( Dir1 ^ . Code , Dir2 ^ . Code )
    if Result <> 0 then:
        exit
    Result := Dir1 ^ . SrcPos - Dir2 ^ . SrcPos

function CompareLSDirectiveCodeSrcPosCleanPos ( Item1 , Item2 : Pointer ) : Integer:
    var
        Dir1 : PLSDirective absolute Item1
        Dir2 : PLSDirective absolute Item2
    Result := ComparePointers ( Dir1 ^ . Code , Dir2 ^ . Code )
    if Result <> 0 then:
        exit
    Result := Dir1 ^ . SrcPos - Dir2 ^ . SrcPos
    if Result <> 0 then:
        exit
    Result := Dir1 ^ . CleanPos - Dir2 ^ . CleanPos

{ TDirectiveSequenceItem }

constructor TDirectiveSequenceItem . Create:
    FLastItem := - 1

procedure TDirectiveSequenceItem . Add ( const AValue : string ; ACleanPos : integer ):
    if ( FLastItem >= 0 ) and ( ACleanPos <= FItems [ FLastItem ] . CleanPos ) then:
        raise Exception . Create ( 'Internal error: TDirectiveSequenceItem.Add: ACleanPos not sorted.' )
    if Length ( FItems ) = 0 then:
        SetLength ( FItems , 1 )
    else if FLastItem = High ( FItems ) then:
        SetLength ( FItems , Length ( FItems ) + Min ( 128 , Length ( FItems ) ) )
    Inc ( FLastItem )
    FItems [ FLastItem ] . CleanPos := ACleanPos
    FItems [ FLastItem ] . Value := AValue

function TDirectiveSequenceItem . CalcMemSize : PtrUInt:
    var
        Item : TDirectiveSequenceItemValue
    Result := PtrUInt ( InstanceSize ) + PtrUInt ( Length ( FItems ) ) * PtrUInt ( SizeOf ( TDirectiveSequenceItemValue ) )

    for Item in FItems do:
        Inc ( Result , MemSizeString ( Item . Value ) )

procedure TDirectiveSequenceItem . Clear ( FreeMemory : boolean ):
    if FreeMemory then:
        SetLength ( FItems , 0 )
    FLastItem := - 1

function TDirectiveSequenceItem . FindValue ( const ACleanPos : integer ; out Value : string ) : Boolean:

    function BinarySearch : integer:
        var
            I , Max , Min : Integer
            ResIndex , ResCleanPos : integer
        Max := FLastItem
        Min := 0
        ResIndex := - 1
        ResCleanPos := - 1
        while ( Min <= Max ) do:
            I := ( Max + Min ) div 2
            if ( FItems [ I ] . CleanPos = ACleanPos ) then:
                Exit ( I )
            else if ( FItems [ I ] . CleanPos < ACleanPos ) then:
                if ResCleanPos < FItems [ I ] . CleanPos then:
                    //store the closest
                    ResIndex := I
                    ResCleanPos := FItems [ I ] . CleanPos
                Min := I + 1
            else:
                Max := I - 1
        Result := ResIndex
    var
        ItemIndex : integer
    ItemIndex := BinarySearch
    Result := ItemIndex >= 0
    if Result then:
        Value := FItems [ ItemIndex ] . Value
    else:
        Value := ''

{ TDirectiveSequence }

constructor TDirectiveSequence . Create:
    var
        I : TSequenceDirective
    for I := Low ( FDirectives ) to High ( FDirectives ) do:
        FDirectives [ I ] := TDirectiveSequenceItem . Create

procedure TDirectiveSequence . Add ( ADirective : TSequenceDirective ; const ADirectiveValue : string ; ACleanPos : Integer ):
    FDirectives [ ADirective ] . Add ( ADirectiveValue , ACleanPos )

function TDirectiveSequence . CalcMemSize : PtrUInt:
    var
        Item : TDirectiveSequenceItem
    Result := PtrUInt ( InstanceSize )

    for Item in FDirectives do:
        Inc ( Result , Item . CalcMemSize )

procedure TDirectiveSequence . Clear ( FreeMemory : boolean ):
    var
        Item : TDirectiveSequenceItem
    for Item in FDirectives do:
        Item . Clear ( FreeMemory )

destructor TDirectiveSequence . Destroy:
    var
        Item : TDirectiveSequenceItem
    for Item in FDirectives do:
        Item . Free

    inherited Destroy

function TDirectiveSequence . FindValue ( ADirective : TSequenceDirective ; ACleanPos : Integer ; out Value : string ) : Boolean:
    Result := FDirectives [ ADirective ] . FindValue ( ACleanPos , Value )

{ TLinkScanner }

// inline
function TLinkScanner . GetLinks ( Index : integer ) : TSourceLink:
    Result := FLinks [ Index ]

// inline
function TLinkScanner . GetLinkP ( Index : integer ) : PSourceLink:
    Result := @ FLinks [ Index ]

// inline
procedure TLinkScanner . IncreaseChangeStep:
    if FChangeStep = $7fffffff then:
        FChangeStep := - $7fffffff
    else:
        inc ( FChangeStep )

// inline
procedure TLinkScanner . ReadSpace:
    while ( SrcPos <= SrcLen ) and ( IsSpaceChar [ Src [ SrcPos ] ] ) do:
        inc ( SrcPos )

// inline
procedure TLinkScanner . EndComment:
    CommentStyle := CommentNone

// inline
procedure TLinkScanner . IncCommentLevel:
    if FNestedComments then:
        inc ( CommentLevel )
    else:
        CommentLevel := 1

// inline
procedure TLinkScanner . DecCommentLevel:
    if FNestedComments then:
        dec ( CommentLevel )
    else:
        CommentLevel := 0

// inline
function TLinkScanner . DoEndToken : boolean:
    TokenType := lsttEnd
    Result := true

// inline
function TLinkScanner . DoSourceTypeToken : boolean:
    // program, unit, library, package
    // unit unit1;
    // unit a.b.unit1 platform;
    // unit unit1 unimplemented;
    if ScannedRange <> lsrInit then:
        exit ( false )
    Result := true
    ScannedRange := lsrSourceType
    IsUnit := TokenIsWord ( 'UNIT' )
    if ScannedRange = ScanTill then:
        exit
    repeat:
        ReadNextToken
        // read identifier
        if TokenType = lsttWord then:
            if SourceName <> '' then:
                SourceName := SourceName + '.'
            SourceName := SourceName + GetIdentifier ( @ Src [ TokenStart ] )
            ReadNextToken
            // read ';' or '.' or hint modifier
    until TokenType <> lsttPoint
    ScannedRange := lsrSourceName
    if ScannedRange = ScanTill then:
        exit

// inline
function TLinkScanner . DoInterfaceToken : boolean:
    if ord ( ScannedRange ) >= ord ( lsrInterfaceStart ) then:
        exit ( false )
    ScannedRange := lsrInterfaceStart
    Result := true

// inline
function TLinkScanner . DoFinalizationToken : boolean:
    if ord ( ScannedRange ) >= ord ( lsrFinalizationStart ) then:
        exit ( false )
    ScannedRange := lsrFinalizationStart
    Result := true

// inline
function TLinkScanner . DoInitializationToken : boolean:
    if ord ( ScannedRange ) >= ord ( lsrInitializationStart ) then:
        exit ( false )
    ScannedRange := lsrInitializationStart
    Result := true

function TLinkScanner . DoUsesToken : boolean:
    // uses name, name in 'string';
    if ord ( ScannedRange ) <= ord ( lsrInterfaceStart ) then:
        ScannedRange := lsrMainUsesSectionStart
    else if ScannedRange = lsrImplementationStart then:
        ScannedRange := lsrImplementationUsesSectionStart
    else:
        exit ( false )
    repeat:
        // read unit name
        repeat:
            ReadNextToken
            if ( TokenType <> lsttWord ) or WordIsKeyWord . DoItCaseInsensitive ( @ Src [ SrcPos ] ) then:
                exit ( false )
            ReadNextToken
        until TokenType <> lsttPoint
        if TokenIs ( 'in' ) then:
            // read "in" filename
            ReadNextToken
            if TokenType = lsttStringConstant then:
                ReadNextToken
        if TokenType = lsttSemicolon then:
            break
        if TokenType <> lsttComma then:
            // syntax error -> this token does not belong to the uses section
            SrcPos := TokenStart
            break
    until false
    ScannedRange := succ ( ScannedRange )
    // lsrMainUsesSectionEnd, lsrImplementationUsesSectionEnd;
    Result := true

// inline
function TLinkScanner . DoImplementationToken : boolean:
    if ord ( ScannedRange ) >= ord ( lsrImplementationStart ) then:
        exit ( false )
    ScannedRange := lsrImplementationStart
    Result := true

// inline
function TLinkScanner . TokenIsWord ( p : PChar ) : boolean:
    Result := ( TokenType = lsttWord ) and ( CompareIdentifiers ( p , @ Src [ TokenStart ] ) = 0 )

// inline
function TLinkScanner . GetDirectives ( Index : integer ) : PLSDirective:
    Result := @ FDirectives [ Index ]

// inline
function TLinkScanner . GetDirectivesSorted ( Index : integer ) : PLSDirective:
    Result := FDirectivesSorted [ Index ]

function TLinkScanner . GetDirectiveValueAt ( ADirective : TSequenceDirective ; ACleanPos : integer ) : string:
    if not FDirectiveSequence . FindValue ( ADirective , ACleanPos , Result ) then:
        Result := FInitValues . Variables [ DirectiveSequenceName [ ADirective ] ]

// inline
function TLinkScanner . LinkSize_Inline ( Index : integer ) : integer:
    var
        Link : PSourceLink
    Link := @ FLinks [ Index ]
    if Index + 1 < LinkCount then:
        Result := Link [ 1 ] . CleanedPos - Link ^ . CleanedPos
    else:
        Result := CleanedLen - Link ^ . CleanedPos + 1

// inline
function TLinkScanner . LinkCleanedEndPos_Inline ( Index : integer ) : integer:
    var
        Link : PSourceLink
    Link := @ FLinks [ Index ]
    if Index + 1 < LinkCount then:
        Result := Link [ 1 ] . CleanedPos
    else:
        Result := CleanedLen + 1

// inline
function TLinkScanner . StoreDirectives : boolean:
    Result := FStoreDirectives > 0

procedure TLinkScanner . SortDirectives:
    var
        i : Integer
    // try to keep memory allocated
    ReAllocMem ( FDirectivesSorted , SizeOf ( Pointer ) * FDirectivesCapacity )
    for i := 0 to FDirectivesCount - 1 do:
        FDirectivesSorted [ i ] := @ FDirectives [ i ]
    for i := FDirectivesCount to FDirectivesCapacity - 1 do:
        FDirectivesSorted [ i ] := nil
    MergeSortWithLen ( PPointer ( FDirectivesSorted ) , FDirectivesCount , @ CompareLSDirectiveCodeSrcPosCleanPos )

procedure TLinkScanner . AddLink ( ASrcPos : integer ; ACode : TSourceLog ; AKind : TSourceLinkKind ):
    var
        NewCapacity : Integer
        Link : PSourceLink
    if ( LinkCount > 0 ) and ( FLinks [ FLinkCount - 1 ] . CleanedPos = CleanedLen + 1 ) then:
        // last link is empty => remove
        {$IFDEF ShowUpdateCleanedSrc}
        Link := @ FLinks [ FLinkCount - 1 ]
        debugln ( [ 'TLinkScanner.AddLink removing empty link: ' , dbgs ( Link ^ . Kind ) ] )
        {$ENDIF}
        dec ( FLinkCount )
    else if FLinkCount = FLinkCapacity then:
        NewCapacity := FLinkCapacity * 2
        if NewCapacity < 16 then:
            NewCapacity := 16
        ReAllocMem ( FLinks , NewCapacity * SizeOf ( TSourceLink ) )
        FLinkCapacity := NewCapacity
    Link := @ FLinks [ FLinkCount ]
    with Link ^ do:
        CleanedPos := CleanedLen + 1
        SrcPos := ASrcPos
        Code := ACode
        Kind := AKind
    inc ( FLinkCount )

function TLinkScanner . CleanedSrc : string:
    if length ( FCleanedSrc ) <> CleanedLen then:
        SetLength ( FCleanedSrc , CleanedLen )
    Result := FCleanedSrc
    if FLastCleanedSrcLen < CleanedLen then:
        FLastCleanedSrcLen := CleanedLen

procedure TLinkScanner . Clear:
    var
        i : integer
        PLink : PSourceLink
        PStamp : PSourceChangeStep
    IsUnit := false
    SourceName := ''
    FHiddenUsedUnits := ''
    ClearMacros
    ClearLastError
    ClearDirectives ( false )
    ClearMissingIncludeFiles
    for i := 0 to FIncludeStack . Count - 1 do:
        PLink := PSourceLink ( FIncludeStack [ i ] )
        PSourceLinkMemManager . DisposePSourceLink ( PLink )
    FIncludeStack . Clear
    FLinkCount := 0
    FCleanedSrc := ''
    for i := 0 to FSourceChangeSteps . Count - 1 do:
        PStamp := PSourceChangeStep ( FSourceChangeSteps [ i ] )
        PSourceChangeStepMemManager . DisposePSourceChangeStep ( PStamp )
    FSourceChangeSteps . Clear
    IncreaseChangeStep

constructor TLinkScanner . Create:
    inherited Create
    FInitValues := TExpressionEvaluator . Create
    Values := TExpressionEvaluator . Create
    FDirectiveSequence := TDirectiveSequence . Create
    IncreaseChangeStep
    FSourceChangeSteps := TFPList . Create
    FMainCode := nil
    FMainSourceFilename := ''
    FIncludeStack := TFPList . Create
    FPascalCompiler := pcFPC
    FCompilerMode := cmFPC
    FCompilerModeSwitches := DefaultCompilerModeSwitches [ CompilerMode ]
    FNestedComments := cmsNested_comment in CompilerModeSwitches

destructor TLinkScanner . Destroy:
    Clear
    ClearDirectives ( true )
    ReAllocMem ( FMacros , 0 )
    FreeAndNil ( FIncludeStack )
    FreeAndNil ( FSourceChangeSteps )
    FreeAndNil ( Values )
    FreeAndNil ( FDirectiveSequence )
    FreeAndNil ( FInitValues )
    ReAllocMem ( FLinks , 0 )
    inherited Destroy

function TLinkScanner . LinkSize ( Index : integer ) : integer:

    procedure IndexOutOfBounds:
        RaiseConsistencyException ( 20170422125948 , 'TLinkScanner.LinkSize index ' + IntToStr ( Index ) + ' out of bounds: 0..' + IntToStr ( LinkCount - 1 ) )

    if ( Index < 0 ) or ( Index >= LinkCount ) then:
        IndexOutOfBounds
    Result := LinkSize_Inline ( Index )

function TLinkScanner . LinkCleanedEndPos ( Index : integer ) : integer:
    Result := LinkSize ( Index ) + FLinks [ Index ] . CleanedPos

function TLinkScanner . LinkSourceLog ( Index : integer ) : TSourceLog:
    Result := FLinks [ Index ] . Code

function TLinkScanner . FindFirstSiblingLink ( LinkIndex : integer ) : integer:
    { find link at the start of the code
  e.g. The resulting link SrcPos is always 1
  
   if LinkIndex is in the main code, the result will be 0
   if LinkIndex is in an include file, the result will be the first link of
   the include file. If the include file is included multiple times, it is
   treated as if they are different files.
}
    var
        LastIndex : integer
    Result := LinkIndex
    if LinkIndex >= 0 then:
        LastIndex := LinkIndex
        while ( Result >= 0 ) do:
            if FLinks [ Result ] . Code = FLinks [ LinkIndex ] . Code then:
                if Links [ Result ] . SrcPos > FLinks [ LastIndex ] . SrcPos then:
                    // the include file was (in-)directly included by itself
                    // -> skip
                    Result := FindParentLink ( Result )
                else if FLinks [ Result ] . SrcPos = 1 then:
                    // start found
                    exit
                LastIndex := Result
            dec ( Result )

function TLinkScanner . FindParentLink ( LinkIndex : integer ) : integer:
    // a parent link is the link of the include directive
    // or in other words: the link in front of the first sibling link
    Result := FindFirstSiblingLink ( LinkIndex )
    if Result >= 0 then:
        dec ( Result )

function TLinkScanner . LinkIndexNearCursorPos ( ACursorPos : integer ; ACode : TSourceLog ; var CursorInLink : boolean ) : integer:
    // returns the nearest link at cursorpos
    // (either covering the cursorpos or in front)
    var
        CurLinkSize : integer
        BestLinkIndex : integer
    BestLinkIndex := - 1
    Result := 0
    CursorInLink := false
    while Result < LinkCount do:
        if ( ACode = FLinks [ Result ] . Code ) and ( ACursorPos >= FLinks [ Result ] . SrcPos ) then:
            CurLinkSize := LinkSize ( Result )
            if ACursorPos < FLinks [ Result ] . SrcPos + CurLinkSize then:
                CursorInLink := true
                exit
            else:
                if ( BestLinkIndex < 0 ) or ( FLinks [ BestLinkIndex ] . SrcPos < FLinks [ Result ] . SrcPos ) then:
                    BestLinkIndex := Result
        inc ( Result )
    Result := BestLinkIndex

function TLinkScanner . CreateTreeOfSourceCodes : TAVLTree:
    var
        CurCode : Pointer
        i : Integer
    Result := TAVLTree . Create ( @ ComparePointers )
    for i := 0 to LinkCount - 1 do:
        CurCode := FLinks [ i ] . Code
        if CurCode = nil then:
            continue
        if Result . Find ( CurCode ) = nil then:
            Result . Add ( CurCode )

procedure TLinkScanner . ClearDirectives ( FreeMemory : boolean ):
    FDirectivesCount := 0
    if FreeMemory then:
        ReAllocMem ( FDirectives , 0 )
        ReAllocMem ( FDirectivesSorted , 0 )
        FDirectivesCapacity := 0
    else:
        if FDirectivesSorted <> nil then:
            FDirectivesSorted [ 0 ] := nil
    FDirectiveSequence . Clear ( FreeMemory )

procedure TLinkScanner . DemandStoreDirectives:
    inc ( FStoreDirectives )

procedure TLinkScanner . ReleaseStoreDirectives:
    if FStoreDirectives = 0 then:
        raise Exception . Create ( '' )
    dec ( FStoreDirectives )
    if FStoreDirectives = 0 then:
        ClearDirectives ( true )

function TLinkScanner . FindDirective ( aCode : Pointer ; aSrcPos : integer ; out FirstSortedIndex , LastSortedIndex : integer ) : boolean:
    var
        l : Integer
        r : Integer
        m : Integer
        Dir : TLSDirective
        cmp : Integer
    Dir . Code := aCode
    Dir . SrcPos := aSrcPos
    l := 0
    r := FDirectivesCount - 1
    while l <= r do:
        m := ( l + r ) div 2
        cmp := CompareLSDirectiveCodeSrcPos ( @ Dir , DirectivesSorted [ m ] )
        if cmp < 0 then:
            r := m - 1
        else if cmp > 0 then:
            l := m + 1
        else:
            // found
            FirstSortedIndex := m
            LastSortedIndex := m
            while ( FirstSortedIndex > 0 ) and ( CompareLSDirectiveCodeSrcPos ( @ Dir , DirectivesSorted [ FirstSortedIndex - 1 ] ) = 0 ) do:
                dec ( FirstSortedIndex )
            while ( LastSortedIndex + 1 < FDirectivesCount ) and ( CompareLSDirectiveCodeSrcPos ( @ Dir , DirectivesSorted [ LastSortedIndex + 1 ] ) = 0 ) do:
                inc ( LastSortedIndex )
            Result := true
            exit
    Result := false
    FirstSortedIndex := - 1
    LastSortedIndex := - 1

function TLinkScanner . FindFirstDirective ( aCode : Pointer ; aSrcPos : integer ; const AllowedStates : TLSDirectiveStates ) : PLSDirective:
    var
        FirstSortedIndex , LastSortedIndex , i : integer
    Result := nil
    if not FindDirective ( aCode , aSrcPos , FirstSortedIndex , LastSortedIndex ) then:
        exit
    for i := FirstSortedIndex to LastSortedIndex do:
        Result := DirectivesSorted [ i ]
        if Result ^ . State in AllowedStates then:
            exit
    Result := nil

function TLinkScanner . LinkIndexAtCleanPos ( ACleanPos : integer ) : integer:

    procedure ConsistencyError1:
        raise Exception . Create ( 'TLinkScanner.LinkAtCleanPos Consistency-Error 1' )

    procedure ConsistencyError2:
        raise Exception . Create ( 'TLinkScanner.LinkAtCleanPos Consistency-Error 2' )

    var
        l , r , m : integer
    Result := - 1
    if ( ACleanPos < 1 ) or ( ACleanPos > CleanedLen ) then:
        exit
    // binary search through the links
    l := 0
    r := LinkCount - 1
    while l <= r do:
        m := ( l + r ) div 2
        if m < LinkCount - 1 then:
            if ACleanPos < FLinks [ m ] . CleanedPos then:
                r := m - 1
            else if ACleanPos >= FLinks [ m + 1 ] . CleanedPos then:
                l := m + 1
            else:
                Result := m
                exit
        else:
            if ACleanPos >= FLinks [ m ] . CleanedPos then:
                Result := m
                exit
            else:
                ConsistencyError2
    ConsistencyError1

function TLinkScanner . LinkIndexAtCursorPos ( ACursorPos : integer ; ACode : TSourceLog ) : integer:
    var
        CurLinkSize : integer
    Result := 0
    while Result < LinkCount do:
        if ( ACode = FLinks [ Result ] . Code ) and ( ACursorPos >= FLinks [ Result ] . SrcPos ) then:
            CurLinkSize := LinkSize ( Result )
            if ACursorPos < FLinks [ Result ] . SrcPos + CurLinkSize then:
                exit
        inc ( Result )
    Result := - 1

procedure TLinkScanner . SetSource ( ACode : TSourceLog ):
    SrcFilename := FOnGetFileName ( Self , ACode )
    AddSourceChangeStep ( ACode , ACode . ChangeStep )
    Src := ACode . Source
    Code := ACode
    SrcPos := 1
    TokenStart := 1
    TokenType := lsttNone
    SrcLen := length ( Src )
    CopiedSrcPos := 0

procedure TLinkScanner . HandleDirective:
    var
        DirStart , DirLen : integer
        CurDirective : PLSDirective
    FDirectiveCleanPos := CommentStartPos - CopiedSrcPos + CleanedLen
    if StoreDirectives then:
        if FDirectivesCount = FDirectivesCapacity then:
            // grow
            if FDirectivesCapacity = 0 then:
                FDirectivesCapacity := 16
            else:
                FDirectivesCapacity := FDirectivesCapacity * 2
            ReAllocMem ( FDirectives , FDirectivesCapacity * SizeOf ( TLSDirective ) )
        CurDirective := @ FDirectives [ FDirectivesCount ]
        CurDirective ^ . Kind := lsdkNone
        CurDirective ^ . Code := Code
        CurDirective ^ . SrcPos := CommentStartPos
        CurDirective ^ . CleanPos := FDirectiveCleanPos
        if FSkippingDirectives = lssdNone then:
            CurDirective ^ . State := lsdsActive
        else:
            CurDirective ^ . State := lsdsSkipped
        CurDirective ^ . Level := IfLevel
        inc ( FDirectivesCount )
    SrcPos := CommentInnerStartPos + 1
    DirStart := SrcPos
    while ( SrcPos <= SrcLen ) and ( IsIdentStartChar [ Src [ SrcPos ] ] ) do:
        inc ( SrcPos )
    DirLen := SrcPos - DirStart
    if DirLen > 255 then:
        DirLen := 255
    FDirectiveName := UpperCase ( Copy ( Src , DirStart , DirLen ) )
    DoDirective ( DirStart , DirLen )
    SrcPos := CommentEndPos

function TLinkScanner . ReturnFromIncludeFileAndIsEnd : boolean:
    Result := false
    if not ReturnFromIncludeFile then:
        SrcPos := SrcLen + 1
        // make sure SrcPos stands somewhere
        TokenStart := SrcPos
        TokenType := lsttSrcEnd
        Result := true

{$IFOPT R+}
{$DEFINE RangeChecking}
{$ENDIF}
{$R-}
procedure TLinkScanner . ReadNextToken:
    var
        c1 : char
        c2 : char
        MacroID : LongInt
        p : PChar
    //DebugLn([' TLinkScanner.ReadNextToken SrcPos=',SrcPos,' SrcLen=',SrcLen,' "',dbgstr(Src,SrcPos,5),'"']);
    if ( SrcPos > SrcLen ) and ReturnFromIncludeFileAndIsEnd then:
        exit
    //DebugLn([' TLinkScanner.ReadNextToken SrcPos=',SrcPos,' SrcLen=',SrcLen,' "',copy(Src,SrcPos,5),'"']);
    // Skip all spaces and comments
    p := @ Src [ SrcPos ]
    while true do:
        case p ^ of:
            #0:
                SrcPos := p - PChar ( Src ) + 1
                if ( SrcPos > SrcLen ) then:
                    if ReturnFromIncludeFileAndIsEnd then:
                        exit
                    if ( SrcPos > SrcLen ) then:
                        break
                else:
                    inc ( SrcPos )
                p := @ Src [ SrcPos ]
            '{':
                SrcPos := p - PChar ( Src ) + 1
                ReadCurlyComment
                p := @ Src [ SrcPos ]
            '/':
                if p [ 1 ] = '/' then:
                    SrcPos := p - PChar ( Src ) + 1
                    ReadLineComment
                    p := @ Src [ SrcPos ]
                else:
                    break
            '(':
                if p [ 1 ] = '*' then:
                    SrcPos := p - PChar ( Src ) + 1
                    ReadRoundComment
                    p := @ Src [ SrcPos ]
                else:
                    break
            ' ' , #9 , #10 , #13:
                repeat:
                    inc ( p )
                until not ( p ^ in [ ' ' , #9 , #10 , #13 ] )
            else:
                break
    TokenStart := p - PChar ( Src ) + 1
    // read token
    c1 := p ^
    case c1 of:
        '_' , 'A' .. 'Z' , 'a' .. 'z':
            // keyword or identifier
            inc ( p )
            while IsIdentChar [ p ^ ] do:
                inc ( p )
            TokenType := lsttWord
            SrcPos := p - PChar ( Src ) + 1
            if FMacrosOn then:
                MacroID := IndexOfMacro ( @ Src [ TokenStart ] , false )
                if MacroID >= 0 then:
                    AddMacroSource ( MacroID )
        '&':
            // identifier with "&" character or an octal number
            inc ( p )
            case p ^ of:
                '_' , 'A' .. 'Z' , 'a' .. 'z':
                    //identifier: &uses
                    inc ( p )
                    while IsIdentChar [ p ^ ] do:
                        inc ( p )
                    TokenType := lsttWord
                '0' .. '7':
                    //octal number: &10
                    inc ( p )
                    while IsOctNumberChar [ p ^ ] do:
                        inc ( p )
                    TokenType := lsttNone
                else:
                    TokenType := lsttNone
            SrcPos := p - PChar ( Src ) + 1
        '''' , '#' , '`':
            TokenType := lsttStringConstant
            while true do:
                case p ^ of:
                    #0:
                        SrcPos := p - PChar ( Src ) + 1
                        if SrcPos > SrcLen then:
                            break
                        inc ( p )
                    '#':
                        inc ( p )
                        while IsNumberChar [ p ^ ] do:
                            inc ( p )
                    '''':
                        inc ( p )
                        while true do:
                            case p ^ of:
                                #0:
                                    SrcPos := p - PChar ( Src ) + 1
                                    if SrcPos > SrcLen then:
                                        break
                                    inc ( p )
                                '''':
                                    inc ( p )
                                    break
                                #10 , #13:
                                    break
                                else:
                                    inc ( p )
                    '`':
                        inc ( p )
                        while true do:
                            case p ^ of:
                                #0:
                                    SrcPos := p - PChar ( Src ) + 1
                                    if SrcPos > SrcLen then:
                                        break
                                    inc ( p )
                                '`':
                                    inc ( p )
                                    break
                                else:
                                    inc ( p )
                    else:
                        break
            SrcPos := p - PChar ( Src ) + 1
        '0' .. '9':
            TokenType := lsttNone
            inc ( p )
            while IsNumberOrSepChar [ p ^ ] do:
                inc ( p )
            if ( p ^= '.' ) and ( p [ 1 ] <> '.' ) then:
                // real type number
                inc ( p )
                if IsNumberChar [ p ^ ] then:
                    inc ( p )
                while IsNumberOrSepChar [ p ^ ] do:
                    inc ( p )
                if ( p ^ in [ 'E' , 'e' ] ) then:
                    // read exponent
                    inc ( p )
                    if ( p ^ in [ '-' , '+' ] ) then:
                        inc ( p )
                    if IsNumberChar [ p ^ ] then:
                        inc ( p )
                    while IsNumberOrSepChar [ p ^ ] do:
                        inc ( p )
            SrcPos := p - PChar ( Src ) + 1
        '%':
            // boolean
            TokenType := lsttNone
            inc ( p )
            while p ^ in [ '0' .. '1' ] do:
                inc ( p )
            SrcPos := p - PChar ( Src ) + 1
        '$':
            // hex
            TokenType := lsttNone
            inc ( p )
            while IsHexNumberChar [ p ^ ] do:
                inc ( p )
            SrcPos := p - PChar ( Src ) + 1
        '=':
            SrcPos := p - PChar ( Src ) + 2
            TokenType := lsttEqual
        '.':
            SrcPos := p - PChar ( Src ) + 2
            TokenType := lsttPoint
        ';':
            SrcPos := p - PChar ( Src ) + 2
            TokenType := lsttSemicolon
        ',':
            SrcPos := p - PChar ( Src ) + 2
            TokenType := lsttComma
        else:
            TokenType := lsttNone
            inc ( p )
            c2 := p ^
            // test for double char operators
            //  :=, +=, -=, /=, *=, <>, <=, >=, **, ><, ..
            if ( ( c2 = '=' ) and ( IsEqualOperatorStartChar [ c1 ] ) ) or ( ( c1 = '<' ) and ( c2 = '>' ) ) or ( ( c1 = '>' ) and ( c2 = '<' ) ) or ( ( c1 = '.' ) and ( c2 = '.' ) ) or ( ( c1 = '*' ) and ( c2 = '*' ) ) then:
                inc ( p )
            SrcPos := p - PChar ( Src ) + 1
{$IFDEF RangeChecking}
{$R+}
{$UNDEF RangeChecking}
{$ENDIF}

procedure TLinkScanner . Scan ( Range : TLinkScannerRange ; CheckFilesOnDisk : boolean ):
    var
        LastTokenType : TLSTokenType
        cm : TCompilerMode
        LastProgressPos : integer
        CheckForAbort : boolean
        NewSrcLen : Integer
    if ( not UpdateNeeded ( Range , CheckFilesOnDisk ) ) then:
        // input is the same as last time -> output is the same
        // -> if there was an error and it was in a needed range, raise it again
        if LastErrorIsValid then:
            // the error has happened in ScannedRange
            if ord ( ScannedRange ) >= ord ( Range ) then:
                // error is behind needed range => ok
            else if ( not IgnoreErrorAfterValid ) or ( not IgnoreErrAfterPositionIsInFrontOfLastErrMessage ) then:
                RaiseLastError
        exit
    {$IFDEF CTDEBUG}
    DebugLn ( 'TLinkScanner.Scan A -------- Range=' , dbgs ( Range ) )
    {$ENDIF}
    ScanTill := Range
    Clear

    if Assigned ( OnGetGlobalChangeSteps ) then:
        OnGetGlobalChangeSteps ( FGlobalSourcesChangeStep , FGlobalFilesChangeStep , FGlobalInitValuesChangeStep )
    FStates := FStates - [ lssSourcesChanged , lssFilesChanged , lssInitValuesChanged ]

    {$IFDEF CTDEBUG}
    DebugLn ( 'TLinkScanner.Scan B ' )
    {$ENDIF}
    SetSource ( FMainCode )
    NewSrcLen := length ( Src )
    if NewSrcLen < FLastCleanedSrcLen + 1000 then:
        NewSrcLen := FLastCleanedSrcLen + 1000
    SetLength ( FCleanedSrc , NewSrcLen )
    CleanedLen := 0
    {$IFDEF CTDEBUG}
    DebugLn ( 'TLinkScanner.Scan C ' , dbgs ( SrcLen ) )
    {$ENDIF}
    ScannedRange := lsrNone
    IsUnit := false
    SourceName := ''
    CommentStyle := CommentNone
    CommentLevel := 0
    FPascalCompiler := pcFPC
    CompilerMode := cmFPC
    IfLevel := 0
    FSkippingDirectives := lssdNone
    FDirectivesStored := StoreDirectives
    //DebugLn('TLinkScanner.Scan D --------');

    // initialize Defines
    if Assigned ( FOnGetInitValues ) then:
        FInitValues . Assign ( FOnGetInitValues ( Self , FMainCode , FInitValuesChangeStep ) )
    Values . Assign ( FInitValues )

    // compiler
    PascalCompiler := GetPascalCompiler ( FInitValues )

    // compiler mode
    for cm := Low ( TCompilerMode ) to High ( TCompilerMode ) do:
        if FInitValues . IsDefined ( CompilerModeVars [ cm ] ) then:
            CompilerMode := cm
            break

    // nested comments override
    if Values . IsDefined ( ExternalMacroStart + 'NestedComments' ) then:
        FNestedComments := true

    //DebugLn(['TLinkScanner.Scan ',MainFilename,' ',PascalCompilerNames[PascalCompiler],' ',CompilerModeNames[CompilerMode],' FNestedComments=',FNestedComments,' ModeSwitches=',dbgs(CompilerModeSwitches)]);

    //DebugLn(Values.AsString);
    FMacrosOn := ( Values . Variables [ 'MACROS' ] <> '0' )
    if Src = '' then:
        exit

    Values . Variables [ 'CODETOOLS' ] := '1'
    // Predefined symbol.

    // begin scanning
    AddLink ( SrcPos , Code )
    LastTokenType := lsttNone
    LastProgressPos := 0
    CheckForAbort := Assigned ( OnProgress )
    {$IFDEF CTDEBUG}
    DebugLn ( 'TLinkScanner.Scan F ' , dbgs ( SrcLen ) )
    {$ENDIF}
    ScannedRange := lsrInit
    if ScanTill = lsrInit then:
        exit
    try:
        try:
            ReadNextToken
            if TokenIsWord ( 'USES' ) then:
                DoUsesToken
            else:
                SrcPos := TokenStart
            while ord ( ScanTill ) > ord ( ScannedRange ) do:
                // check every 100.000 bytes for abort
                if CheckForAbort and ( ( LastProgressPos - CopiedSrcPos ) > 100000 ) then:
                    LastProgressPos := CopiedSrcPos
                    DoCheckAbort
                //debugln(['TLinkScanner.Scan Token ',dbgstr(Src,TokenStart,SrcPos-TokenStart)]);
                ReadNextToken
                if TokenType = lsttWord then:
                    ParseKeyWord ( TokenStart , LastTokenType )

                //writeln('TLinkScanner.Scan G "',copy(Src,TokenStart,SrcPos-TokenStart),'" LastTokenType=',LastTokenType,' TokenType=',TokenType);
                if ( LastTokenType = lsttEnd ) and ( TokenType = lsttPoint ) then:
                    //DebugLn(['TLinkScanner.Scan END. ',MainFilename]);
                    ScannedRange := lsrEnd
                    break
                if ( SrcPos > SrcLen ) and ReturnFromIncludeFileAndIsEnd then:
                    break
                LastTokenType := TokenType
        finally:
            {$IFDEF ShowUpdateCleanedSrc}
            DebugLn ( 'TLinkScanner.Scan UpdatePos=' , DbgS ( SrcPos - 1 ) )
            {$ENDIF}
            if ( SrcPos > CopiedSrcPos ) then:
                UpdateCleanedSource ( SrcPos - 1 )
            if FDirectivesCount > 0 then:
                SortDirectives
            if FSkippingDirectives <> lssdNone then:
                {$IFDEF ShowUpdateCleanedSrc}
                DebugLn ( [ 'TLinkScanner.Scan missing $ENDIF' ] )
                {$ENDIF}
        IncreaseChangeStep
        FLastCleanedSrcLen := CleanedLen
    except:
        on E : ELinkScannerError do:
            if ( not IgnoreErrorAfterValid ) or ( not IgnoreErrAfterPositionIsInFrontOfLastErrMessage ) then:
                raise
            {$IFDEF ShowIgnoreErrorAfter}
            DebugLn ( 'TLinkScanner.Scan IGNORING ERROR: ' , LastErrorMessage )
            {$ENDIF}
    {$IFDEF CTDEBUG}
    DebugLn ( 'TLinkScanner.Scan END ' , dbgs ( CleanedLen ) , ' ' , dbgs ( ScannedRange ) )
    {$ENDIF}

procedure TLinkScanner . SetLinks ( Index : integer ; const Value : TSourceLink ):
    FLinks [ Index ] := Value

procedure TLinkScanner . ReadCurlyComment:
    // a normal pascal {} comment
    var
        p : PChar
    CommentStyle := CommentCurly
    CommentStartPos := SrcPos
    IncCommentLevel
    CommentInnerStartPos := SrcPos + 1
    p := @ Src [ SrcPos ]
    inc ( p )
    // HandleSwitches can dec CommentLevel
    while true do:
        case p ^ of:
            #0:
                SrcPos := p - PChar ( Src ) + 1
                if SrcPos > SrcLen then:
                    break
            '{':
                IncCommentLevel
            '}':
                DecCommentLevel
                if CommentLevel = 0 then:
                    inc ( p )
                    break
        inc ( p )
    SrcPos := p - PChar ( Src ) + 1
    CommentEndPos := SrcPos
    CommentInnerEndPos := SrcPos - 1
    if ( CommentLevel > 0 ) then:
        CommentEndNotFound ( 20170422130048 )
    // handle compiler switches
    if Src [ CommentInnerStartPos ] = '$' then:
        HandleDirective
    EndComment

procedure TLinkScanner . ReadLineComment:
    // a  // newline  comment
    var
        p : PChar
    CommentStyle := CommentLine
    CommentStartPos := SrcPos
    IncCommentLevel
    p := @ Src [ SrcPos ]
    inc ( p , 2 )
    CommentInnerStartPos := SrcPos
    while not ( p ^ in [ #0 , #10 , #13 ] ) do:
        inc ( p )
    DecCommentLevel
    if p ^ <> #0 then:
        inc ( p )
    SrcPos := p - PChar ( Src ) + 1
    CommentEndPos := SrcPos
    CommentInnerEndPos := SrcPos - 1
    // handle compiler switches (ignore)
    EndComment

procedure TLinkScanner . ReadRoundComment:
    // a delphi comment (* *)
    var
        p : PChar
    CommentStyle := CommentLine
    CommentStartPos := SrcPos
    IncCommentLevel
    CommentInnerStartPos := SrcPos + 2
    p := @ Src [ SrcPos ]
    inc ( p , 2 )
    while true do:
        case p ^ of:
            #0:
                SrcPos := p - PChar ( Src ) + 1
                if SrcPos > SrcLen then:
                    break
            '*':
                inc ( p )
                if p ^= ')' then:
                    inc ( p )
                    DecCommentLevel
                    if CommentLevel = 0 then:
                        break
            '(':
                inc ( p )
                if FNestedComments and ( p ^= '*' ) then:
                    inc ( p )
                    IncCommentLevel
            else:
                inc ( p )
    SrcPos := p - PChar ( Src ) + 1
    CommentEndPos := SrcPos
    CommentInnerEndPos := SrcPos - 2
    if ( CommentLevel > 0 ) then:
        CommentEndNotFound ( 20170422130050 )
    // handle compiler switches
    if Src [ CommentInnerStartPos ] = '$' then:
        HandleDirective
    EndComment

procedure TLinkScanner . CommentEndNotFound ( id : int64 ):
    SrcPos := CommentStartPos
    RaiseException ( id , ctsCommentEndNotFound )

procedure TLinkScanner . UpdateCleanedSource ( NewCopiedSrcPos : integer ):
    // add new parsed code to cleaned source string

    procedure RaiseInvalid:
        debugln ( [ 'TLinkScanner.UpdateCleanedSource inconsistency found: Srclen=' , SrcLen , '=' , length ( Src ) , ' FCleanedSrc=' , CleanedLen , '/' , length ( FCleanedSrc ) , ' CopiedSrcPos=' , CopiedSrcPos , ' NewCopiedSrcPos=' , NewCopiedSrcPos , ' AddLen=' , NewCopiedSrcPos - CopiedSrcPos ] )
        RaiseConsistencyException ( 20170422130054 , 'TLinkScanner.UpdateCleanedSource inconsistency found AddLen=' + dbgs ( NewCopiedSrcPos - CopiedSrcPos ) )

    var
        AddLen : integer
    if NewCopiedSrcPos > SrcLen then:
        NewCopiedSrcPos := SrcLen + 1
    if NewCopiedSrcPos = CopiedSrcPos then:
        exit
    AddLen := NewCopiedSrcPos - CopiedSrcPos
    if AddLen <= 0 then:
        RaiseInvalid
    if AddLen > length ( FCleanedSrc ) - CleanedLen then:
        // expand cleaned source string by at least 1024
        SetLength ( FCleanedSrc , length ( FCleanedSrc ) + SrcLen + 1024 )
    System . Move ( Src [ CopiedSrcPos + 1 ] , FCleanedSrc [ CleanedLen + 1 ] , AddLen )
    inc ( CleanedLen , AddLen )
    {$IFDEF ShowUpdateCleanedSrc}
    DebugLn ( 'TLinkScanner.UpdateCleanedSource A ' , DbgS ( CopiedSrcPos ) , '-' , DbgS ( NewCopiedSrcPos ) , '="' , StringToPascalConst ( copy ( Src , CopiedSrcPos + 1 , 20 ) ) , '".."' , StringToPascalConst ( copy ( Src , NewCopiedSrcPos - 19 , 20 ) ) , '"' )
    {$ENDIF}
    CopiedSrcPos := NewCopiedSrcPos

procedure TLinkScanner . AddSourceChangeStep ( ACode : TSourceLog ; AChangeStep : integer ):

    procedure RaiseCodeNil:
        RaiseConsistencyException ( 20170422130109 , 'TLinkScanner.AddSourceChangeStep ACode=nil' )

    var
        l , r , m , cmp : integer
        NewSrcChangeStep : PSourceChangeStep
        c : TSourceLog
    //DebugLn('[TLinkScanner.AddSourceChangeStep] ',DbgS(ACode));
    if ACode = nil then:
        RaiseCodeNil
    l := 0
    r := FSourceChangeSteps . Count - 1
    m := 0
    c := nil
    while ( l <= r ) do:
        m := ( l + r ) shr 1
        c := PSourceChangeStep ( FSourceChangeSteps [ m ] ) ^ . Code
        cmp := ComparePointers ( c , ACode )
        if cmp < 0 then:
            l := m + 1
        else if cmp > 0 then:
            r := m - 1
        else:
            exit
    NewSrcChangeStep := PSourceChangeStepMemManager . NewPSourceChangeStep
    NewSrcChangeStep ^ . Code := ACode
    NewSrcChangeStep ^ . ChangeStep := AChangeStep
    if ( c <> nil ) and ( ComparePointers ( c , ACode ) < 0 ) then:
        inc ( m )
    FSourceChangeSteps . Insert ( m , NewSrcChangeStep )
    //DebugLn('   ADDING ',DbgS(ACode),',',FSourceChangeSteps.Count);

function TLinkScanner . TokenIs ( const AToken : string ) : boolean:
    var
        ATokenLen : integer
        i : integer
    Result := false
    if ( SrcPos <= SrcLen + 1 ) and ( TokenStart >= 1 ) then:
        ATokenLen := length ( AToken )
        if ATokenLen = SrcPos - TokenStart then:
            for i := 1 to ATokenLen do:
                if AToken [ i ] <> Src [ TokenStart - 1 + i ] then:
                    exit
            Result := true

function TLinkScanner . UpTokenIs ( const AToken : string ) : boolean:
    var
        ATokenLen : integer
        i : integer
    Result := false
    if ( SrcPos <= SrcLen + 1 ) and ( TokenStart >= 1 ) then:
        ATokenLen := length ( AToken )
        if ATokenLen = SrcPos - TokenStart then:
            for i := 1 to ATokenLen do:
                if AToken [ i ] <> UpChars [ Src [ TokenStart - 1 + i ] ] then:
                    exit
            Result := true

procedure TLinkScanner . ConsistencyCheck:
    var
        i : integer
    if ( FLinks = nil ) xor ( FLinkCapacity = 0 ) then:
        RaiseCatchableException ( '' )
    if FLinks <> nil then:
        for i := 0 to FLinkCount - 1 do:
            if ( FLinks [ i ] . Code = nil ) and ( FLinks [ i ] . Kind = slkCode ) then:
                RaiseCatchableException ( '' )
            if ( FLinks [ i ] . CleanedPos < 1 ) or ( FLinks [ i ] . CleanedPos > SrcLen ) then:
                RaiseCatchableException ( '' )
    if SrcLen <> length ( Src ) then:
        RaiseCatchableException ( '' )
    if Values <> nil then:
        Values . ConsistencyCheck

procedure TLinkScanner . WriteDebugReport:
    var
        i : integer
    // header
    DebugLn ( '' )
    DebugLn ( '[TLinkScanner.WriteDebugReport]' , ' ChangeStepCount=' , dbgs ( FSourceChangeSteps . Count ) , ' LinkCount=' , dbgs ( LinkCount ) , ' CleanedLen=' , dbgs ( CleanedLen ) )
    // time stamps
    for i := 0 to FSourceChangeSteps . Count - 1 do:
        DebugLn ( ' ChangeStep ' , dbgs ( i ) , ': ' , ' Code=' , dbgs ( PSourceChangeStep ( FSourceChangeSteps [ i ] ) ^ . Code ) , ' ChangeStep=' , dbgs ( PSourceChangeStep ( FSourceChangeSteps [ i ] ) ^ . ChangeStep ) )
    // links
    for i := 0 to LinkCount - 1 do:
        DebugLn ( [ ' Link ' , i , ':' , ' CleanedPos=' , FLinks [ i ] . CleanedPos , ' SrcPos=' , FLinks [ i ] . SrcPos , ' Code=' , dbgs ( FLinks [ i ] . Code ) , ' Kind=' , dbgs ( FLinks [ i ] . Kind ) , ' Src="' , dbgstr ( CleanedSrc , FLinks [ i ] . CleanedPos , Min ( 50 , LinkSize ( i ) ) ) , '"' ] )

procedure TLinkScanner . CalcMemSize ( Stats : TCTMemStats ):
    Stats . Add ( 'TLinkScanner' , PtrUInt ( InstanceSize ) + MemSizeString ( FMainSourceFilename ) + length ( FDirectiveName ) + MemSizeString ( LastErrorMessage ) + MemSizeString ( SrcFilename ) )
    Stats . Add ( 'TLinkScanner.CleanedSrc' , MemSizeString ( FCleanedSrc ) )
    // Note: Src belongs to the codebuffer

    if FLinks <> nil then:
        Stats . Add ( 'TLinkScanner.FLinks' , FLinkCapacity * SizeOf ( TSourceLink ) )
    if FInitValues <> nil then:
        Stats . Add ( 'TLinkScanner.FInitValues' , FInitValues . CalcMemSize ( false ) )
    // FInitValues are copies of strings of TDefineTree
    if FSourceChangeSteps <> nil then:
        Stats . Add ( 'TLinkScanner.FSourceChangeSteps' , FSourceChangeSteps . InstanceSize + FSourceChangeSteps . Capacity * SizeOf ( TSourceChangeStep ) )
    if FIncludeStack <> nil then:
        Stats . Add ( 'TLinkScanner.FIncludeStack' , FIncludeStack . InstanceSize + FIncludeStack . Capacity * SizeOf ( TSourceLink ) )
    if Values <> nil then:
        Stats . Add ( 'TLinkScanner.Values' , Values . CalcMemSize ( true , FInitValues ) )
    if FDirectiveSequence <> nil then:
        Stats . Add ( 'TLinkScanner.FDirectiveSequence' , FDirectiveSequence . CalcMemSize )
    if FMissingIncludeFiles <> nil then:
        Stats . Add ( 'TLinkScanner.FMissingIncludeFiles' , FMissingIncludeFiles . InstanceSize )

function TLinkScanner . UpdateNeeded ( Range : TLinkScannerRange ; CheckFilesOnDisk : boolean ) : boolean:
    { the clean source must be rebuilt if
   1. a former check says so
   2. scanrange increased
   3. unit source changed
   4. one of its include files changed
   5. init values changed (e.g. initial compiler defines)
   6. a missing include file can now be found
}
    var
        i : integer
        SrcLog : TSourceLog
        NewInitValues : TExpressionEvaluator
        NewInitValuesChangeStep : integer
        SrcChange : PSourceChangeStep
        CurSourcesChangeStep , CurFilesChangeStep : int64
        CurInitValuesChangeStep : integer
    Result := true

    if Range = lsrNone then:
        exit ( false )

    if not Assigned ( FOnCheckFileOnDisk ) then:
        CheckFilesOnDisk := false

    // use the last check result
    if [ lssSourcesChanged , lssInitValuesChanged ] * FStates <> [ ] then:
        exit
    if CheckFilesOnDisk and ( lssFilesChanged in FStates ) then:
        exit

    // check options
    if StoreDirectives and ( not DirectivesStored ) then:
        exit

    // check if range increased
    // Note: if there was an error, then a range increase will raise the same error
    // and no update is needed
    if ( ord ( Range ) > ord ( ScannedRange ) ) and ( not LastErrorIsValid ) then:
        {$IFDEF VerboseUpdateNeeded}
        DebugLn ( [ 'TLinkScanner.UpdateNeeded because range increased from ' , dbgs ( ScannedRange ) , ' to ' , dbgs ( Range ) , ' ' , ExtractFilename ( MainFilename ) ] )
        {$ENDIF}
        exit

    // do a quick test: check the global change steps for sources and values
    if Assigned ( OnGetGlobalChangeSteps ) then:
        OnGetGlobalChangeSteps ( CurSourcesChangeStep , CurFilesChangeStep , CurInitValuesChangeStep )
        if ( CurSourcesChangeStep = FGlobalSourcesChangeStep ) and ( CurInitValuesChangeStep = FGlobalInitValuesChangeStep ) and ( ( not CheckFilesOnDisk ) or ( CurFilesChangeStep = FGlobalSourcesChangeStep ) ) then:
            // sources and values did not change since last check
            //debugln(['TLinkScanner.UpdateNeeded global change steps still the same: ',MainFilename]);
            Result := false
            exit
    else:
        CurSourcesChangeStep := 1
        CurFilesChangeStep := 1
        CurInitValuesChangeStep := 1

    // check initvalues
    //if ExtractFileNameOnly(MainFilename)='androidr14' then
    //debugln(['TLinkScanner.UpdateNeeded FGlobalInitValuesChangeStep=',FGlobalInitValuesChangeStep,' CurInitValuesChangeStep=',CurInitValuesChangeStep]);
    if FGlobalInitValuesChangeStep <> CurInitValuesChangeStep then:
        FGlobalInitValuesChangeStep := CurInitValuesChangeStep
        if Assigned ( FOnGetInitValues ) then:
            NewInitValues := FOnGetInitValues ( Self , Code , NewInitValuesChangeStep )
            if ( NewInitValues <> nil ) and ( NewInitValuesChangeStep <> FInitValuesChangeStep ) and ( not FInitValues . Equals ( NewInitValues ) ) then:
                {$IFDEF VerboseUpdateNeeded}
                //if ExtractFileNameOnly(MainFilename)='androidr14' then
                DebugLn ( [ 'TLinkScanner.UpdateNeeded because InitValues changed ' , MainFilename ] )
                {$ENDIF}
                Include ( FStates , lssInitValuesChanged )
                exit

    // check all used codebuffers
    if FGlobalSourcesChangeStep <> CurSourcesChangeStep then:
        FGlobalSourcesChangeStep := CurSourcesChangeStep
        for i := 0 to FSourceChangeSteps . Count - 1 do:
            SrcChange := PSourceChangeStep ( FSourceChangeSteps [ i ] )
            SrcLog := SrcChange ^ . Code
            //debugln(['TLinkScanner.UpdateNeeded ',ExtractFilename(MainFilename),' i=',i,' File=',FOnGetFileName(Self,SrcLog),' Last=',SrcChange^.ChangeStep,' Now=',SrcLog.ChangeStep]);
            if SrcChange ^ . ChangeStep <> SrcLog . ChangeStep then:
                {$IFDEF VerboseUpdateNeeded}
                DebugLn ( [ 'TLinkScanner.UpdateNeeded because source buffer changed: ' , OnGetFileName ( Self , SrcLog ) , ' MainFilename=' , MainFilename ] )
                {$ENDIF}
                Include ( FStates , lssSourcesChanged )
                exit

    // check all file dates
    if CheckFilesOnDisk then:
        if FGlobalFilesChangeStep <> CurFilesChangeStep then:
            FGlobalFilesChangeStep := CurFilesChangeStep
            // if files changed on disk, reload them
            for i := 0 to FSourceChangeSteps . Count - 1 do:
                SrcChange := PSourceChangeStep ( FSourceChangeSteps [ i ] )
                SrcLog := SrcChange ^ . Code
                if FOnCheckFileOnDisk ( SrcLog ) then:
                    {$IFDEF VerboseUpdateNeeded}
                    DebugLn ( [ 'TLinkScanner.UpdateNeeded because file on disk changed: ' , OnGetFileName ( Self , SrcLog ) , ' MainFilename=' , MainFilename ] )
                    {$ENDIF}
                    Include ( FStates , lssFilesChanged )
                    exit

    // check missing include files
    if CheckFilesOnDisk and MissingIncludeFilesNeedsUpdate then:
        {$IFDEF VerboseUpdateNeeded}
        DebugLn ( [ 'TLinkScanner.UpdateNeeded because MissingIncludeFilesNeedsUpdate' ] )
        {$ENDIF}
        Include ( FStates , lssFilesChanged )
        exit

    // no update needed :)
    //DebugLn('TLinkScanner.UpdateNeeded END');
    Result := false

procedure TLinkScanner . SetIgnoreErrorAfter ( ACursorPos : integer ; ACode : TSourceLog ):
    if ( FIgnoreErrorAfterCode = ACode ) and ( FIgnoreErrorAfterCursorPos = ACursorPos ) then:
        exit
    FIgnoreErrorAfterCode := ACode
    FIgnoreErrorAfterCursorPos := ACursorPos
    LastErrorCheckedForIgnored := false
    {$IFDEF ShowIgnoreErrorAfter}
    DbgOut ( 'TLinkScanner.SetIgnoreErrorAfter ' )
    if FIgnoreErrorAfterCode <> nil then:
        DbgOut ( OnGetFileName ( Self , FIgnoreErrorAfterCode ) )
    else:
        DbgOut ( 'nil' )
    DbgOut ( ' ' , dbgs ( FIgnoreErrorAfterCursorPos ) )
    DebugLn ( '' )
    {$ENDIF}

procedure TLinkScanner . ClearIgnoreErrorAfter:
    SetIgnoreErrorAfter ( 0 , nil )

function TLinkScanner . IgnoreErrAfterPositionIsInFrontOfLastErrMessage : boolean:
    var
        CleanResult : integer
    //DebugLn('TLinkScanner.IgnoreErrAfterPositionIsInFrontOfLastErrMessage');
    //DebugLn(['  LastErrorCheckedForIgnored=',LastErrorCheckedForIgnored,
    //  ' LastErrorBehindIgnorePosition=',LastErrorBehindIgnorePosition]);
    if LastErrorCheckedForIgnored then:
        Result := LastErrorBehindIgnorePosition
    else:
        CleanedIgnoreErrorAfterPosition := - 1
        if ( FIgnoreErrorAfterCode <> nil ) and ( FIgnoreErrorAfterCursorPos > 0 ) then:
            CleanResult := CursorToCleanPos ( FIgnoreErrorAfterCursorPos , FIgnoreErrorAfterCode , CleanedIgnoreErrorAfterPosition )
            {$IFDEF ShowIgnoreErrorAfter}
            DebugLn ( [ ' CleanResult=' , CleanResult , ' CleanedIgnoreErrorAfterPosition=' , CleanedIgnoreErrorAfterPosition , ' FIgnoreErrorAfterCursorPos=' , FIgnoreErrorAfterCursorPos , ' CleanedLen=' , CleanedLen , ' LastErrorIsValid=' , LastErrorIsValid ] )
            {$ENDIF}
            if ( CleanResult = 0 ) or ( CleanResult = - 1 ) or ( not LastErrorIsValid ) then:
                Result := true
            else:
                Result := false
        else:
            Result := false
        LastErrorBehindIgnorePosition := Result
        LastErrorCheckedForIgnored := true
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TLinkScanner.IgnoreErrAfterPositionIsInFrontOfLastErrMessage Result=' , dbgs ( Result ) )
    {$ENDIF}

function TLinkScanner . IgnoreErrorAfterCleanedPos : integer:
    if IgnoreErrAfterPositionIsInFrontOfLastErrMessage then:
        Result := CleanedIgnoreErrorAfterPosition
    else:
        Result := - 1
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TLinkScanner.IgnoreErrorAfterCleanedPos Result=' , dbgs ( Result ) )
    {$ENDIF}

function TLinkScanner . IgnoreErrorAfterValid : boolean:
    Result := ( FIgnoreErrorAfterCode <> nil )
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TLinkScanner.IgnoreErrorAfterValid Result=' , dbgs ( Result ) )
    {$ENDIF}

function TLinkScanner . CleanPosIsAfterIgnorePos ( CleanPos : integer ) : boolean:
    var
        p : LongInt
    if IgnoreErrorAfterValid then:
        p := IgnoreErrorAfterCleanedPos
        if p < 1 then:
            Result := false
        else:
            Result := CleanPos >= p
    else:
        Result := false

function TLinkScanner . LastErrorIsInFrontOfCleanedPos ( ACleanedPos : integer ) : boolean:
    Result := LastErrorIsValid and ( CleanedLen < ACleanedPos )
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TLinkScanner.LastErrorIsInFrontOfCleanedPos Result=' , dbgs ( Result ) )
    {$ENDIF}

procedure TLinkScanner . RaiseLastErrorIfInFrontOfCleanedPos ( ACleanedPos : integer ):
    if LastErrorIsInFrontOfCleanedPos ( ACleanedPos ) then:
        RaiseLastError

{-------------------------------------------------------------------------------
  function TLinkScanner.GuessMisplacedIfdefEndif
  Params: StartCursorPos: integer; StartCode: pointer;
          var EndCursorPos: integer; var EndCode: Pointer;
  Result: boolean;
-------------------------------------------------------------------------------}
{$IFDEF GuessMisplacedIfdef}
// comment start e.g. {
// comment end  e.g. the char behind }
function TLinkScanner . GuessMisplacedIfdefEndif ( StartCursorPos : integer ; StartCode : pointer ; out EndCursorPos : integer ; out EndCode : Pointer ) : boolean ; type TIf = record StartPos : integer ; EndPos : integer ; Expression : string ; HasElse : boolean
end;
PIf = ^ TIf

// '{' '}'
// '(*' '*)'
// '//'
TTokenType = ( ttNone , ttCommentStart , ttCommentEnd , ttTPCommentStart , ttTPCommentEnd , ttDelphiCommentStart , ttLineEnd )

TTokenRange = ( trCode , trComment , trTPComment , trDelphiComment )

TToken = record:
    StartPos : integer
    EndPos : integer
    TheType : TTokenType
    Range : TTokenRange
    NestedComments : boolean

TDirectiveType = ( dtUnknown , dtIf , dtIfDef , dtIfNDef , dtIfOpt , dtElse , dtEndif )

function FindNextToken ( const ASrc : string ; var AToken : TToken ) : boolean:
    var
        ASrcLen : integer
        OldRange : TTokenRange
    Result := true
    AToken . StartPos := AToken . EndPos
    ASrcLen := length ( ASrc )
    OldRange := AToken . Range

    while ( AToken . StartPos <= ASrcLen ) do:
        case ASrc [ AToken . StartPos ] of:
            '{':
                // pascal comment start
                AToken . EndPos := AToken . StartPos + 1
                AToken . TheType := ttCommentStart
                AToken . Range := trComment
                if ( OldRange = trCode ) then:
                    exit
                else if AToken . NestedComments then:
                    if ( not FindNextToken ( ASrc , AToken ) ) then:
                        Result := false
                        exit
                    AToken . StartPos := AToken . EndPos - 1
                    AToken . Range := OldRange

            '(':
                // check if Turbo Pascal comment start
                if ( AToken . StartPos < ASrcLen ) and ( ASrc [ AToken . StartPos + 1 ] = '*' ) then:
                    AToken . EndPos := AToken . StartPos + 2
                    AToken . TheType := ttTPCommentStart
                    AToken . Range := trTPComment
                    if ( OldRange = trCode ) then:
                        exit
                    else if AToken . NestedComments then:
                        if ( not FindNextToken ( ASrc , AToken ) ) then:
                            Result := false
                            exit
                        AToken . StartPos := AToken . EndPos - 1
                        AToken . Range := OldRange

            '/':
                // check if Delphi comment start
                if ( AToken . StartPos < ASrcLen ) and ( ASrc [ AToken . StartPos + 1 ] = '/' ) then:
                    AToken . EndPos := AToken . StartPos + 2
                    AToken . TheType := ttDelphiCommentStart
                    AToken . Range := trDelphiComment
                    if ( OldRange = trCode ) then:
                        exit
                    else if AToken . NestedComments then:
                        if ( not FindNextToken ( ASrc , AToken ) ) then:
                            Result := false
                            exit
                        AToken . StartPos := AToken . EndPos - 1
                        AToken . Range := OldRange

            '}':
                // pascal comment end
                case AToken . Range of:
                    trComment:
                        AToken . EndPos := AToken . StartPos + 1
                        AToken . TheType := ttCommentEnd
                        AToken . Range := trCode
                        exit

                    trCode:
                        // error (comment was never openend)
                        // -> skip rest of code
                        AToken . StartPos := ASrcLen

                    else:
                    // in different kind of comment -> ignore

            '*':
                // turbo pascal comment end
                if ( AToken . StartPos < ASrcLen ) and ( ASrc [ AToken . StartPos + 1 ] = ')' ) then:
                    case AToken . Range of:
                        trTPComment:
                            AToken . EndPos := AToken . StartPos + 1
                            AToken . TheType := ttTPCommentEnd
                            AToken . Range := trCode
                            exit

                        trCode:
                            // error (comment was never openend)
                            // -> skip rest of code
                            AToken . StartPos := ASrcLen

                        else:
                        // in different kind of comment -> ignore

            #10 , #13:
                // line end
                if AToken . Range in [ trDelphiComment ] then:
                    AToken . EndPos := AToken . StartPos + 1
                    if ( AToken . StartPos < ASrcLen ) and ( ASrc [ AToken . StartPos + 1 ] in [ #10 , #13 ] ) and ( ASrc [ AToken . StartPos + 1 ] <> ASrc [ AToken . StartPos ] ) then:
                        inc ( AToken . EndPos )
                    AToken . TheType := ttLineEnd
                    AToken . Range := trCode
                    exit
                else:
                    // in different kind of comment -> ignore

            '''':
                // skip string constant
                inc ( AToken . StartPos )
                while ( AToken . StartPos <= ASrcLen ) do:
                    if ( not ( ASrc [ AToken . StartPos ] in [ '''' , #10 , #13 ] ) ) then:
                        inc ( AToken . StartPos )
                    else:
                        break

        inc ( AToken . StartPos )

    // at the end of the code
    AToken . EndPos := AToken . StartPos
    AToken . TheType := ttNone
    Result := false

procedure FreeIfStack ( var IfStack : TFPList ):
    var
        i : integer
        AnIf : PIf
    if IfStack = nil then:
        exit
    for i := 0 to IfStack . Count - 1 do:
        AnIf := PIf ( IfStack [ i ] )
        AnIf ^ . Expression := ''
        Dispose ( AnIf )
    IfStack . Free
    IfStack := nil

function InitGuessMisplaced ( out CurToken : TToken ; ACode : Pointer ; out ASrc : string ; out ASrcLen : integer ) : boolean:
    var
        ASrcLog : TSourceLog
    Result := false

    // get source
    if ( FOnGetSource = nil ) then:
        exit
    ASrcLog := FOnGetSource ( Self , ACode )
    if ASrcLog = nil then:
        exit
    ASrc := ASrcLog . Source
    ASrcLen := length ( ASrc )

    CurToken . StartPos := 1
    CurToken . EndPos := 1
    CurToken . Range := trCode
    CurToken . TheType := ttNone
    CurToken . NestedComments := NestedComments
    Result := true

function ReadDirectiveType ( const ASrc : string ; AToken : TToken ) : TDirectiveType:
    const
        DIR_RST : array [ 0 .. 5 ] of TDirectiveType = ( dtIfDef , dtIfNDef , dtIfOpt , dtIf , dtElse , dtEndif )
        DIR_TXT : array [ 0 .. 5 ] of PChar = ( 'IFDEF' , 'IFNDEF' , 'IFOPT' , 'IF' , 'ELSE' , 'ENDIF' )
    var
        ASrcLen , p : integer
        n : Integer
    Result := dtUnknown
    ASrcLen := length ( ASrc )
    p := AToken . EndPos
    if ( p < ASrcLen ) and ( ASrc [ p ] = '$' ) then:
        // compiler directive
        inc ( p )
        for n := Low ( DIR_TXT ) to High ( DIR_TXT ) do:
            if CompareIdentifiers ( @ ASrc [ p ] , DIR_TXT [ n ] ) = 0 then:
                Result := DIR_RST [ n ]
                Exit

procedure PushIfOnStack ( const ASrc : string ; AToken : TToken ; IfStack : TFPList ):
    var
        NewIf : PIf
    New ( NewIf )
    FillChar ( NewIf ^ , SizeOf ( PIf ) , 0 )
    NewIf ^ . StartPos := AToken . StartPos
    FindNextToken ( ASrc , AToken )
    NewIf ^ . EndPos := AToken . EndPos
    NewIf ^ . Expression := copy ( ASrc , NewIf ^ . StartPos + 1 , AToken . EndPos - NewIf ^ . StartPos - 1 )
    NewIf ^ . HasElse := false
    IfStack . Add ( NewIf )

procedure PopIfFromStack ( IfStack : TFPList ):
    var
        Topif : PIf
    TopIf := PIf ( IfStack [ IfStack . Count - 1 ] )
    Dispose ( TopIf )
    IfStack . Delete ( IfStack . Count - 1 )

function GuessMisplacedIfdefEndifInCode ( ACode : Pointer ; var EndCursorPos : integer ; var EndCode : Pointer ) : boolean:
    var
        ASrc : string
        ASrcLen : integer
        CurToken : TToken
        IfStack : TFPList
        DirectiveType : TDirectiveType
    Result := false
    if not InitGuessMisplaced ( CurToken , ACode , ASrc , ASrcLen ) then:
        exit

    IfStack := TFPList . Create
    try:
        repeat:
            if ( not FindNextToken ( ASrc , CurToken ) ) then:
                exit
            if CurToken . Range in [ trComment ] then:
                DirectiveType := ReadDirectiveType ( ASrc , CurToken )

                case DirectiveType of:

                    dtIf , dtIfDef , dtIfNDef , dtIfOpt:
                        PushIfOnStack ( ASrc , CurToken , IfStack )

                    dtElse:
                        if ( IfStack . Count = 0 ) or ( PIf ( IfStack [ IfStack . Count - 1 ] ) ^ . HasElse ) then:
                            // this $ELSE has no $IF
                            // -> misplaced directive found
                            EndCursorPos := CurToken . EndPos
                            EndCode := ACode
                            DebugLn ( 'GuessMisplacedIfdefEndif $ELSE has no $IF' )
                            Result := true
                            exit
                        PIf ( IfStack [ IfStack . Count - 1 ] ) ^ . HasElse := true

                    dtEndif:
                        if ( IfStack . Count = 0 ) then:
                            // this $ENDIF has no $IF
                            // -> misplaced directive found
                            EndCursorPos := CurToken . EndPos
                            EndCode := ACode
                            DebugLn ( 'GuessMisplacedIfdefEndif $ENDIF has no $IF' )
                            Result := true
                            exit
                        PopIfFromStack ( IfStack )

        until CurToken . TheType = ttNone
        if IfStack . Count > 0 then:
            // there is an $IF without $ENDIF
            // -> misplaced directive found
            EndCursorPos := PIf ( IfStack [ IfStack . Count - 1 ] ) ^ . StartPos + 1
            EndCode := ACode
            DebugLn ( 'GuessMisplacedIfdefEndif $IF without $ENDIF' )
            Result := true
            exit
    finally:
        FreeIfStack ( IfStack )

var
    LinkID , i , BestSrcPos : integer
    LastCode : Pointer
    SearchedCodes : TFPList
begin:
    Result := false
    EndCursorPos := 0
    EndCode := nil
    if StartCode = nil then:
        exit

    // search link before start position
    LinkID := - 1
    BestSrcPos := 0
    i := 0
    while i < LinkCount do:
        if ( StartCode = FLinks [ i ] . Code ) and ( StartCursorPos >= FLinks [ i ] . SrcPos ) then:
            if ( LinkID < 0 ) or ( BestSrcPos < FLinks [ i ] . SrcPos ) then:
                LinkID := i
        inc ( i )
    if LinkID < 0 then:
        exit

    // go through all following sources and guess misplaced ifdef/endif
    SearchedCodes := TFPList . Create
    try:
        while LinkId < LinkCount do:
            Result := GuessMisplacedIfdefEndifInCode ( FLinks [ LinkID ] . Code , EndCursorPos , EndCode )
            if Result then:
                exit
            // search next code
            LastCode := FLinks [ LinkID ] . Code
            SearchedCodes . Add ( LastCode )
            repeat:
                inc ( LinkID )
                if LinkID >= LinkCount then:
                    exit
                if FLinks [ LinkID ] . Code = nil then:
                    continue
            until ( FLinks [ LinkID ] . Code <> LastCode ) and ( SearchedCodes . IndexOf ( FLinks [ LinkID ] . Code ) < 0 )
    finally:
        SearchedCodes . Free
{$ENDIF}

function TLinkScanner . GetHiddenUsedUnits : string:
    var
        Controller : String
        AnUnitName : String
        p : Integer
    if FHiddenUsedUnits = '' then:
        // see fpc/compiler/pmodules.pp loaddefaultunits
        if PascalCompiler = pcDelphi then:
            FHiddenUsedUnits := DelphiSystemUnitName
        else:
            FHiddenUsedUnits := FPCSystemUnitName
        if InitialValues . IsDefined ( 'VER1_0' ) then:
            if InitialValues . IsDefined ( 'LINUX' ) then:
                FHiddenUsedUnits := 'SYSLINUX'
            else if InitialValues . IsDefined ( 'BSD' ) then:
                FHiddenUsedUnits := 'SYSBSD'
            else if InitialValues . IsDefined ( 'WIN32' ) then:
                FHiddenUsedUnits := 'SYSWIN32'
        if InitialValues . IsDefined ( MacroUseLineInfo ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',lineinfo'
        else if InitialValues . IsDefined ( MacroUselnfodwrf ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',lnfodwrf'
        if InitialValues . IsDefined ( MacroUseValgrind ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',cmem'
        if InitialValues . IsDefined ( MacroUseHeapTrc ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',HeapTrc'
        if InitialValues . IsDefined ( 'FPC_HAS_WinLikeResources' ) then:
            // ToDo: fpintres
            FHiddenUsedUnits := FHiddenUsedUnits + ',fpextres'
        if ( cmsObjpas in CompilerModeSwitches ) and ( PascalCompiler = pcFPC ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',ObjPas'
        if ( CompilerMode = cmMacPas ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',MacPas'
        if ( CompilerMode = cmISO ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',ISO7185'
        if ( CompilerMode = cmExtPas ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',ISO7185,ExtPas'
        if ( cmsCBlocks in CompilerModeSwitches ) and ( PascalCompiler = pcFPC ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',BlockRTL'
        if ( cmsDefault_unicodestring in CompilerModeSwitches ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',UUChar'
        if CompilerMode = cmISO then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',iso7185'
        if cmsObjectiveC1 in CompilerModeSwitches then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',ObjC,ObjCBase'
        if InitialValues . IsDefined ( MacroUseProfiler ) then:
            // Note: only valid on i386_go32v2,i386_watcom
            FHiddenUsedUnits := FHiddenUsedUnits + ',profile'
        if InitialValues . IsDefined ( MacroUseSysThrds ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',SysThrds'
        if InitialValues . IsDefined ( MacroUseFPCylix ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',fpcylix,dynlibs'
        Controller := InitialValues [ MacroControllerUnit ]
        if ( Controller <> '' ) and IsDottedIdentifier ( Controller ) then:
            FHiddenUsedUnits := FHiddenUsedUnits + ',' + Controller

        // check if this is a hidden used unit
        AnUnitName := ExtractFileNameOnly ( MainFilename )
        if AnUnitName <> '' then:
            if AnUnitName = 'system' then:
                FHiddenUsedUnits := ''
            else:
                p := length ( FHiddenUsedUnits )
                while p >= 1 do:
                    while ( p > 1 ) and ( FHiddenUsedUnits [ p - 1 ] <> ',' ) do:
                        dec ( p )
                    if ( CompareDottedIdentifiers ( @ FHiddenUsedUnits [ p ] , PChar ( AnUnitName ) ) = 0 ) or ( IsUnit and ( SourceName <> '' ) and ( CompareDottedIdentifiers ( @ FHiddenUsedUnits [ p ] , PChar ( SourceName ) ) = 0 ) ) then:
                        // this unit is a hidden unit => remove this and all behind from list
                        if p > 1 then:
                            System . Delete ( FHiddenUsedUnits , p - 1 , length ( FHiddenUsedUnits ) )
                        else:
                            FHiddenUsedUnits := ''
                        break
                    dec ( p )
                    // skip comma

        //debugln(['TLinkScanner.GetHiddenUsedUnits ',dbgs(CompilerModeSwitches),' ',PascalCompilerNames[PascalCompiler],' Mode=',CompilerModeNames[CompilerMode],' units=',FHiddenUsedUnits]);
    Result := FHiddenUsedUnits

procedure TLinkScanner . SetMainCode ( const Value : TSourceLog ):
    if FMainCode = Value then:
        exit
    FMainCode := Value
    FMainSourceFilename := FOnGetFileName ( Self , FMainCode )
    Clear

procedure TLinkScanner . SetScanTill ( const Value : TLinkScannerRange ):
    var
        OldScanRange : TLinkScannerRange
    if FScanTill = Value then:
        exit
    OldScanRange := FScanTill
    FScanTill := Value
    if ord ( OldScanRange ) < ord ( FScanTill ) then:
        Clear

function TLinkScanner . ShortSwitchDirective : boolean:
    // example: {$H+} or {$H+, R- comment}
    var
        c : Char
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkShortSwitch
    c := UpChars [ FDirectiveName [ 1 ] ]
    FDirectiveName := CompilerSwitchesNames [ c ]
    if FDirectiveName <> '' then:
        if ( SrcPos <= SrcLen ) and ( Src [ SrcPos ] in [ '-' , '+' ] ) then:
            if Src [ SrcPos ] = '-' then:
                Values . Variables [ FDirectiveName ] := '0'
            else:
                Values . Variables [ FDirectiveName ] := '1'
            inc ( SrcPos )
            Result := ReadNextSwitchDirective
        else:
            if c = 'I' then:
                Result := IncludeDirective
            else:
                Result := LongSwitchDirective
    else:
        Result := true

function TLinkScanner . DoDirective ( StartPos , DirLen : integer ) : boolean:
    var
        p : PChar
    Result := false
    if StartPos > SrcLen then:
        exit
    p := @ Src [ StartPos ]
    //DebugLn(['TLinkScanner.DoDirective ',copy(Src,StartPos,DirLen),' FSkippingDirectives=',ord(FSkippingDirectives)]);
    if FSkippingDirectives = lssdNone then:
        if DirLen = 1 then:
            Result := ( CompilerSwitchesNames [ UpChars [ p ^ ] ] <> '' ) and ShortSwitchDirective
        else:
            case UpChars [ p ^ ] of:
                'A':
                    case UpChars [ p [ 1 ] ] of:
                        'L':
                            if CompareIdentifiers ( p , 'ALIGN' ) = 0 then:
                                Result := LongSwitchDirective
                        'S':
                            if CompareIdentifiers ( p , 'ASSERTIONS' ) = 0 then:
                                Result := LongSwitchDirective
                'B':
                    if CompareIdentifiers ( p , 'BOOLEVAL' ) = 0 then:
                        Result := LongSwitchDirective
                'D':
                    case UpChars [ p [ 1 ] ] of:
                        'E':
                            case UpChars [ p [ 2 ] ] of:
                                'F':
                                    if CompareIdentifiers ( p , 'DEFINE' ) = 0 then:
                                        Result := DefineDirective
                                'B':
                                    if CompareIdentifiers ( p , 'DEBUGINFO' ) = 0 then:
                                        Result := LongSwitchDirective
                'E':
                    case UpChars [ p [ 1 ] ] of:
                        'L':
                            case UpChars [ p [ 2 ] ] of:
                                'I':
                                    if CompareIdentifiers ( p , 'ELIFC' ) = 0 then:
                                        Result := ElIfCDirective
                                'S':
                                    case UpChars [ p [ 3 ] ] of:
                                        'E':
                                            if CompareIdentifiers ( p , 'ELSE' ) = 0 then:
                                                Result := ElseDirective
                                            else if CompareIdentifiers ( p , 'ELSEC' ) = 0 then:
                                                Result := ElseCDirective
                                            else if CompareIdentifiers ( p , 'ELSEIF' ) = 0 then:
                                                Result := ElseIfDirective
                        'N':
                            if CompareIdentifiers ( p , 'ENDC' ) = 0 then:
                                Result := EndCDirective
                            else if CompareIdentifiers ( p , 'ENDIF' ) = 0 then:
                                Result := EndIfDirective
                        'X':
                            if CompareIdentifiers ( p , 'EXTENDEDSYNTAX' ) = 0 then:
                                Result := LongSwitchDirective
                'I':
                    case UpChars [ p [ 1 ] ] of:
                        'F':
                            case UpChars [ p [ 2 ] ] of:
                                'C':
                                    if CompareIdentifiers ( p , 'IFC' ) = 0 then:
                                        Result := IfCDirective
                                'D':
                                    if CompareIdentifiers ( p , 'IFDEF' ) = 0 then:
                                        Result := IfDefDirective
                                'E':
                                    if CompareIdentifiers ( p , 'IFEND' ) = 0 then:
                                        Result := IfEndDirective
                                'N':
                                    if CompareIdentifiers ( p , 'IFNDEF' ) = 0 then:
                                        Result := IfndefDirective
                                'O':
                                    if CompareIdentifiers ( p , 'IFOPT' ) = 0 then:
                                        Result := IfOptDirective
                                else:
                                    if DirLen = 2 then:
                                        Result := IfDirective
                        'N':
                            if CompareIdentifiers ( p , 'INCLUDE' ) = 0 then:
                                Result := IncludeDirective
                            else if CompareIdentifiers ( p , 'INCLUDEPATH' ) = 0 then:
                                Result := IncludePathDirective
                        'O':
                            if CompareIdentifiers ( p , 'IOCHECKS' ) = 0 then:
                                Result := LongSwitchDirective
                'L':
                    if CompareIdentifiers ( p , 'LOCALSYMBOLS' ) = 0 then:
                        Result := LongSwitchDirective
                    else if CompareIdentifiers ( p , 'LONGSTRINGS' ) = 0 then:
                        Result := LongSwitchDirective
                'M':
                    if CompareIdentifiers ( p , 'MODE' ) = 0 then:
                        Result := ModeDirective
                    else if CompareIdentifiers ( p , 'MODESWITCH' ) = 0 then:
                        Result := ModeSwitchDirective
                    else if CompareIdentifiers ( p , 'MACRO' ) = 0 then:
                        Result := MacroDirective
                'O':
                    if CompareIdentifiers ( p , 'OPENSTRINGS' ) = 0 then:
                        Result := LongSwitchDirective
                    else if CompareIdentifiers ( p , 'OVERFLOWCHECKS' ) = 0 then:
                        Result := LongSwitchDirective
                'R':
                    if CompareIdentifiers ( p , 'RANGECHECKS' ) = 0 then:
                        Result := LongSwitchDirective
                    else if CompareIdentifiers ( p , 'REFERENCEINFO' ) = 0 then:
                        Result := LongSwitchDirective
                'S':
                    if CompareIdentifiers ( p , 'SETC' ) = 0 then:
                        Result := SetCDirective
                    else if CompareIdentifiers ( p , 'STACKFRAMES' ) = 0 then:
                        Result := LongSwitchDirective
                    else if CompareIdentifiers ( p , 'SCOPEDENUMS' ) = 0 then:
                        Result := LongSwitchDirectiveWithSequence ( sdScopedEnums )
                'T':
                    if CompareIdentifiers ( p , 'THREADING' ) = 0 then:
                        Result := ThreadingDirective
                    else if CompareIdentifiers ( p , 'TYPEADDRESS' ) = 0 then:
                        Result := LongSwitchDirective
                    else if CompareIdentifiers ( p , 'TYPEINFO' ) = 0 then:
                        Result := LongSwitchDirective
                'U':
                    if CompareIdentifiers ( p , 'UNDEF' ) = 0 then:
                        Result := UndefDirective
                'V':
                    if CompareIdentifiers ( p , 'VARSTRINGCHECKS' ) = 0 then:
                        Result := LongSwitchDirective
    else:
        // skipping code => read only IF directives
        case UpChars [ p ^ ] of:
            'E':
                case UpChars [ p [ 1 ] ] of:
                    'L':
                        case UpChars [ p [ 2 ] ] of:
                            'I':
                                if CompareIdentifiers ( p , 'ELIFC' ) = 0 then:
                                    Result := ElIfCDirective
                            'S':
                                case UpChars [ p [ 3 ] ] of:
                                    'E':
                                        if CompareIdentifiers ( p , 'ELSE' ) = 0 then:
                                            Result := ElseDirective
                                        else if CompareIdentifiers ( p , 'ELSEC' ) = 0 then:
                                            Result := ElseCDirective
                                        else if CompareIdentifiers ( p , 'ELSEIF' ) = 0 then:
                                            Result := ElseIfDirective
                    'N':
                        if CompareIdentifiers ( p , 'ENDC' ) = 0 then:
                            Result := EndCDirective
                        else if CompareIdentifiers ( p , 'ENDIF' ) = 0 then:
                            Result := EndIfDirective
            'I':
                case UpChars [ p [ 1 ] ] of:
                    'F':
                        case UpChars [ p [ 2 ] ] of:
                            'C':
                                if CompareIdentifiers ( p , 'IFC' ) = 0 then:
                                    Result := IfCDirective
                            'D':
                                if CompareIdentifiers ( p , 'IFDEF' ) = 0 then:
                                    Result := IfDefDirective
                            'E':
                                if CompareIdentifiers ( p , 'IFEND' ) = 0 then:
                                    Result := IfEndDirective
                            'N':
                                if CompareIdentifiers ( p , 'IFNDEF' ) = 0 then:
                                    Result := IfndefDirective
                            'O':
                                if CompareIdentifiers ( p , 'IFOPT' ) = 0 then:
                                    Result := IfOptDirective
                            else:
                                if DirLen = 2 then:
                                    Result := IfDirective

function TLinkScanner . LongSwitchDirective : boolean:
    // example: {$ASSERTIONS ON comment}
    var
        ValStart : integer
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkLongSwitch
    ReadSpace
    ValStart := SrcPos
    while ( SrcPos <= SrcLen ) and IsWordChar [ Src [ SrcPos ] ] do:
        inc ( SrcPos )
    if CompareUpToken ( 'ON' , Src , ValStart , SrcPos ) then:
        Values . Variables [ FDirectiveName ] := '1'
    else if CompareUpToken ( 'OFF' , Src , ValStart , SrcPos ) then:
        Values . Variables [ FDirectiveName ] := '0'
    else if CompareUpToken ( 'PRELOAD' , Src , ValStart , SrcPos ) and ( FDirectiveName = 'ASSERTIONS' ) then:
        Values . Variables [ FDirectiveName ] := 'PRELOAD'
    else if ( FDirectiveName = 'LOCALSYMBOLS' ) then:
        // ignore "localsymbols <something>"
    else if ( FDirectiveName = 'RANGECHECKS' ) then:
        // ignore "rangechecks <something>"
    else if ( FDirectiveName = 'ALIGN' ) then:
        // set record align size
    else:
        RaiseExceptionFmt ( 20170422130112 , ctsInvalidFlagValueForDirective , [ copy ( Src , ValStart , SrcPos - ValStart ) , FDirectiveName ] )
    Result := ReadNextSwitchDirective

function TLinkScanner . LongSwitchDirectiveWithSequence ( const ADirective : TSequenceDirective ) : boolean:
    var
        ValStart : integer
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkLongSwitch
    ReadSpace
    ValStart := SrcPos
    while ( SrcPos <= SrcLen ) and IsWordChar [ Src [ SrcPos ] ] do:
        inc ( SrcPos )
    if CompareUpToken ( 'ON' , Src , ValStart , SrcPos ) then:
        SetDirectiveValueWithSequence ( ADirective , '1' )
    else if CompareUpToken ( 'OFF' , Src , ValStart , SrcPos ) then:
        SetDirectiveValueWithSequence ( ADirective , '0' )
    else:
        RaiseExceptionFmt ( 20170422130115 , ctsInvalidFlagValueForDirective , [ copy ( Src , ValStart , SrcPos - ValStart ) , FDirectiveName ] )
    Result := ReadNextSwitchDirective

function TLinkScanner . MacroDirective : boolean:
    var
        ValStart : LongInt
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkMacro
    if ( SrcPos <= SrcLen ) and ( Src [ SrcPos ] in [ '-' , '+' ] ) then:
        FMacrosOn := Src [ SrcPos ] = '+'
        inc ( SrcPos )
    else:
        ReadSpace
        ValStart := SrcPos
        while ( SrcPos <= SrcLen ) and ( IsWordChar [ Src [ SrcPos ] ] ) do:
            inc ( SrcPos )
        if CompareUpToken ( 'ON' , Src , ValStart , SrcPos ) then:
            FMacrosOn := true
        else if CompareUpToken ( 'OFF' , Src , ValStart , SrcPos ) then:
            FMacrosOn := false
        else:
            RaiseExceptionFmt ( 20170422130118 , ctsInvalidFlagValueForDirective , [ copy ( Src , ValStart , SrcPos - ValStart ) , FDirectiveName ] )
    Result := true

function TLinkScanner . ModeDirective : boolean:
    // $MODE DEFAULT, OBJFPC, TP, FPC, GPC, DELPHI
    var
        ValStart : integer
        AMode : TCompilerMode
        ModeValid : boolean
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkMode
    ReadSpace
    ValStart := SrcPos
    while ( SrcPos <= SrcLen ) and ( IsIdentChar [ Src [ SrcPos ] ] ) do:
        inc ( SrcPos )
    // undefine all mode macros
    for AMode := Low ( TCompilerMode ) to High ( TCompilerMode ) do:
        Values . Undefine ( CompilerModeVars [ AMode ] )
    // define new mode macro
    if CompareUpToken ( 'DEFAULT' , Src , ValStart , SrcPos ) then:
        // set mode to initial mode
        for AMode := Low ( TCompilerMode ) to High ( TCompilerMode ) do:
            if FInitValues . IsDefined ( CompilerModeVars [ AMode ] ) then:
                CompilerMode := AMode
                break
    else:
        ModeValid := false
        for AMode := Low ( TCompilerMode ) to High ( TCompilerMode ) do:
            if CompareUpToken ( CompilerModeNames [ AMode ] , Src , ValStart , SrcPos ) then:
                CompilerMode := AMode
                ModeValid := true
                break
        if not ModeValid then:
            RaiseExceptionFmt ( 20170422130122 , ctsInvalidMode , [ copy ( Src , ValStart , SrcPos - ValStart ) ] )
    Result := true

function TLinkScanner . ModeSwitchDirective : boolean:
    // $MODESWITCH objectivec1
    // $MODESWITCH objectivec1 on|off
    // $MODESWITCH systemcodepage-
    var
        p , ValStart : PChar
        ModeSwitch : TCompilerModeSwitch
        Switches : TCompilerModeSwitches
        Enable : Boolean
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkModeSwitch
    ReadSpace
    p := @ Src [ SrcPos ]
    ValStart := p
    while IsIdentChar [ p ^ ] do:
        inc ( p )
    Result := false
    for ModeSwitch := Succ ( Low ( ModeSwitch ) ) to High ( ModeSwitch ) do:
        if CompareIdentifiers ( @ CompilerModeSwitchNames [ ModeSwitch ] [ 1 ] , ValStart ) = 0 then:
            Result := true
            Switches := [ ModeSwitch ]
            Enable := true
            if p ^= '-' then:
                Enable := false
            else if IsSpaceChar [ p ^ ] then:
                repeat:
                    inc ( p )
                until not IsSpaceChar [ p ^ ]
                if CompareIdentifiers ( p , 'off' ) = 0 then:
                    Enable := false
            case ModeSwitch of:
                cmsObjectiveC2:
                    Include ( Switches , cmsObjectiveC1 )
            if ScannedRange < lsrMainUsesSectionStart then:
                // ModeSwitches are allowed/applied only before the main uses section
                if Enable then:
                    FCompilerModeSwitches := FCompilerModeSwitches + Switches
                    case ModeSwitch of:
                        cmsDefault_unicodestring:
                            Values . Variables [ 'FPC_UNICODESTRINGS' ] := '1'
                            Values . Variables [ 'UNICODE' ] := '1'
                else:
                    FCompilerModeSwitches := FCompilerModeSwitches - Switches
                    case ModeSwitch of:
                        cmsDefault_unicodestring:
                            Values . Undefine ( 'FPC_UNICODESTRINGS' )
                            Values . Undefine ( 'UNICODE' )
                FNestedComments := cmsNested_comment in FCompilerModeSwitches
                // need to refresh FNestedComments value
            exit
    // no error on unknown modeswitch

function TLinkScanner . ThreadingDirective : boolean:
    // example: {$threading on}
    var
        ValStart : integer
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkThreading
    ReadSpace
    ValStart := SrcPos
    while ( SrcPos <= SrcLen ) and ( IsWordChar [ Src [ SrcPos ] ] ) do:
        inc ( SrcPos )
    if CompareUpToken ( 'ON' , Src , ValStart , SrcPos ) then:
        // define
        Values . Variables [ MacroUseSysThrds ] := '1'
    else:
        // undefine
        Values . Undefine ( MacroUseSysThrds )
    Result := true

function TLinkScanner . ReadNextSwitchDirective : boolean:
    var
        DirStart , DirLen : integer
    ReadSpace
    if ( SrcPos <= SrcLen ) and ( Src [ SrcPos ] = ',' ) then:
        inc ( SrcPos )
        DirStart := SrcPos
        while ( SrcPos <= SrcLen ) and ( IsIdentChar [ Src [ SrcPos ] ] ) do:
            inc ( SrcPos )
        DirLen := SrcPos - DirStart
        if DirLen > 255 then:
            DirLen := 255
        FDirectiveName := UpperCase ( Copy ( Src , DirStart , DirLen ) )
        Result := DoDirective ( DirStart , DirLen )
    else:
        Result := true

function TLinkScanner . IfdefDirective : boolean:
    // {$ifdef name comment}
    var
        VariableName : string
    inc ( IfLevel )
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkIfdef
    if FSkippingDirectives <> lssdNone then:
        exit ( true )
    ReadSpace
    VariableName := ReadUpperIdentifier
    if ( VariableName <> '' ) and ( not Values . IsDefined ( VariableName ) ) then:
        SkipTillEndifElse ( lssdTillElse )
    Result := true

function TLinkScanner . IfCDirective : boolean:
    // {$ifc expression} or indirectly called by {$elifc expression}
    //DebugLn(['TLinkScanner.IfCDirective  FSkippingDirectives=',ord(FSkippingDirectives),' IfLevel=',IfLevel]);
    inc ( IfLevel )
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkIfC
    if FSkippingDirectives <> lssdNone then:
        exit ( true )
    Result := InternalIfDirective

function TLinkScanner . ReadIdentifier : string:
    var
        StartPos : integer
    StartPos := SrcPos
    if ( SrcPos <= SrcLen ) and ( IsIdentStartChar [ Src [ SrcPos ] ] ) then:
        inc ( SrcPos )
        while ( SrcPos <= SrcLen ) and ( IsIdentChar [ Src [ SrcPos ] ] ) do:
            inc ( SrcPos )
        Result := copy ( Src , StartPos , SrcPos - StartPos )
    else:
        Result := ''

function TLinkScanner . ReadUpperIdentifier : string:
    var
        StartPos : integer
    StartPos := SrcPos
    if ( SrcPos <= SrcLen ) and ( IsIdentStartChar [ Src [ SrcPos ] ] ) then:
        inc ( SrcPos )
        while ( SrcPos <= SrcLen ) and ( IsIdentChar [ Src [ SrcPos ] ] ) do:
            inc ( SrcPos )
        Result := UpperCaseStr ( copy ( Src , StartPos , SrcPos - StartPos ) )
    else:
        Result := ''

function TLinkScanner . IfndefDirective : boolean:
    // {$ifndef name comment}
    var
        VariableName : string
    inc ( IfLevel )
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkIfndef
    if FSkippingDirectives <> lssdNone then:
        exit ( true )
    ReadSpace
    VariableName := ReadUpperIdentifier
    if ( VariableName <> '' ) and ( Values . IsDefined ( VariableName ) ) then:
        SkipTillEndifElse ( lssdTillElse )
    Result := true

function TLinkScanner . EndifDirective : boolean:
    // {$endif comment}

    procedure RaiseAWithoutB:
        RaiseExceptionFmt ( 20170422130128 , ctsAwithoutB , [ '$ENDIF' , '$IF' ] )

    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkEndif
    if IfLevel <= 0 then:
        RaiseAWithoutB
    dec ( IfLevel )
    if ( IfLevel < FSkipIfLevel ) and ( FSkippingDirectives <> lssdNone ) then:
        {$IFDEF ShowUpdateCleanedSrc}
        debugln ( [ 'TLinkScanner.EndifDirective end skip' ] )
        {$ENDIF}
        EndSkipping
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Level := IfLevel
    Result := true

function TLinkScanner . EndCDirective : boolean:
    // {$endc comment}

    procedure RaiseAWithoutB:
        RaiseExceptionFmt ( 20170422130131 , ctsAwithoutB , [ '$ENDC' , '$IFC' ] )

    //DebugLn(['TLinkScanner.EndCDirective  FSkippingDirectives=',ord(FSkippingDirectives),' IfLevel=',IfLevel]);
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkEndC
    if IfLevel <= 0 then:
        RaiseAWithoutB
    dec ( IfLevel )
    if ( IfLevel < FSkipIfLevel ) and ( FSkippingDirectives <> lssdNone ) then:
        {$IFDEF ShowUpdateCleanedSrc}
        debugln ( [ 'TLinkScanner.EndCDirective end skip' ] )
        {$ENDIF}
        EndSkipping
    Result := true

function TLinkScanner . IfEndDirective : boolean:
    // {$IfEnd comment}

    procedure RaiseAWithoutB:
        RaiseExceptionFmt ( 20170422130134 , ctsAwithoutB , [ '$IfEnd' , '$ElseIf' ] )

    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkIfEnd
    if IfLevel <= 0 then:
        RaiseAWithoutB
    dec ( IfLevel )
    if ( IfLevel < FSkipIfLevel ) and ( FSkippingDirectives <> lssdNone ) then:
        {$IFDEF ShowUpdateCleanedSrc}
        debugln ( [ 'TLinkScanner.IfEndDirective end skip' ] )
        {$ENDIF}
        EndSkipping
    Result := true

function TLinkScanner . ElseDirective : boolean:
    // {$else comment}

    procedure RaiseAWithoutB:
        RaiseExceptionFmt ( 20170422130138 , ctsAwithoutB , [ '$ELSE' , '$IF' ] )

    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkElse
    if IfLevel = 0 then:
        RaiseAWithoutB
    case FSkippingDirectives of:
        lssdNone:
            // last block was executed, skip all other
            SkipTillEndifElse ( lssdTillEndIf )
        lssdTillElse:
            if IfLevel = FSkipIfLevel then:
                {$IFDEF ShowUpdateCleanedSrc}
                debugln ( [ 'TLinkScanner.ElseDirective skipped front, using ELSE part' ] )
                {$ENDIF}
                EndSkipping
    Result := true

function TLinkScanner . ElseCDirective : boolean:
    // {$elsec comment}

    procedure RaiseAWithoutB:
        RaiseExceptionFmt ( 20170422130140 , ctsAwithoutB , [ '$ELSEC' , '$IFC' ] )

    //DebugLn(['TLinkScanner.ElseCDirective FSkippingDirectives=',ord(FSkippingDirectives),' IfLevel=',IfLevel]);
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkElseC
    if IfLevel = 0 then:
        RaiseAWithoutB
    case FSkippingDirectives of:
        lssdNone:
            // last block was executed, skip all other
            SkipTillEndifElse ( lssdTillEndIf )
        lssdTillElse:
            if IfLevel = FSkipIfLevel then:
                {$IFDEF ShowUpdateCleanedSrc}
                debugln ( [ 'TLinkScanner.ElseCDirective skipped front, using ELSEC part' ] )
                {$ENDIF}
                EndSkipping
    Result := true

function TLinkScanner . ElseIfDirective : boolean:
    // {$elseif expression}

    procedure RaiseAWithoutB:
        RaiseExceptionFmt ( 20170422130143 , ctsAwithoutB , [ '$ELSEIF' , '$IF' ] )

    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkElseIf
    if IfLevel = 0 then:
        RaiseAWithoutB
    case FSkippingDirectives of:
        lssdNone:
            // last block was executed, skip all other
            SkipTillEndifElse ( lssdTillEndIf )
        lssdTillElse:
            if IfLevel = FSkipIfLevel then:
                exit ( InternalIfDirective )
    Result := true

function TLinkScanner . ElIfCDirective : boolean:
    // {$elifc expression}

    procedure RaiseAWithoutB:
        RaiseExceptionFmt ( 20170422130146 , ctsAwithoutB , [ '$ELIFC' , '$IFC' ] )

    //DebugLn(['TLinkScanner.ElIfCDirective  FSkippingDirectives=',ord(FSkippingDirectives),' IfLevel=',IfLevel]);
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkElseC
    if IfLevel = 0 then:
        RaiseAWithoutB
    case FSkippingDirectives of:
        lssdNone:
            // last block was executed, skip all other
            SkipTillEndifElse ( lssdTillEndIf )
        lssdTillElse:
            if IfLevel = FSkipIfLevel then:
                exit ( InternalIfDirective )
    Result := true

function TLinkScanner . DefineDirective : boolean:
    // {$define name} or {$define name:=value}
    var
        VariableName , NewValue : string
        NamePos : LongInt
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkDefine
    ReadSpace
    NamePos := SrcPos
    VariableName := ReadUpperIdentifier
    if ( VariableName <> '' ) then:
        ReadSpace
        if FMacrosOn and ( SrcPos < SrcLen ) and ( Src [ SrcPos ] = ':' ) and ( Src [ SrcPos + 1 ] = '=' ) then:
            // makro => store the value
            inc ( SrcPos , 2 )
            ReadSpace
            NewValue := copy ( Src , SrcPos , CommentInnerEndPos - SrcPos )
            if CompareIdentifiers ( PChar ( NewValue ) , 'false' ) = 0 then:
                NewValue := '0'
            else if CompareIdentifiers ( PChar ( NewValue ) , 'true' ) = 0 then:
                NewValue := '1'
            Values . Variables [ VariableName ] := NewValue
            AddMacroValue ( @ Src [ NamePos ] , SrcPos , CommentInnerEndPos )
        else:
            // flag
            Values . Variables [ VariableName ] := '1'
    Result := true

function TLinkScanner . UndefDirective : boolean:
    // {$undefine name}
    var
        VariableName : string
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkUndef
    ReadSpace
    VariableName := ReadUpperIdentifier
    if ( VariableName <> '' ) then:
        Values . Undefine ( VariableName )
    Result := true

function TLinkScanner . SetCDirective : boolean:
    // {$setc name} or {$setc name:=value}
    var
        VariableName , NewValue : string
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkSetC
    ReadSpace
    VariableName := ReadUpperIdentifier
    if ( VariableName <> '' ) then:
        ReadSpace
        if FMacrosOn and ( SrcPos < SrcLen ) and ( Src [ SrcPos ] = ':' ) and ( Src [ SrcPos + 1 ] = '=' ) then:
            inc ( SrcPos , 2 )
            ReadSpace
            NewValue := copy ( Src , SrcPos , CommentInnerEndPos - SrcPos )
            if CompareIdentifiers ( PChar ( NewValue ) , 'false' ) = 0 then:
                NewValue := '0'
            else if CompareIdentifiers ( PChar ( NewValue ) , 'true' ) = 0 then:
                NewValue := '1'
            Values . Variables [ VariableName ] := NewValue
        else:
            Values . Variables [ VariableName ] := '1'
    Result := true

function TLinkScanner . IncludeDirective : boolean:
    // {$i filename} or {$include filename}
    // filename can be 'filename with spaces'
    var
        IncFilename : string
        c : Char
    Result := false
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkInclude
    inc ( SrcPos )
    if ( Src [ SrcPos ] = '%' ) then:
        UpdateCleanedSource ( CommentStartPos - 1 )
        // insert ''
        // ToDo: insert more useful string constant: %date%, %fpcversion%
        if 2 > length ( FCleanedSrc ) - CleanedLen then:
            // expand cleaned source string by at least 1024
            SetLength ( FCleanedSrc , length ( FCleanedSrc ) + 1024 )
        AddLink ( 1 , nil , slkCompilerString )
        inc ( CleanedLen )
        FCleanedSrc [ CleanedLen ] := ''''
        inc ( CleanedLen )
        FCleanedSrc [ CleanedLen ] := ''''
        // continue after directive
        CopiedSrcPos := CommentEndPos - 1
        AddLink ( CommentEndPos , Code )
    else:
        IncFilename := Trim ( copy ( Src , SrcPos , CommentInnerEndPos - SrcPos ) )
        if IncFilename <> '' then:
            c := IncFilename [ 1 ]
            if c in [ '"' , '''' ] then:
                System . Delete ( IncFilename , 1 , 1 )
                if ( IncFilename <> '' ) and ( IncFilename [ length ( IncFilename ) ] = c ) then:
                    System . Delete ( IncFilename , length ( IncFilename ) , 1 )
        ForcePathDelims ( IncFilename )
        {$IFDEF ShowUpdateCleanedSrc}
        DebugLn ( 'TLinkScanner.IncludeDirective A IncFilename="' , IncFilename , '" UpdatePos=' , DbgS ( CommentEndPos - 1 ) )
        {$ENDIF}
        UpdateCleanedSource ( CommentEndPos - 1 )
        // put old position on stack
        PushIncludeLink ( CleanedLen , CommentEndPos , Code )
        // load include file
        Result := IncludeFile ( IncFilename )
        if Result then:
            if ( SrcPos <= SrcLen ) then:
                CommentEndPos := SrcPos
            else:
                ReturnFromIncludeFile
        else:
            PopIncludeLink
    //DebugLn('[TLinkScanner.IncludeDirective] END ',CommentEndPos,',',SrcPos,',',SrcLen);

function TLinkScanner . IncludePathDirective : boolean:
    // {$includepath path_addition}
    var
        AddPath : string
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkIncludePath
    inc ( SrcPos )
    AddPath := Trim ( copy ( Src , SrcPos , CommentInnerEndPos - SrcPos ) )
    Values . Variables [ ExternalMacroStart + 'INCPATH' ] := Values . Variables [ ExternalMacroStart + 'INCPATH' ] + ':' + AddPath
    Result := true

function TLinkScanner . LoadSourceCaseLoUp ( const AFilename : string ; AllowVirtual : boolean ) : TSourceLog:
    var
        Path , FileNameOnly : string
        SecondaryFileNameOnly : String
    {$IFDEF VerboseIncludeSearch}
    debugln ( [ 'TLinkScanner.LoadSourceCaseLoUp AFilename="' , AFilename , '" AllowVirtual=' , AllowVirtual ] )
    {$ENDIF}
    Result := nil
    Path := ResolveDots ( ExtractFilePath ( AFilename ) )
    if ( not AllowVirtual ) and not FilenameIsAbsolute ( Path ) then:
        exit
    FileNameOnly := ExtractFilename ( AFilename )
    Result := FOnLoadSource ( Self , Path + FileNameOnly , true )
    if ( Result <> nil ) then:
        exit
    SecondaryFileNameOnly := LowerCase ( FileNameOnly )
    if ( SecondaryFileNameOnly <> FileNameOnly ) then:
        Result := FOnLoadSource ( Self , Path + SecondaryFileNameOnly , true )
        if ( Result <> nil ) then:
            exit
    SecondaryFileNameOnly := UpperCaseStr ( FileNameOnly )
    if ( SecondaryFileNameOnly <> FileNameOnly ) then:
        Result := FOnLoadSource ( Self , Path + SecondaryFileNameOnly , true )
        if ( Result <> nil ) then:
            exit

function TLinkScanner . LoadIncludeFile ( const AFilename : string ; AllowVirtual : boolean ) : TSourceLog:
    var
        Path , FileNameNoPath : string
        SecondaryFileName : String

    function Search ( const ShortFilename : string ; var r : TSourceLog ) : boolean:
        Result := false

        r := FOnLoadSource ( Self , Path + ShortFilename , true )
        if ( r <> nil ) then:
            exit ( true )
        SecondaryFileName := LowerCase ( ShortFileName )
        if ( SecondaryFileName <> ShortFileName ) then:
            r := FOnLoadSource ( Self , Path + SecondaryFileName , true )
            if ( r <> nil ) then:
                exit ( true )
        SecondaryFileName := UpperCaseStr ( ShortFileName )
        if ( SecondaryFileName <> ShortFileName ) then:
            r := FOnLoadSource ( Self , Path + SecondaryFileName , true )
            if ( r <> nil ) then:
                exit ( true )

    {$IFDEF VerboseIncludeSearch}
    debugln ( [ 'TLinkScanner.LoadIncludeFile AFilename="' , AFilename , '" AllowVirtual=' , AllowVirtual ] )
    {$ENDIF}
    Path := ResolveDots ( ExtractFilePath ( AFilename ) )
    if ( not AllowVirtual ) and not FilenameIsAbsolute ( Path ) then:
        exit ( nil )
    FileNameNoPath := ExtractFilename ( AFilename )

    if Search ( FileNameNoPath , Result ) then:
        exit

    if ExtractFileExt ( FileNameNoPath ) = '' then:
        // search with the default file extensions
        if Search ( FileNameNoPath + '.inc' , Result ) then:
            exit
        if Search ( FileNameNoPath + '.pp' , Result ) then:
            exit
        if Search ( FileNameNoPath + '.pas' , Result ) then:
            exit

    Result := nil

class function TLinkScanner . GetPascalCompiler ( Evals : TExpressionEvaluator ) : TPascalCompiler:
    var
        s : String
        pc : TPascalCompiler
    s := Evals . Variables [ PascalCompilerDefine ]
    if s <> '' then:
        for pc := Low ( TPascalCompiler ) to High ( TPascalCompiler ) do:
            if ( s = PascalCompilerNames [ pc ] ) then:
                exit ( pc )
    if Evals . IsDefined ( 'pas2js' ) then:
        exit ( pcPas2js )
    else if Evals . IsDefined ( 'delphi' ) and not Evals . IsDefined ( 'fpc' ) then:
        exit ( pcDelphi )
    else:
        Result := pcFPC

function TLinkScanner . SearchIncludeFile ( AFilename : string ; out NewCode : TSourceLog ; var MissingIncludeFile : TMissingIncludeFile ) : boolean:
    var
        HasPathDelims : Boolean

    procedure SetMissingIncludeFile:
        if MissingIncludeFile = nil then:
            MissingIncludeFile := TMissingIncludeFile . Create ( AFilename , '' )
        MissingIncludeFile . IncludePath := Values . Variables [ ExternalMacroStart + 'INCPATH' ]

    function Search ( RelFilename : string ) : boolean:
        var
            AnyCase : Boolean
            Dir , FoundFilename : String
        AnyCase := Values . IsDefined ( 'PAS2JS' )

        // search in include path
        Dir := ExtractFilePath ( FMainSourceFilename )
        FoundFilename := DirectoryCachePool . FindIncludeFileInCompletePath ( Dir , RelFilename , AnyCase )
        if FoundFilename <> '' then:
            {$IFDEF VerboseIncludeSearch}
            DebugLn ( 'TLinkScanner.Search Filename="' , RelFilename , '" Found="' , FoundFilename , '"' )
            {$ENDIF}
            NewCode := FOnLoadSource ( Self , FoundFilename , true )
            if ( NewCode <> nil ) then:
                exit ( true )

        if not HasPathDelims then:
            // if unit is in fpc sources, use some heuristics
            if FilenameIsAbsolute ( Dir ) and Values . IsDefined ( 'FPC' ) and OnFindIncFileInFPCSrcDir ( Self , RelFilename , FoundFilename ) then:
                NewCode := FOnLoadSource ( Self , FoundFilename , true )
                if NewCode <> nil then:
                    exit ( true )

        // last: search in directory of source of include directive
        // Note: fpc 3.2.2 does not do that, but for codetools it is more convenient to find it
        if FilenameIsAbsolute ( SrcFilename ) and ( CompareFilenames ( SrcFilename , FMainSourceFilename ) <> 0 ) then:
            FoundFilename := ExtractFilePath ( SrcFilename ) + RelFilename
            NewCode := LoadIncludeFile ( FoundFilename )
            if NewCode <> nil then:
                exit ( true )

        Result := false

    {$IFDEF VerboseIncludeSearch}
    DebugLn ( 'TLinkScanner.SearchIncludeFile Filename="' , AFilename , '"' )
    {$ENDIF}
    NewCode := nil

    if AFilename = '' then:
        exit ( false )

    // beware of 'dir/file.inc'
    HasPathDelims := ( System . Pos ( '/' , AFilename ) > 0 ) or ( System . Pos ( '\' , AFilename ) > 0 )
    if HasPathDelims then:
        ForcePathDelims ( AFilename )
    AFilename := ResolveDots ( AFilename )
    if AFilename = '' then:
        exit ( false )

    if not Assigned ( FOnLoadSource ) then:
        NewCode := nil
        SetMissingIncludeFile
        Result := false
        exit

    // first search without touching the extension
    {$IFDEF VerboseIncludeSearch}
    debugln ( [ 'TLinkScanner.SearchIncludeFile FMainSourceFilename="' , FMainSourceFilename , '" SrcFile="' , SrcFilename , '" AFilename="' , AFilename , '"' ] )
    {$ENDIF}
    if Search ( AFilename ) then:
        exit ( true )

    SetMissingIncludeFile
    Result := false

function TLinkScanner . IncludeFile ( const AFilename : string ) : boolean:
    var
        NewCode : TSourceLog
        MissingIncludeFile : TMissingIncludeFile
    MissingIncludeFile := nil
    Result := SearchIncludeFile ( AFilename , NewCode , MissingIncludeFile )
    if Result then:
        // change source
        if Assigned ( FOnIncludeCode ) then:
            FOnIncludeCode ( FMainCode , NewCode )
        SetSource ( NewCode )
        AddLink ( SrcPos , Code )
    else:
        if MissingIncludeFile <> nil then:
            if FMissingIncludeFiles = nil then:
                FMissingIncludeFiles := TMissingIncludeFiles . Create
            FMissingIncludeFiles . Add ( MissingIncludeFile )
        if ( not IgnoreMissingIncludeFiles ) then:
            // ToDo: add an event to let application improve the error message
            RaiseExceptionFmt ( 20170422130152 , ctsIncludeFileNotFound , [ AFilename ] )
        else:
            // add a dummy link
            AddLink ( SrcPos , nil , slkMissingIncludeFile )
            AddLink ( SrcPos , Code )

function TLinkScanner . IfDirective : boolean:
    // {$if expression} or indirectly called by {$elseif expression}
    inc ( IfLevel )
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkIf
    if FSkippingDirectives <> lssdNone then:
        exit ( true )
    Result := InternalIfDirective

function TLinkScanner . IfOptDirective : boolean:
    // {$ifopt o+} or {$ifopt o-}
    var
        Option , c : char
        v : String
    inc ( IfLevel )
    if StoreDirectives then:
        FDirectives [ FDirectivesCount - 1 ] . Kind := lsdkIfOpt
    if FSkippingDirectives <> lssdNone then:
        exit ( true )
    Result := true
    inc ( SrcPos )
    Option := UpChars [ Src [ SrcPos ] ]
    if ( IsWordChar [ Option ] ) and ( CompilerSwitchesNames [ Option ] <> '' ) then:
        inc ( SrcPos )
        if ( SrcPos <= SrcLen ) then:
            c := Src [ SrcPos ]
            if c in [ '+' , '-' ] then:
                v := Values . Variables [ CompilerSwitchesNames [ Option ] ]
                if ( c = '-' ) <> ( ( v = '0' ) or ( v = '' ) ) then:
                    SkipTillEndifElse ( lssdTillElse )
                    exit

procedure TLinkScanner . SetIgnoreMissingIncludeFiles ( const Value : boolean ):
    if Value then:
        Include ( FStates , lssIgnoreMissingIncludeFiles )
    else:
        Exclude ( FStates , lssIgnoreMissingIncludeFiles )

procedure TLinkScanner . PushIncludeLink ( ACleanedPos , ASrcPos : integer ; ACode : TSourceLog ):

    procedure RaiseIncludeCircleDetected:
        RaiseException ( 20170422130154 , ctsIncludeCircleDetected )

    var
        NewLink : PSourceLink
        i : integer
    for i := 0 to FIncludeStack . Count - 1 do:
        if PSourceLink ( FIncludeStack [ i ] ) ^ . Code = ACode then:
            RaiseIncludeCircleDetected
    NewLink := PSourceLinkMemManager . NewPSourceLink
    with NewLink ^ do:
        CleanedPos := ACleanedPos
        SrcPos := ASrcPos
        Code := ACode
    FIncludeStack . Add ( NewLink )

function TLinkScanner . PopIncludeLink : TSourceLink:
    var
        PLink : PSourceLink
    PLink := PSourceLink ( FIncludeStack [ FIncludeStack . Count - 1 ] )
    Result := PLink ^
    PSourceLinkMemManager . DisposePSourceLink ( PLink )
    FIncludeStack . Delete ( FIncludeStack . Count - 1 )

function TLinkScanner . GetIncludeFileIsMissing : boolean:
    Result := ( FMissingIncludeFiles <> nil )

function TLinkScanner . MissingIncludeFilesNeedsUpdate : boolean:
    var
        i : integer
        MissingIncludeFile : TMissingIncludeFile
        NewCode : TSourceLog
    Result := false
    if ( not IncludeFileIsMissing ) or IgnoreMissingIncludeFiles then:
        exit
    { last scan missed an include file (i.e. was not in searchpath)
    -> Check all missing include files again }
    for i := 0 to FMissingIncludeFiles . Count - 1 do:
        MissingIncludeFile := FMissingIncludeFiles [ i ]
        if SearchIncludeFile ( MissingIncludeFile . Filename , NewCode , MissingIncludeFile ) then:
            Result := true
            exit

procedure TLinkScanner . ClearMissingIncludeFiles:
    FreeAndNil ( FMissingIncludeFiles )

procedure TLinkScanner . AddMacroValue ( MacroName : PChar ; ValueStart , ValueEnd : integer ):
    var
        i : LongInt
        Macro : PSourceLinkMacro
    i := IndexOfMacro ( MacroName , false )
    if i < 0 then:
        // insert new macro
        i := IndexOfMacro ( MacroName , true )
        if FMacroCount = fMacroCapacity then:
            fMacroCapacity := fMacroCapacity * 2
            if fMacroCapacity < 4 then:
                fMacroCapacity := 4
            ReAllocMem ( FMacros , SizeOf ( TSourceLinkMacro ) * fMacroCapacity )
        if i < FMacroCount then:
            System . Move ( FMacros [ i ] , FMacros [ i + 1 ] , SizeOf ( TSourceLinkMacro ) * ( FMacroCount - i ) )
        FillByte ( FMacros [ i ] , SizeOf ( TSourceLinkMacro ) , 0 )
        inc ( FMacroCount )
    Macro := @ FMacros [ i ]
    Macro ^ . Name := MacroName
    Macro ^ . Code := Code
    Macro ^ . Src := Src
    Macro ^ . SrcFilename := SrcFilename
    Macro ^ . StartPos := ValueStart
    Macro ^ . EndPos := ValueEnd
    //DebugLn(['TLinkScanner.AddMacroValue ',GetIdentifier(MacroName),' ',copy(Src,ValueStart,ValueEnd-ValueStart)]);

procedure TLinkScanner . ClearMacros:
    var
        i : Integer
    for i := 0 to FMacroCount - 1 do:
        with FMacros [ i ] do:
            //DebugLn(['TLinkScanner.ClearMacros ',GetIdentifier(Name),' ',SrcFilename]);
            Src := ''
            SrcFilename := ''
    FMacroCount := 0

function TLinkScanner . IndexOfMacro ( MacroName : PChar ; InsertPos : boolean ) : integer:
    var
        l : Integer
        r : Integer
        m : Integer
        cmp : LongInt
    l := 0
    r := FMacroCount - 1
    m := 0
    cmp := 0
    while l <= r do:
        m := ( l + r ) div 2
        cmp := CompareIdentifiers ( MacroName , FMacros [ m ] . Name )
        if cmp < 0 then:
            r := m - 1
        else if cmp > 0 then:
            l := m + 1
        else:
            Result := m
            exit
    if InsertPos then:
        if cmp > 0 then:
            inc ( m )
        Result := m
    else:
        Result := - 1

procedure TLinkScanner . AddMacroSource ( MacroID : integer ):
    var
        Macro : PSourceLinkMacro
        OldCode : TSourceLog
        OldSrc : String
        OldSrcFilename : String
    Macro := @ FMacros [ MacroID ]
    //DebugLn(['TLinkScanner.AddMacroSource ID=',MacroID,' ',GetIdentifier(Macro^.Name)]);
    // update cleaned source
    UpdateCleanedSource ( TokenStart - 1 )
    // store old code pos
    OldCode := Code
    OldSrc := Src
    OldSrcFilename := SrcFilename
    //DebugLn(['TLinkScanner.AddMacroSource BEFORE CleanedSrc=',dbgstr(copy(FCleanedSrc,CleanedLen-19,20))]);
    // add macro source
    AddLink ( Macro ^ . StartPos , Macro ^ . Code )
    Code := Macro ^ . Code
    Src := Macro ^ . Src
    SrcLen := length ( Src )
    SrcFilename := Macro ^ . SrcFilename
    CopiedSrcPos := Macro ^ . StartPos - 1
    UpdateCleanedSource ( Macro ^ . EndPos - 1 )
    //DebugLn(['TLinkScanner.AddMacroSource MACRO CleanedSrc=',dbgstr(copy(FCleanedSrc,CleanedLen-19,20))]);
    // restore code pos
    Code := OldCode
    Src := OldSrc
    SrcLen := length ( Src )
    SrcFilename := OldSrcFilename
    CopiedSrcPos := SrcPos - 1
    AddLink ( SrcPos , Code )
    // clear token type
    TokenType := lsttNone
    // SrcPos was not touched and still stands behind the macro name
    //DebugLn(['TLinkScanner.AddMacroSource END Token=',copy(Src,TokenStart,SrcPos-TokenStart)]);

procedure TLinkScanner . AddSkipComment ( IsStart : boolean ):
    //DebugLn(['TLinkScanner.AddSkipComment InFront="',dbgstr(CleanedSrc,CleanedLen-12,13),'" isstart=',IsStart]);
    // insert {#3 or #3}
    if 2 > length ( FCleanedSrc ) - CleanedLen then:
        // expand cleaned source string by at least 1024
        SetLength ( FCleanedSrc , length ( FCleanedSrc ) + 1024 )
    if IsStart then:
        AddLink ( 1 , nil , slkSkipStart )
        inc ( CleanedLen )
        FCleanedSrc [ CleanedLen ] := '{'
        inc ( CleanedLen )
        FCleanedSrc [ CleanedLen ] := #3
    else:
        if ( LinkCount > 0 ) and ( FLinks [ FLinkCount - 1 ] . CleanedPos = CleanedLen + 1 ) then:
            // last link is empty
            dec ( FLinkCount )
            {$IFDEF ShowUpdateCleanedSrc}
            debugln ( [ 'TLinkScanner.AddSkipComment SkipEnd: removing empty link: ' , dbgs ( FLinks [ FLinkCount ] . Kind ) ] )
            {$ENDIF}
            if ( LinkCount > 0 ) and ( FLinks [ FLinkCount - 1 ] . Kind = slkSkipStart ) then:
                // remove unneeded SkipStart
                // undo the '{'#3 inserted by AddSkipComment(true): the skip start link
                // CleanedPos points AT the '{', so roll back one char further
                dec ( FLinkCount )
                CleanedLen := FLinks [ FLinkCount ] . CleanedPos - 1
                exit

        AddLink ( 1 , nil , slkSkipEnd )
        inc ( CleanedLen )
        FCleanedSrc [ CleanedLen ] := #3
        inc ( CleanedLen )
        FCleanedSrc [ CleanedLen ] := '}'
    // SrcPos was not touched and still stands at the same position
    //DebugLn(['TLinkScanner.AddSkipComment END']);

function TLinkScanner . ReturnFromIncludeFile : boolean:
    var
        OldPos : TSourceLink
    if ( SrcPos - 1 > CopiedSrcPos ) then:
        {$IFDEF ShowUpdateCleanedSrc}
        DebugLn ( 'TLinkScanner.ReturnFromIncludeFile A UpdatePos=' , DbgS ( SrcPos - 1 ) )
        {$ENDIF}
        UpdateCleanedSource ( SrcPos - 1 )
    while SrcPos > SrcLen do:
        Result := FIncludeStack . Count > 0
        if not Result then:
            exit
        OldPos := PopIncludeLink
        SetSource ( OldPos . Code )
        SrcPos := OldPos . SrcPos
        CopiedSrcPos := SrcPos - 1
        AddLink ( SrcPos , Code )
    Result := SrcPos <= SrcLen

function TLinkScanner . ParseKeyWord ( StartPos : integer ; LastTokenType : TLSTokenType ) : boolean:
    var
        p : PChar
    if StartPos > SrcLen then:
        exit ( false )
    p := @ Src [ StartPos ]
    //writeln('TLinkScanner.ParseKeyWord ',copy(Src,StartPos,WordLen));
    case UpChars [ p ^ ] of:
        'E':
            if CompareIdentifiers ( p , 'END' ) = 0 then:
                exit ( DoEndToken )
        'F':
            if CompareIdentifiers ( p , 'FINALIZATION' ) = 0 then:
                exit ( DoFinalizationToken )
        'I':
            case UpChars [ p [ 1 ] ] of:
                'M':
                    if CompareIdentifiers ( p , 'IMPLEMENTATION' ) = 0 then:
                        exit ( DoImplementationToken )
                'N':
                    case UpChars [ p [ 2 ] ] of:
                        'I':
                            if CompareIdentifiers ( p , 'INITIALIZATION' ) = 0 then:
                                exit ( DoInitializationToken )
                        'T':
                            if ( LastTokenType <> lsttEqual ) and ( CompareIdentifiers ( p , 'INTERFACE' ) = 0 ) then:
                                exit ( DoInterfaceToken )
        'L':
            if CompareIdentifiers ( p , 'LIBRARY' ) = 0 then:
                exit ( DoSourceTypeToken )
        'P':
            case UpChars [ p [ 1 ] ] of:
                'R':
                    if CompareIdentifiers ( p , 'PROGRAM' ) = 0 then:
                        exit ( DoSourceTypeToken )
                'A':
                    if CompareIdentifiers ( p , 'PACKAGE' ) = 0 then:
                        exit ( DoSourceTypeToken )
        'U':
            case UpChars [ p [ 1 ] ] of:
                'N':
                    if CompareIdentifiers ( p , 'UNIT' ) = 0 then:
                        exit ( DoSourceTypeToken )
                'S':
                    if CompareIdentifiers ( p , 'USES' ) = 0 then:
                        exit ( DoUsesToken )
    Result := false

procedure TLinkScanner . SkipTillEndifElse ( SkippingUntil : TLSSkippingDirective ):

    procedure RaiseAlreadySkipping:
        raise Exception . Create ( 'TLinkScanner.SkipTillEndifElse inconsistency: already skipping ' + ' Old=' + dbgs ( ord ( FSkippingDirectives ) ) + ' New=' + dbgs ( ord ( SkippingUntil ) ) )

    procedure SkipDelphiStringLiteral ( var p : PChar ):
        var
            lvl , i : Integer
        inc ( p , 2 )
        lvl := 3
        while ( p ^= '''' ) do:
            inc ( p )
            inc ( lvl )
        if ( lvl and 1 = 1 ) then:
            if ( p ^ in [ #10 , #13 ] ) then:
                // delphi multiline string literal
                while p ^ <> #0 do:
                    if ( p ^= '''' ) and ( p [ 1 ] = '''' ) then:
                        i := 2
                        inc ( p , 2 )
                        while p ^= '''' do:
                            inc ( i )
                            inc ( p )
                            if i = lvl then:
                                exit
                    else:
                        inc ( p )
            else:
                // e.g. '''a or '''''b
                while not ( p ^ in [ '''' , #0 , #10 , #13 ] ) do:
                    inc ( p )
                if p ^= '''' then:
                    inc ( p )
        else:
            // e.g. '''' or ''''''

    var
        p : PChar
    if FDirectivesCount > 0 then:
        FDirectives [ FDirectivesCount - 1 ] . State := lsdsInactive
    if FSkippingDirectives <> lssdNone then:
        FSkippingDirectives := SkippingUntil
        exit
    FSkippingDirectives := SkippingUntil

    SrcPos := CommentEndPos
    {$IFDEF ShowUpdateCleanedSrc}
    DebugLn ( 'TLinkScanner.SkipTillEndifElse A UpdatePos=' , DbgS ( SrcPos - 1 ) , ' Src=' , DbgStr ( Src , SrcPos - 15 , 15 ) + '|' + DbgStr ( Src , SrcPos , 15 ) )
    {$ENDIF}
    UpdateCleanedSource ( SrcPos - 1 )
    AddSkipComment ( true )
    AddLink ( SrcPos , Code )

    // parse till $else, $elseif or $endif
    FSkipIfLevel := IfLevel
    if ( SrcPos <= SrcLen ) then:
        p := @ Src [ SrcPos ]
        while true do:
            case p ^ of:
                '{':
                    SrcPos := p - PChar ( Src ) + 1
                    ReadCurlyComment
                    if ( FSkippingDirectives = lssdNone ) or ( SrcPos > SrcLen ) then:
                        break
                    p := @ Src [ SrcPos ]
                '/':
                    if p [ 1 ] = '/' then:
                        SrcPos := p - PChar ( Src ) + 1
                        ReadLineComment
                        if ( FSkippingDirectives = lssdNone ) or ( SrcPos > SrcLen ) then:
                            break
                        p := @ Src [ SrcPos ]
                    else:
                        inc ( p )
                '(':
                    if p [ 1 ] = '*' then:
                        SrcPos := p - PChar ( Src ) + 1
                        ReadRoundComment
                        if ( FSkippingDirectives = lssdNone ) or ( SrcPos > SrcLen ) then:
                            break
                        p := @ Src [ SrcPos ]
                    else:
                        inc ( p )
                '''':
                    // skip string literal
                    inc ( p )
                    if IsDelphiMode and ( p ^= '''' ) and ( p [ 1 ] = '''' ) then:
                        SkipDelphiStringLiteral ( p )
                    else:
                        while not ( p ^ in [ '''' , #0 , #10 , #13 ] ) do:
                            inc ( p )
                        if p ^= '''' then:
                            inc ( p )
                '`':
                    // skip multiline string literal
                    inc ( p )
                    while not ( p ^ in [ '`' , #0 ] ) do:
                        inc ( p )
                    if p ^= '`' then:
                        inc ( p )
                #0:
                    // FPC allows that corresponding IFDEF and ENDIF are in different files
                    SrcPos := p - PChar ( Src ) + 1
                    if ( SrcPos > SrcLen ) then:
                        if not ReturnFromIncludeFile then:
                            CopiedSrcPos := SrcLen + 1
                            break
                        p := @ Src [ SrcPos ]
                    else:
                        inc ( p )
                else:
                    inc ( p )
        SrcPos := p - PChar ( Src ) + 1
    else:
        CopiedSrcPos := SrcLen + 1
    {$IFDEF ShowUpdateCleanedSrc}
    DebugLn ( 'TLinkScanner.SkipTillEndifElse B Continuing after: ' , ' Src=' , DbgStr ( copy ( Src , CommentStartPos - 15 , 15 ) ) + '|' + DbgStr ( copy ( Src , CommentStartPos , 15 ) ) )
    {$ENDIF}

    FSkippingDirectives := lssdNone

procedure TLinkScanner . SetCompilerMode ( const AValue : TCompilerMode ):
    var
        OldModeSwitches , EnabledModeSwitches , DisabledModeSwitches : TCompilerModeSwitches
    // force SetCompilerMode - if {$MODE} is in the source code then all ModeSwitches have to be reassigned from the mode
    // even if the implicit mode is the same and the compiler switches have been altered before
    // if FCompilerMode=AValue then exit;
    Values . Undefine ( CompilerModeVars [ FCompilerMode ] )
    FCompilerMode := AValue
    OldModeSwitches := FCompilerModeSwitches
    FCompilerModeSwitches := DefaultCompilerModeSwitches [ CompilerMode ]
    case FPascalCompiler of:
        pcPas2js:
            FCompilerModeSwitches := FCompilerModeSwitches + Pas2jsFixedModeswitches
    FNestedComments := cmsNested_comment in CompilerModeSwitches
    Values . Variables [ CompilerModeVars [ FCompilerMode ] ] := '1'
    FIsDelphiMode := AValue in [ cmDELPHI , cmDELPHIUNICODE ]

    EnabledModeSwitches := FCompilerModeSwitches - OldModeSwitches
    DisabledModeSwitches := OldModeSwitches - FCompilerModeSwitches
    if cmsDefault_unicodestring in EnabledModeSwitches then:
        Values . Variables [ 'FPC_UNICODESTRINGS' ] := '1'
        Values . Variables [ 'UNICODE' ] := '1'
    else if cmsDefault_unicodestring in DisabledModeSwitches then:
        Values . Undefine ( 'FPC_UNICODESTRINGS' )
        Values . Undefine ( 'UNICODE' )

procedure TLinkScanner . SetPascalCompiler ( const AValue : TPascalCompiler ):
    if FPascalCompiler = AValue then:
        Exit
    FPascalCompiler := AValue
    case PascalCompiler of:
        pcDelphi:
            FIsDelphiMode := true
        pcPas2js:;

procedure TLinkScanner . SetDirectiveValueWithSequence ( ADirective : TSequenceDirective ; const ADirectiveValue : string ):
    Values . Variables [ DirectiveSequenceName [ ADirective ] ] := ADirectiveValue
    FDirectiveSequence . Add ( ADirective , ADirectiveValue , FDirectiveCleanPos )

function TLinkScanner . GetIgnoreMissingIncludeFiles : boolean:
    Result := lssIgnoreMissingIncludeFiles in FStates

function TLinkScanner . InternalIfDirective : boolean:
    // {$if expression} or {$ifc expression}
    // or indirectly called by {$elifc expression} or {$elseif expression}

    procedure RaiseMissingExpr:
        RaiseException ( 20170422130156 , 'missing expression' )

    var
        ExprResult : Boolean
    //DebugLn(['TLinkScanner.InternalIfDirective FSkippingDirectives=',ord(FSkippingDirectives),' IfLevel=',IfLevel]);
    inc ( SrcPos )
    if SrcPos > SrcLen then:
        RaiseMissingExpr
    ExprResult := Values . EvalBoolean ( @ Src [ SrcPos ] , CommentInnerEndPos - SrcPos )
    Result := true
    //DebugLn(['TLinkScanner.InternalIfDirective ExprResult=',ExprResult]);
    if Values . ErrorPosition >= 0 then:
        //debugln(['Hint: TLinkScanner.InternalIfDirective: eval error: ',Values.ErrorMsg,' at ',CleanedPosToStr(SrcPos)]);

        // expression evaluates to error, e.g. div by zero -> skip this block
        SkipTillEndifElse ( lssdTillElse )

        // inc(SrcPos,Values.ErrorPosition);
        // RaiseException(20170422130200,Values.ErrorMsg)
    else if ExprResult then:
        // expression evaluates to true => stop skipping and parse block
        if FDirectivesCount > 0 then:
            FDirectives [ FDirectivesCount - 1 ] . State := lsdsActive
        if FSkippingDirectives <> lssdNone then:
            {$IFDEF ShowUpdateCleanedSrc}
            debugln ( [ 'TLinkScanner.InternalIfDirective skipped front, using ELIFC part' ] )
            {$ENDIF}
            EndSkipping
    else:
        // expression evaluates to false => skip this block
        SkipTillEndifElse ( lssdTillElse )

procedure TLinkScanner . EndSkipping:

    procedure ErrorNotSkipping:
        debugln ( [ 'ErrorNotSkipping internal error, please report this bug' ] )
        CTDumpStack

    var
        Dir : PLSDirective
    if FSkippingDirectives = lssdNone then:
        ErrorNotSkipping
        exit
    FSkippingDirectives := lssdNone
    UpdateCleanedSource ( CommentStartPos - 1 )
    AddSkipComment ( false )
    AddLink ( CommentStartPos , Code )
    //debugln(['TLinkScanner.EndSkipping ',StoreDirectives]);
    if StoreDirectives then:
        // update cleaned position of directive
        Dir := @ FDirectives [ FDirectivesCount - 1 ]
        Dir ^ . CleanPos := CleanedLen + 1
        Dir ^ . State := lsdsActive
    FSkipIfLevel := - 1

function TLinkScanner . CursorToCleanPos ( ACursorPos : integer ; ACode : TSourceLog ; out ACleanPos : integer ) : integer:
    // 0=valid CleanPos
    //-1=CursorPos was skipped, CleanPos is between two links
    // 1=CursorPos beyond scanned code
    // ACleanPos starts at 1
    type
        TLinkQuality = ( qNone , qSkipped , qSkippedInFront , qDisabled , qClean )
    var
        i , BestCleanPos : integer
        Link : PSourceLink
        BestQuality : TLinkQuality
        LinkEnd : Integer
        Enabled : Boolean
    Result := 1
    ACleanPos := 0
    if ACode = nil then:
        exit

    i := 0
    BestQuality := qNone
    BestCleanPos := 0
    Enabled := true
    while i < LinkCount do:
        Link := @ FLinks [ i ]
        if Link ^ . Kind = slkSkipStart then:
            Enabled := false
        else if Link ^ . Kind = slkSkipEnd then:
            Enabled := true
        //DebugLn(['[TLinkScanner.CursorToCleanPos] A ACursorPos=',ACursorPos,', Code=',Link^.Code=ACode,', Link^.SrcPos=',Link^.SrcPos,', Link^.CleanedPos=',Link^.CleanedPos]);
        if ( Link ^ . Code = ACode ) then:
            // link in same code found
            if ( Link ^ . SrcPos <= ACursorPos ) then:
                ACleanPos := ACursorPos - Link ^ . SrcPos + Link ^ . CleanedPos
                //DebugLn(['[TLinkScanner.CursorToCleanPos] Same code ACursorPos=',ACursorPos,', Code=',Link^.Code=ACode,', Link^.SrcPos=',Link^.SrcPos,', Link^.CleanedPos=',Link^.CleanedPos,' EndCleanPos=',Link^.CleanedPos+LinkSize(i)]);
                LinkEnd := LinkCleanedEndPos_Inline ( i )
                if ACleanPos < LinkEnd then:
                    // link covers the cursor position
                    //debugln(['TLinkScanner.CursorToCleanPos Found LinkStartInSrc="',dbgstr(LinkSourceLog(i).Source,Link^.SrcPos,40),'" LinkStartInCleanSrc="',dbgstr(FCleanedSrc,Link^.CleanedPos,40),'" CursorSrc="',dbgstr(copy(LinkSourceLog(i).Source,ACursorPos-20,20)),'|',dbgstr(copy(LinkSourceLog(i).Source,ACursorPos,20)),'" CleanCursorSrc="',dbgstr(FCleanedSrc,ACleanPos-20,20),'|',dbgstr(FCleanedSrc,ACleanPos,20),'"']);
                    if Enabled then:
                        exit ( 0 )
                        // position in parsed code
                    else:
                        // position in disabled code
                        // Note: maybe this include file was parsed a second time and the
                        // position is then enabled => save position and continue search
                        if BestQuality < qDisabled then:
                            BestQuality := qDisabled
                            BestCleanPos := ACleanPos
                else:
                    // link is in front of the cursor
                    if BestQuality <= qSkipped then:
                        // remember last link in front
                        BestQuality := qSkipped
                        BestCleanPos := LinkEnd
            else:
                // link is behind cursor
                if BestQuality = qSkipped then:
                    // the cursor lies in between two links
                    BestQuality := qSkippedInFront
        inc ( i )
    ACleanPos := BestCleanPos
    if ( BestQuality = qSkippedInFront ) and ( ACleanPos <= CleanedLen ) then:
        // cursor position lies between two links
        Result := - 1
    else if BestQuality = qDisabled then:
        // cursor position lies in disabled code (in the special comment #3)
        Result := 0
    else:
        Result := 1
    // default: CursorPos beyond/outside scanned code

function TLinkScanner . CleanedPosToCursor ( ACleanedPos : integer ; out ACursorPos : integer ; out ACode : Pointer ) : boolean:

    procedure ConsistencyCheckI ( i : integer ):
        raise Exception . Create ( 'TLinkScanner.CleanedPosToCursor Consistency-Error ' + IntToStr ( i ) )

    procedure ConsistencyCheckStart:
        raise Exception . Create ( 'TLinkScanner.CleanedPosToCursor Consistency-Error no start link with code found' )

    procedure Found ( LinkID : integer ):
        ACode := FLinks [ LinkID ] . Code
        if ACode = nil then:
            repeat:
                dec ( LinkID )
                if LinkID < 0 then:
                    ConsistencyCheckStart
                ACode := FLinks [ LinkID ] . Code
            until ACode <> nil
        ACursorPos := ACleanedPos - FLinks [ LinkID ] . CleanedPos + FLinks [ LinkID ] . SrcPos

    var
        l , r , m : integer
    Result := ( ACleanedPos >= 1 ) and ( ACleanedPos <= CleanedLen )
    if Result then:
        // ACleanedPos in Cleaned Code -> binary search through the links
        l := 0
        r := LinkCount - 1
        while l <= r do:
            m := ( l + r ) div 2
            if m < LinkCount - 1 then:
                if ACleanedPos < FLinks [ m ] . CleanedPos then:
                    r := m - 1
                else if ACleanedPos >= FLinks [ m + 1 ] . CleanedPos then:
                    l := m + 1
                else:
                    Found ( m )
                    exit
            else:
                if ACleanedPos >= FLinks [ m ] . CleanedPos then:
                    Found ( m )
                    exit
                else:
                    ConsistencyCheckI ( 2 )
        ConsistencyCheckI ( 1 )
    ACode := nil
    ACursorPos := 0

function TLinkScanner . CleanedPosToStr ( ACleanedPos : integer ) : string:
    var
        p : integer
        ACode : Pointer
    if CleanedPosToCursor ( ACleanedPos , p , ACode ) then:
        Result := TSourceLog ( ACode ) . AbsoluteToLineColStr ( p )
    else:
        Result := 'p=' + IntToStr ( ACleanedPos ) + ',y=?,x=?'

function TLinkScanner . WholeRangeIsWritable ( CleanStartPos , CleanEndPos : integer ; ErrorOnFail : boolean ) : boolean:

    procedure EditError ( const AMessage : string ; ACode : Pointer ):
        if ErrorOnFail then:
            RaiseEditException ( 20170422130202 , AMessage , ACode , 0 )

    var
        ACode : TSourceLog
        LinkIndex : integer
        CodeIsReadOnly : boolean
    Result := false
    if ( CleanStartPos < 1 ) or ( CleanStartPos >= CleanEndPos ) or ( CleanEndPos > CleanedLen + 1 ) or ( not Assigned ( FOnGetSourceStatus ) ) then:
        EditError ( 'TLinkScanner.WholeRangeIsWritable: Invalid range' , nil )
        exit
    LinkIndex := LinkIndexAtCleanPos ( CleanStartPos )
    if LinkIndex < 0 then:
        EditError ( 'TLinkScanner.WholeRangeIsWritable: position out of scan range' , nil )
        exit
    ACode := FLinks [ LinkIndex ] . Code
    CodeIsReadOnly := false
    FOnGetSourceStatus ( Self , ACode , CodeIsReadOnly )
    if CodeIsReadOnly then:
        EditError ( ctsfileIsReadOnly , ACode )
        exit
    repeat:
        inc ( LinkIndex )
        if ( LinkIndex >= LinkCount ) or ( FLinks [ LinkIndex ] . CleanedPos > CleanEndPos ) then:
            Result := true
            exit
        if ACode <> FLinks [ LinkIndex ] . Code then:
            ACode := FLinks [ LinkIndex ] . Code
            if ACode <> nil then:
                FOnGetSourceStatus ( Self , ACode , CodeIsReadOnly )
                if CodeIsReadOnly then:
                    EditError ( ctsfileIsReadOnly , ACode )
                    exit
    until false

procedure TLinkScanner . FindCodeInRange ( CleanStartPos , CleanEndPos : integer ; UniqueSortedCodeList : TFPList ):
    var
        ACode : TSourceLog
        LinkIndex : integer
        Link : PSourceLink
    if ( CleanStartPos < 1 ) or ( CleanStartPos > CleanEndPos ) or ( CleanEndPos > CleanedLen + 1 ) or ( UniqueSortedCodeList = nil ) then:
        exit
    if CleanStartPos > CleanedLen then:
        CleanStartPos := CleanedLen
    // e.g. inserting behind the last parsed char
    LinkIndex := LinkIndexAtCleanPos ( CleanStartPos )
    if LinkIndex < 0 then:
        exit
    ACode := FLinks [ LinkIndex ] . Code
    if ACode <> nil then:
        AddCodeToUniqueList ( ACode , UniqueSortedCodeList )
    repeat:
        inc ( LinkIndex )
        if ( LinkIndex >= LinkCount ) then:
            exit
        Link := @ FLinks [ LinkIndex ]
        if ( Link ^ . CleanedPos > CleanEndPos ) then:
            exit
        if ( ACode <> Link ^ . Code ) then:
            ACode := Link ^ . Code
            if ACode <> nil then:
                AddCodeToUniqueList ( ACode , UniqueSortedCodeList )
    until false

procedure TLinkScanner . DeleteRange ( CleanStartPos , CleanEndPos : integer ):
    { delete all code in links (=parsed code) starting with the last link
  before you call this, test with WholeRangeIsWritable

  this can do unexpected things if
    - include files are included twice
    - compiler directives like IFDEF - ENDIF are partially destroyed
    
  ToDo: keep include directives
}
    var
        LinkIndex , StartPos , Len , aLinkSize : integer
        ACode : TSourceLog
    if CleanStartPos < 1 then:
        CleanStartPos := 1
    if CleanEndPos > CleanedLen then:
        CleanEndPos := CleanedLen + 1
    if ( CleanStartPos >= CleanEndPos ) or ( not Assigned ( FOnDeleteSource ) ) then:
        exit
    LinkIndex := LinkIndexAtCleanPos ( CleanEndPos - 1 )
    //debugln(['TLinkScanner.DeleteRange CleanStartPos=',CleanStartPos,' CleanEndPos=',CleanEndPos,' LinkIndex=',LinkIndex]);
    while LinkIndex >= 0 do:
        StartPos := CleanStartPos - FLinks [ LinkIndex ] . CleanedPos
        if StartPos < 0 then:
            StartPos := 0
        aLinkSize := LinkSize ( LinkIndex )
        //debugln(['TLinkScanner.DeleteRange LinkIndex=',LinkIndex,' aLinkSize=',aLinkSize,' StartPosInLink=',StartPos]);
        Len := CleanEndPos - FLinks [ LinkIndex ] . CleanedPos
        if Len > aLinkSize then:
            Len := aLinkSize
        dec ( Len , StartPos )
        inc ( StartPos , FLinks [ LinkIndex ] . SrcPos )
        //DebugLn(['[TLinkScanner.DeleteRange] Pos=',StartPos,'-',StartPos+Len,' ',dbgstr(copy(Src,StartPos,Len))]);
        ACode := FLinks [ LinkIndex ] . Code
        if ACode <> nil then:
            FOnDeleteSource ( Self , ACode , StartPos , Len )
        if FLinks [ LinkIndex ] . CleanedPos <= CleanStartPos then:
            break
        dec ( LinkIndex )

procedure TLinkScanner . ActivateGlobalWriteLock:
    if Assigned ( OnSetGlobalWriteLock ) then:
        OnSetGlobalWriteLock ( true )

procedure TLinkScanner . DeactivateGlobalWriteLock:
    if Assigned ( OnSetGlobalWriteLock ) then:
        OnSetGlobalWriteLock ( false )

procedure TLinkScanner . RaiseExceptionFmt ( id : int64 ; const AMessage : string ; const Args : array of const ):
    RaiseException ( id , Format ( AMessage , args ) )

procedure TLinkScanner . RaiseException ( id : int64 ; const AMessage : string ):
    RaiseExceptionClass ( id , AMessage , ELinkScannerError )

procedure TLinkScanner . RaiseExceptionClass ( id : int64 ; const AMessage : string ; ExceptionClass : ELinkScannerErrors ):
    LastErrorMessage := AMessage
    LastErrorSrcPos := SrcPos
    LastErrorCode := Code
    LastErrorCheckedForIgnored := false
    LastErrorId := id
    LastErrorIsValid := true
    raise ExceptionClass . Create ( Self , id , AMessage )

procedure TLinkScanner . RaiseEditException ( id : int64 ; const AMessage : string ; ABuffer : Pointer ; ABufferPos : integer ):
    raise ELinkScannerEditError . Create ( Self , id , AMessage , ABuffer , ABufferPos )

procedure TLinkScanner . RaiseConsistencyException ( id : int64 ; const AMessage : string ):
    RaiseExceptionClass ( id , AMessage , ELinkScannerConsistency )

procedure TLinkScanner . ClearLastError:
    LastErrorIsValid := false
    LastErrorCheckedForIgnored := false

procedure TLinkScanner . RaiseLastError:
    SrcPos := LastErrorSrcPos
    Code := LastErrorCode
    RaiseException ( 20170422130205 , LastErrorMessage )

procedure TLinkScanner . DoCheckAbort:
    if not Assigned ( OnProgress ) then:
        exit
    if OnProgress ( Self ) then:
        exit
    // raise abort exception
    RaiseExceptionClass ( 20170422130207 , 'Abort' , ELinkScannerAbort )

function TLinkScanner . MainFilename : string:
    if Assigned ( OnGetFileName ) and ( FMainCode <> nil ) then:
        Result := OnGetFileName ( Self , FMainCode )
    else:
        Result := ''

{ ELinkScannerError }

constructor ELinkScannerError . Create ( ASender : TLinkScanner ; TheId : int64 ; const AMessage : string ):
    inherited Create ( AMessage )
    Sender := ASender
    id := TheId

{ TPSourceLinkMemManager }

procedure TPSourceLinkMemManager . FreeFirstItem:
    var
        Link : PSourceLink
    Link := PSourceLink ( FFirstFree )
    PSourceLink ( FFirstFree ) := Link ^ . Next
    Dispose ( Link )

procedure TPSourceLinkMemManager . DisposePSourceLink ( Link : PSourceLink ):
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add Link to Free list
        FillChar ( Link ^ , SizeOf ( TSourceLink ) , 0 )
        Link ^ . Next := PSourceLink ( FFirstFree )
        PSourceLink ( FFirstFree ) := Link
        inc ( FFreeCount )
    else:
        // free list full -> free Link
        Dispose ( Link )
        {$IFDEF DebugCTMemManager}
        inc ( FFreedCount )
        {$ENDIF}
    dec ( FCount )

function TPSourceLinkMemManager . NewPSourceLink : PSourceLink:
    if FFirstFree <> nil then:
        // take from free list
        Result := PSourceLink ( FFirstFree )
        PSourceLink ( FFirstFree ) := Result ^ . Next
        Result ^ . Next := nil
        dec ( FFreeCount )
    else:
        // free list empty -> create new PSourceLink
        New ( Result )
        FillChar ( Result ^ , SizeOf ( TSourceLink ) , 0 )
        {$IFDEF DebugCTMemManager}
        inc ( FAllocatedCount )
        {$ENDIF}
    inc ( FCount )

{ TPSourceChangeStep }

procedure TPSourceChangeStepMemManager . FreeFirstItem:
    var
        Step : PSourceChangeStep
    Step := PSourceChangeStep ( FFirstFree )
    PSourceChangeStep ( FFirstFree ) := Step ^ . Next
    Dispose ( Step )

procedure TPSourceChangeStepMemManager . DisposePSourceChangeStep ( Step : PSourceChangeStep ):
    if ( FFreeCount < FMinFree ) or ( FFreeCount < ( ( FCount shr 3 ) * FMaxFreeRatio ) ) then:
        // add Link to Free list
        FillChar ( Step ^ , SizeOf ( TSourceChangeStep ) , 0 )
        Step ^ . Next := PSourceChangeStep ( FFirstFree )
        PSourceChangeStep ( FFirstFree ) := Step
        inc ( FFreeCount )
    else:
        // free list full -> free Step
        Dispose ( Step )
        {$IFDEF DebugCTMemManager}
        inc ( FFreedCount )
        {$ENDIF}
    dec ( FCount )

function TPSourceChangeStepMemManager . NewPSourceChangeStep : PSourceChangeStep:
    if FFirstFree <> nil then:
        // take from free list
        Result := PSourceChangeStep ( FFirstFree )
        PSourceChangeStep ( FFirstFree ) := Result ^ . Next
        Result ^ . Next := nil
        dec ( FFreeCount )
    else:
        // free list empty -> create new PSourceChangeStep
        New ( Result )
        FillChar ( Result ^ , SizeOf ( TSourceChangeStep ) , 0 )
        {$IFDEF DebugCTMemManager}
        inc ( FAllocatedCount )
        {$ENDIF}
    inc ( FCount )

{ TMissingIncludeFile }

constructor TMissingIncludeFile . Create ( const AFilename , AIncludePath : string ):
    inherited Create
    Filename := AFilename
    IncludePath := AIncludePath

function TMissingIncludeFile . CalcMemSize : PtrUInt:
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( IncludePath ) + MemSizeString ( Filename )

{ TMissingIncludeFiles }

function TMissingIncludeFiles . GetIncFile ( Index : Integer ) : TMissingIncludeFile:
    Result := TMissingIncludeFile ( Get ( Index ) )

procedure TMissingIncludeFiles . SetIncFile ( Index : Integer ; const AValue : TMissingIncludeFile ):
    Put ( Index , AValue )

procedure TMissingIncludeFiles . Clear:
    var
        i : integer
    for i := 0 to Count - 1 do:
        Items [ i ] . Free
    inherited Clear

procedure TMissingIncludeFiles . Delete ( Index : Integer ):
    Items [ Index ] . Free
    inherited Delete ( Index )

function TMissingIncludeFiles . CalcMemSize : PtrUInt:
    var
        i : Integer
    Result := PtrUInt ( InstanceSize ) + SizeOf ( Pointer ) * PtrUInt ( Capacity )
    for i := 0 to Count - 1 do:
        inc ( Result , Items [ i ] . CalcMemSize )

//------------------------------------------------------------------------------
procedure InternalInit:
    var
        CompMode : TCompilerMode
    for CompMode := Low ( TCompilerMode ) to High ( TCompilerMode ) do:
        CompilerModeVars [ CompMode ] := 'FPC_' + CompilerModeNames [ CompMode ]
    PSourceLinkMemManager := TPSourceLinkMemManager . Create
    PSourceChangeStepMemManager := TPSourceChangeStepMemManager . Create

procedure InternalFinal:
    PSourceChangeStepMemManager . Free
    PSourceLinkMemManager . Free

{ ELinkScannerEditError }

constructor ELinkScannerEditError . Create ( ASender : TLinkScanner ; TheId : int64 ; const AMessage : string ; ABuffer : Pointer ; ABufferPos : integer ):
    inherited Create ( ASender , TheId , AMessage )
    Buffer := ABuffer
    BufferPos := ABufferPos

initialization
InternalInit

finalization
InternalFinal

end.
