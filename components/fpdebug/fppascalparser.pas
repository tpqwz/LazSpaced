{
 ---------------------------------------------------------------------------
 FpPascalParser.pas  -  Native Freepascal debugger - Parse pascal expressions
 ---------------------------------------------------------------------------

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
}
unit FpPascalParser

{$mode objfpc}
{$H+}
{$ModeSwitch advancedrecords}
{$IFDEF INLINE_OFF}
{$INLINE OFF}
{$ENDIF}
{$IF FPC_Fullversion=30202}
{$Optimization NOPEEPHOLE}
{$ENDIF}
{$TYPEDADDRESS on}
{$SafeFPUExceptions off}

interface

uses Classes , sysutils , math , fgl , DbgIntfBaseTypes , LazDebuggerIntfFloatTypes , LazDebuggerIntf , FpDbgInfo , FpdMemoryTools , FpErrorMessages , FpDbgDwarf , FpDbgClasses , FpDbgCommon , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazClasses

const
    MAX_ERR_EXPR_QUOTE_LEN = 200

type

    TFpPascalExpression = class
    TFpPascalExpressionPart = class
    TFpPascalExpressionPartContainer = class
    TFpPascalExpressionPartWithPrecedence = class
    TFpPascalExpressionPartBracket = class
    TFpPascalExpressionPartOperator = class
    TFpPascalExpressionPartIntrinsicBase = class
    TFpPascalExpressionPartOperatorArraySlice = class
    PFpPascalExpressionPartOperatorArraySlice = ^ TFpPascalExpressionPartOperatorArraySlice

    TFpPascalExpressionPartClass = class of TFpPascalExpressionPart
    TFpPascalExpressionPartBracketClass = class of TFpPascalExpressionPartBracket

    TSeparatorType = ( ppstComma )

    TFpIntrinsicFunc = ( ifErrorNotFound , ifChildClass , ifClassName , ifTry , ifTryN , ifObj , ifFlatten , ifFlattenPlaceholder , ifLength , ifRefCount , ifPos , ifSubStr , ifLower , ifUpper , ifOrd , ifRound , ifTrunc , ifSqrt , ifPi , ifLn , ifLog , ifSin , ifCos , ifTan )

    TFpPascalParserGetSymbolForIdentProc = function ( APart : TFpPascalExpressionPart ; AnIdent : String ) : TFpValue of object
    TFpPascalParserGetIntrinsicForIdentProc = function ( AnExpression : TFpPascalExpression ; AStart : PChar ; ALen : Integer ) : TFpPascalExpressionPartIntrinsicBase of object

    TFpPascalParserCallFunctionProc = function ( AnExpressionPart : TFpPascalExpressionPart ; AFunctionValue : TFpValue ; ASelfValue : TFpValue ; AParams : TFpValueListIntf ; out AResult : TFpValue ; var AnError : TFpError ) : boolean of object
    TFpPascalParserResolvePropertyProc = procedure ( APropValue , ASelfValue : TFpValue ; AParams : TFpValueListIntf ; out AnErr : TFpError ) of object

    { TFpPascalExpressionSharedData }

    // Data used while EVALUATING the expression result
    TFpPascalExpressionSharedData = class ( TRefCountedObject ):
        strict private
        FErrorKind : TLzDbgErrorKind
        FTextExpression : String
        FScope : TFpDbgSymbolScope
        FError : TFpError

        FAutoDeref : Boolean
        FFixPCharIndexAccess : Boolean
        FOnFunctionCall : TFpPascalParserCallFunctionProc
        FGlobalCache : TFpDbgDataCache

        function GetTextExpressionAddr : PChar; inline;
        function GetValid : Boolean
        protected
        FHasPCharIndexAccess : Boolean
        public
        constructor Create ( ATextExpression : String ; AScope : TFpDbgSymbolScope )
        destructor Destroy; override;
        function GetDbgSymbolForIdentifier ( {%H-} AnIdent : String ; AFindFlags : TFindExportedSymbolsFlags = [ ] ) : TFpValue
        function GetRegisterValue ( {%H-} AnIdent : String ) : TFpValue
        procedure ResolveProperty ( APropValue , ASelfValue : TFpValue ; AParams : TFpValueListIntf ; out AnErr : TFpError )

        procedure SetError ( AMsg : String ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        // deprecated;
        procedure SetError ( AnErrorCode : TFpErrorCode ; const AnNestedErr : TFpError = nil ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        procedure SetError ( AnErrorCode : TFpErrorCode ; AData : array of const ; const AnNestedErr : TFpError = nil ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        procedure SetError ( const AnErr : TFpError ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        procedure ClearError
        function PosFromPChar ( APChar : PChar ) : Integer

        property TextExpression : String read FTextExpression
        property TextExpressionAddr : PChar read GetTextExpressionAddr
        property Scope : TFpDbgSymbolScope read FScope
        property Error : TFpError read FError
        property ErrorKind : TLzDbgErrorKind read FErrorKind
        property Valid : Boolean read GetValid

        (* *** CONFIG *** *)
        property AutoDeref : Boolean read FAutoDeref write FAutoDeref
        property HasPCharIndexAccess : Boolean read FHasPCharIndexAccess
        // Set by GetResultValue
        property FixPCharIndexAccess : Boolean read FFixPCharIndexAccess write FFixPCharIndexAccess
        // handle pchar as string (adjust index)
        property OnFunctionCall : TFpPascalParserCallFunctionProc read FOnFunctionCall write FOnFunctionCall
        property GlobalCache : TFpDbgDataCache read FGlobalCache write FGlobalCache

    { TFpPascalExpression }

    TFpPascalExpression = class:
        strict private
        FSharedData : TFpPascalExpressionSharedData

        function GetAutoDeref : Boolean; inline;
        function GetFixPCharIndexAccess : Boolean; inline;
        function GetHasPCharIndexAccess : Boolean; inline;
        function GetGlobalCache : TFpDbgDataCache; inline;
        function GetOnFunctionCall : TFpPascalParserCallFunctionProc; inline;
        procedure SetAutoDeref ( AValue : Boolean ); inline;
        procedure SetFixPCharIndexAccess ( AValue : Boolean ); inline;
        procedure SetGlobalCache ( AValue : TFpDbgDataCache ); inline;
        procedure SetOnFunctionCall ( AValue : TFpPascalParserCallFunctionProc ); inline;
        function GetError : TFpError; inline;
        function GetValid : Boolean; inline;
        strict private
        FOnFindIntrinsc : TFpPascalParserGetIntrinsicForIdentProc
        FIntrinsicPrefix : TFpIntrinsicPrefix
        FExpressionPart : TFpPascalExpressionPart
        FPreviousArraySlice : TFpPascalExpressionPartOperatorArraySlice

        function GetErrorKind : TLzDbgErrorKind
        function GetResultValue : TFpValue

        function LookupIntrinsic ( AStart : PChar ; ALen : Integer ) : TFpPascalExpressionPart
        protected
        procedure SetError ( AnErrorCode : TFpErrorCode ; const AnNestedErr : TFpError = nil ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        procedure SetError ( AnErrorCode : TFpErrorCode ; AData : array of const ; const AnNestedErr : TFpError = nil ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        protected
        property ExpressionPart : TFpPascalExpressionPart read FExpressionPart
        public
        constructor Create ( ATextExpression : String ; AScope : TFpDbgSymbolScope ; ASkipParse : Boolean = False )
        destructor Destroy; override;
        procedure Parse
        function DebugDump ( AWithResults : Boolean = False ) : String
        procedure ResetEvaluation
        procedure ResolveProperty ( APropValue , ASelfValue : TFpValue ; AParams : TFpValueListIntf ; out AnErr : TFpError )
        //    property TextExpression: String read GetTextExpression;
        property Error : TFpError read GetError
        property ErrorKind : TLzDbgErrorKind read GetErrorKind
        property Valid : Boolean read GetValid

        // ResultValue
        // - May be a type, if expression is a type
        // - Only valid, as long as the expression is not destroyed
        property ResultValue : TFpValue read GetResultValue

        (* *** CONFIG *** *)
        // Parser-only
        property IntrinsicPrefix : TFpIntrinsicPrefix read FIntrinsicPrefix write FIntrinsicPrefix
        property OnFindIntrinsc : TFpPascalParserGetIntrinsicForIdentProc read FOnFindIntrinsc write FOnFindIntrinsc
        // Shared, available during evaluation
        property AutoDeref : Boolean read GetAutoDeref write SetAutoDeref
        property HasPCharIndexAccess : Boolean read GetHasPCharIndexAccess
        // Set by GetResultValue
        property FixPCharIndexAccess : Boolean read GetFixPCharIndexAccess write SetFixPCharIndexAccess
        // handle pchar as string (adjust index)
        property OnFunctionCall : TFpPascalParserCallFunctionProc read GetOnFunctionCall write SetOnFunctionCall
        property GlobalCache : TFpDbgDataCache read GetGlobalCache write SetGlobalCache

        property SharedData : TFpPascalExpressionSharedData read FSharedData

    TFindInParentsFlag = ( fipIncludeBracketFunction )
    TFindInParentsFlags = set of TFindInParentsFlag

    { TFpPascalExpressionPart }

    TFpPascalExpressionPart = class:
        private
        FExpressionData : TFpPascalExpressionSharedData
        FEndChar : PChar
        FParent : TFpPascalExpressionPartContainer
        FStartChar : PChar
        FResultValue : TFpValue
        FResultValDone : Boolean
        FIsCopy : Boolean
        function GetResultValue : TFpValue
        function GetSurroundingOpenBracket : TFpPascalExpressionPartBracket
        function GetTopParent : TFpPascalExpressionPart
        procedure SetEndChar ( AValue : PChar )
        procedure SetParent ( AValue : TFpPascalExpressionPartContainer ); virtual;
        procedure SetStartChar ( AValue : PChar )
        function CreateErrorWithPos ( AnErrorCode : TFpErrorCode ; AData : array of const ; APos : integer = - 1 ) : TFpError
        procedure SetErrorWithPos ( AnErrorCode : TFpErrorCode ; AData : array of const ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        protected
        // Self desc only
        function DebugText ( AIndent : String ; {%H-} AWithResults : Boolean ) : String; virtual;
        function DebugDump ( AIndent : String ; AWithResults : Boolean ) : String; virtual;
        protected
        FPrecedence : Integer
        procedure Init; virtual;
        procedure Assign ( ASourcePart : TFpPascalExpressionPart ); virtual;
        function FindCopiedInParents ( ASourcePart , AFindInSourcePart : TFpPascalExpressionPart ; AFindFlags : TFindInParentsFlags = [ ] ) : TFpPascalExpressionPart
        function DoGetIsTypeCast : Boolean; virtual; deprecated;
        function DoGetResultValue : TFpValue; virtual;
        procedure SetError ( AMsg : String = '' ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        // deprecated;
        procedure SetError ( APart : TFpPascalExpressionPart ; AMsg : String = '' ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        // deprecated;
        //procedure SetError(AnErrorCode: TFpErrorCode; const AnNestedErr: TFpError = nil);
        procedure SetError ( AnErrorCode : TFpErrorCode ; AData : array of const ; const AnNestedErr : TFpError = nil ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        procedure SetError ( AnError : TFpError ; AnErrKind : TLzDbgErrorKind = dekUnknown )
        procedure ResetEvaluation; virtual;
        procedure ResetEvaluationRecursive; virtual;
        procedure ResetEvaluationForAnchestors; virtual;
        Procedure ReplaceInParent ( AReplacement : TFpPascalExpressionPart )
        procedure DoHandleEndOfExpression; virtual;
        // called on index-Item in array[XXX]
        procedure DoParentIndexBraceClosed ( APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ); virtual;
        function IsValidNextPart ( APart : TFpPascalExpressionPart ) : Boolean; virtual;
        function IsValidAfterPart ( {%H-} APrevPart : TFpPascalExpressionPart ) : Boolean; virtual;
        // HasPrecedence: an operator with follows precedence rules: the last operand can be taken by the next operator
        function MaybeHandlePrevPart ( {%H-} APrevPart : TFpPascalExpressionPart ; var {%H-} AResult : TFpPascalExpressionPart ) : Boolean; virtual;
        function HasPrecedence : Boolean; virtual;
        function FindLeftSideOperandByPrecedence ( {%H-} AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart; virtual;
        // True
        function CanHaveOperatorAsNext : Boolean; virtual;
        // False
        function HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean; virtual;
        procedure GetFirstLastChar ( out AFirst , ALast : PChar ); virtual;
        public
        constructor Create ( AnExpressionData : TFpPascalExpressionSharedData ; AStartChar : PChar ; AnEndChar : PChar = nil )
        destructor Destroy; override;
        function CreateCopy ( ACopiedParent : TFpPascalExpressionPartContainer ) : TFpPascalExpressionPart
        procedure BeginNeedCopy; virtual;
        procedure EndNeedCopy; virtual;
        function HandleNextPart ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; virtual;
        // AcceptParamAsSeparator: called on the first Item in TFpPascalExpressionPartBracketArgumentList
        procedure HandleEndOfExpression; virtual;
        // HandleNewParameterInList: called on the first Item in TFpPascalExpressionPartBracketArgumentList
        function AcceptParamAsSeparator ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ; var AResult : TFpPascalExpressionPart ) : boolean; virtual;
        procedure HandleNewParameterInList ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ); virtual;
        procedure HandleEndOfParameterInList ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ); virtual;
        function GetText ( AMaxLen : Integer = 0 ) : String
        function GetPos : Integer
        // including children
        function GetFullText ( AMaxLen : Integer = 0 ) : String; virtual;
        function ReturnsVariant : boolean; virtual;
        // for brackets
        function IsClosed : boolean; virtual;
        property StartChar : PChar read FStartChar write SetStartChar
        property EndChar : PChar read FEndChar write SetEndChar
        property Parent : TFpPascalExpressionPartContainer read FParent write SetParent
        function FindInParents ( APart : TFpPascalExpressionPart ) : Boolean
        property TopParent : TFpPascalExpressionPart read GetTopParent
        // or self
        property Precedence : Integer read FPrecedence
        property SurroundingBracket : TFpPascalExpressionPartBracket read GetSurroundingOpenBracket
        // incl self
        property ResultValue : TFpValue read GetResultValue
        property ExpressionData : TFpPascalExpressionSharedData read FExpressionData

    { TFpPascalExpressionPartContainer }

    TFpPascalExpressionPartContainer = class ( TFpPascalExpressionPart ):
        private
        FList : TList
        function GetCount : Integer
        function GetItems ( AIndex : Integer ) : TFpPascalExpressionPart
        function GetLastItem : TFpPascalExpressionPart
        procedure SetItems ( AIndex : Integer ; AValue : TFpPascalExpressionPart )
        procedure SetLastItem ( AValue : TFpPascalExpressionPart )
        protected
        procedure Init; override;
        procedure Assign ( ASourcePart : TFpPascalExpressionPart ); override;
        procedure ResetEvaluationRecursive; override;
        procedure GetFirstLastChar ( out AFirst , ALast : PChar ); override;
        function DebugDump ( AIndent : String ; AWithResults : Boolean ) : String; override;
        public
        destructor Destroy; override;
        procedure BeginNeedCopy; override;
        procedure EndNeedCopy; override;
        // including children
        function GetFullText ( AMaxLen : Integer = 0 ) : String; override;
        function Add ( APart : TFpPascalExpressionPart ) : Integer
        function IndexOf ( APart : TFpPascalExpressionPart ) : Integer
        procedure Clear
        property Count : Integer read GetCount
        property Items [ AIndex : Integer ] : TFpPascalExpressionPart read GetItems write SetItems
        property LastItem : TFpPascalExpressionPart read GetLastItem write SetLastItem

    { TFpPascalExpressionPartIdentifier }

    TFpPascalExpressionPartIdentifier = class ( TFpPascalExpressionPartContainer ):
        private
        FOnGetSymbol : TFpPascalParserGetSymbolForIdentProc
        protected
        function DoGetIsTypeCast : Boolean; override;
        function DoGetResultValue : TFpValue; override;
        property OnGetSymbol : TFpPascalParserGetSymbolForIdentProc read FOnGetSymbol write FOnGetSymbol
        procedure Assign ( ASourcePart : TFpPascalExpressionPart ); override;
        procedure ResetEvaluation; override;

    { TFpPascalExpressionPartCpuRegister }

    TFpPascalExpressionPartCpuRegister = class ( TFpPascalExpressionPartContainer ):
        protected
        function DoGetResultValue : TFpValue; override;

    TFpPascalExpressionPartBracketArgumentList = class

    { TFpPascalExpressionPartIntrinsicBase }

    TFpPascalExpressionPartIntrinsicBase = class ( TFpPascalExpressionPartContainer ):
        protected
        function CheckArgumentCount ( AParams : TFpPascalExpressionPartBracketArgumentList ; ARequiredCount : Integer ; AMaxAccepted : Integer = - 1 ) : Boolean
        // GetArg; ANum is 1 based
        function GetArg ( AParams : TFpPascalExpressionPartBracketArgumentList ; ANum : Integer ; out AValue : TFpValue ; AnErr : String = '' ) : Boolean
        function DoGetResultValue : TFpValue; override;
        function DoGetResultValue ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue; virtual;

    { TFpPascalExpressionPartIntrinsic }

    TFpPascalExpressionPartIntrinsic = class ( TFpPascalExpressionPartIntrinsicBase ):
        private
        FIntrinsic : TFpIntrinsicFunc
        FChildClassCastType : TFpValue
        FFlattenCurrentVal , FFlattenCurrentValOrig : TFpValue
        FFlattenMemberName : String
        FFlattenMemberNotFound : boolean

        function DoGetMemberForFlattenExpr ( APart : TFpPascalExpressionPart ; AnIdent : String ) : TFpValue
        protected
        function DoTry ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoTryN ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoObj ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoOrd ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoLength ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoChildClass ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoClassName ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoFlatten ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoFlattenPlaceholder ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoRefCnt ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoPos ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoSubStr ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoLower ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoUpper ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoRound ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoTrunc ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoSqrt ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoPi ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoLn ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoLog ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoSin ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoCos ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue
        function DoTan ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue

        function DoGetResultValue : TFpValue; override;
        function DoGetResultValue ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue; override;
        procedure Assign ( ASourcePart : TFpPascalExpressionPart ); override;
        public
        constructor Create ( AnExpressionData : TFpPascalExpressionSharedData ; AStartChar : PChar ; AnEndChar : PChar ; AnIntrinsic : TFpIntrinsicFunc )
        destructor Destroy; override;
        function ReturnsVariant : boolean; override;
        function AcceptParamAsSeparator ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ; var AResult : TFpPascalExpressionPart ) : boolean; override;
        procedure HandleNewParameterInList ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ); override;
        procedure HandleEndOfParameterInList ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ); override;

    TFpPascalExpressionPartConstant = class ( TFpPascalExpressionPartContainer ):

    { TFpPascalExpressionPartConstantNumber }

    TFpPascalExpressionPartConstantNumber = class ( TFpPascalExpressionPartConstant ):
        protected
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartConstantNumberFloat }

    TFpPascalExpressionPartConstantNumberFloat = class ( TFpPascalExpressionPartConstantNumber ):
        protected
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartConstantText }

    TFpPascalExpressionPartConstantText = class ( TFpPascalExpressionPartConstant ):
        protected
        FValue : String
        function DoGetResultValue : TFpValue; override;
        procedure Assign ( ASourcePart : TFpPascalExpressionPart ); override;

    { TFpPascalExpressionPartWithPrecedence }

    TFpPascalExpressionPartWithPrecedence = class ( TFpPascalExpressionPartContainer ):
        protected
        function HasPrecedence : Boolean; override;

    { TFpPascalExpressionPartBracket }

    // some, but not all bracket expr have precedence
    TFpPascalExpressionPartBracket = class ( TFpPascalExpressionPartWithPrecedence ):
        private
        FIsClosed : boolean
        FIsClosing : boolean
        FIsSeparatorChecking : boolean
        FAfterComma : Integer
        FFullEndChar : PChar
        function GetAfterComma : Boolean
        protected
        procedure Init; override;
        function HasPrecedence : Boolean; override;
        procedure DoHandleEndOfExpression; override;
        function CanHaveOperatorAsNext : Boolean; override;
        function HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; virtual;
        procedure SetAfterCommaFlag
        property AfterComma : Boolean read GetAfterComma
        procedure GetFirstLastChar ( out AFirst , ALast : PChar ); override;
        procedure CheckBeforeSeparator ( APart : TFpPascalExpressionPart )
        procedure Assign ( ASourcePart : TFpPascalExpressionPart ); override;
        public
        procedure CloseBracket ( ALastAddedPart : TFpPascalExpressionPart ; APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar = nil ); virtual;
        function HandleNextPart ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; override;
        procedure HandleEndOfExpression; override;
        function IsClosed : boolean; override;

    { TFpPascalExpressionPartRoundBracket }

    TFpPascalExpressionPartRoundBracket = class ( TFpPascalExpressionPartBracket ):
        protected

    { TFpPascalExpressionPartBracketSubExpression }

    TFpPascalExpressionPartBracketSubExpression = class ( TFpPascalExpressionPartRoundBracket ):
        protected
        function HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; override;
        function DoGetResultValue : TFpValue; override;
        function HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean; override;
        public
        procedure CloseBracket ( ALastAddedPart : TFpPascalExpressionPart ; APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar = nil ); override;

    { TFpPascalExpressionPartBracketArgumentList }

    // function arguments or type cast // this acts a operator: first element is the function/type
    TFpPascalExpressionPartBracketArgumentList = class ( TFpPascalExpressionPartRoundBracket ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;
        function DoGetIsTypeCast : Boolean; override;
        function IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean; override;
        function HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; override;
        function MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean; override;
        function HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean; override;
        public
        procedure CloseBracket ( ALastAddedPart : TFpPascalExpressionPart ; APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar = nil ); override;
        function ReturnsVariant : boolean; override;
        function IntrinsicType : TFpIntrinsicFunc

    { TFpPascalExpressionPartSquareBracket }

    TFpPascalExpressionPartSquareBracket = class ( TFpPascalExpressionPartBracket ):

    { TFpPascalExpressionPartBracketSet }

    // a in [x, y, z]
    TFpPascalExpressionPartBracketSet = class ( TFpPascalExpressionPartSquareBracket ):
        protected
        function DoGetResultValue : TFpValue; override;
        function HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; override;
        function HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean; override;

    { TFpPascalExpressionPartBracketIndex }

    // array[1]
    TFpPascalExpressionPartBracketIndex = class ( TFpPascalExpressionPartSquareBracket , TFpValueListIntf ):
        protected
        FUsedByFirstChild : boolean
        function GetValueItems ( AnIndex : Integer ) : TFpValue
        function GetValueCount : integer
        function TFpValueListIntf . GetItems = GetValueItems
        function TFpValueListIntf . Count = GetValueCount
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;
        function IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean; override;
        function HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; override;
        function MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean; override;
        procedure DoHandleEndOfExpression; override;
        function HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean; override;
        public
        procedure CloseBracket ( ALastAddedPart : TFpPascalExpressionPart ; APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar = nil ); override;
        function ReturnsVariant : boolean; override;

    { TFpPascalExpressionPartOperator }

    TFpPascalExpressionPartOperator = class ( TFpPascalExpressionPartWithPrecedence ):
        protected
        function DebugText ( AIndent : String ; AWithResults : Boolean ) : String; override;
        function CanHaveOperatorAsNext : Boolean; override;
        function FindLeftSideOperandByPrecedence ( AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart; override;
        function HasAllOperands : Boolean; virtual; abstract;
        function MaybeAddLeftOperand ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean
        procedure DoHandleEndOfExpression; override;
        function HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean; override;
        public
        function HandleNextPart ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; override;

    { TFpPascalExpressionPartUnaryOperator }

    TFpPascalExpressionPartUnaryOperator = class ( TFpPascalExpressionPartOperator ):
        protected
        function HasAllOperands : Boolean; override;
        public

    { TFpPascalExpressionPartBinaryOperator }

    TFpPascalExpressionPartBinaryOperator = class ( TFpPascalExpressionPartOperator ):
        protected
        function HasAllOperands : Boolean; override;
        function IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean; override;
        function IsValidAfterPartWithPrecedence ( APrevPart : TFpPascalExpressionPart ) : Boolean; virtual;
        public
        function HandleNextPart ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart; override;
        function MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean; override;

    { TFpPascalExpressionPartOperatorAddressOf }

    // @
    TFpPascalExpressionPartOperatorAddressOf = class ( TFpPascalExpressionPartUnaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorMakeRef }

    // ^TTYpe
    TFpPascalExpressionPartOperatorMakeRef = class ( TFpPascalExpressionPartUnaryOperator ):
        protected
        procedure Init; override;
        function IsValidNextPart ( APart : TFpPascalExpressionPart ) : Boolean; override;
        function DoGetResultValue : TFpValue; override;
        function DoGetIsTypeCast : Boolean; override;

    { TFpPascalExpressionPartOperatorDeRef }

    // ptrval^
    TFpPascalExpressionPartOperatorDeRef = class ( TFpPascalExpressionPartUnaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;
        function MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean; override;
        // IsValidAfterPart: same as binary op
        function FindLeftSideOperandByPrecedence ( {%H-} AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart; override;
        function IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean; override;

    { TFpPascalExpressionPartOperatorUnaryPlusMinus }

    // + -
    // Unary + -
    TFpPascalExpressionPartOperatorUnaryPlusMinus = class ( TFpPascalExpressionPartUnaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorQuestionMark }

    // ? :
    TFpPascalExpressionPartOperatorQuestionMark = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;
        function FindLeftSideOperandByPrecedence ( AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart; override;
        function IsValidAfterPartWithPrecedence ( APrevPart : TFpPascalExpressionPart ) : Boolean; override;
        procedure DoHandleEndOfExpression; override;
        public
        function ReturnsVariant : boolean; override;
        function IsClosed : boolean; override;

    { TFpPascalExpressionPartOperatorColon }

    // ? :
    TFpPascalExpressionPartOperatorColon = class ( TFpPascalExpressionPartBinaryOperator ):
        private
        FIsClosed : boolean
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;
        function FindLeftSideOperandByPrecedence ( AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart; override;
        function IsValidAfterPartWithPrecedence ( APrevPart : TFpPascalExpressionPart ) : Boolean; override;
        procedure DoHandleEndOfExpression; override;
        public
        function IsClosed : boolean; override;

    { TFpPascalExpressionPartOperatorPlusMinus }

    // + -
    // Binary + -
    TFpPascalExpressionPartOperatorPlusMinus = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorMulDiv }

    // * /
    TFpPascalExpressionPartOperatorMulDiv = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorUnaryNot }

    // not
    TFpPascalExpressionPartOperatorUnaryNot = class ( TFpPascalExpressionPartUnaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorAnd }

    // AND
    TFpPascalExpressionPartOperatorAnd = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorBitShift }

    // shr shl << >>
    TFpPascalExpressionPartOperatorBitShift = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function CheckOperators ( out AVal , AShift : QWord ) : boolean

    { TFpPascalExpressionPartOperatorShr }

    // shr >>
    TFpPascalExpressionPartOperatorShr = class ( TFpPascalExpressionPartOperatorBitShift ):
        protected
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorShl }

    // shl <<
    TFpPascalExpressionPartOperatorShl = class ( TFpPascalExpressionPartOperatorBitShift ):
        protected
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorOr }

    // OR XOR
    TFpPascalExpressionPartOperatorOr = class ( TFpPascalExpressionPartBinaryOperator ):
        public
        type
            TOpOrType = ( ootOr , ootXor )
        protected
        FOp : TOpOrType
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;
        procedure Assign ( ASourcePart : TFpPascalExpressionPart ); override;
        public
        constructor Create ( AnExpressionData : TFpPascalExpressionSharedData ; AnOp : TOpOrType ; AStartChar : PChar ; AnEndChar : PChar = nil )

    { TFpPascalExpressionPartOperatorCompare }

    // = < > <> ><
    TFpPascalExpressionPartOperatorCompare = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorMemberOf }

    // struct.member
    TFpPascalExpressionPartOperatorMemberOf = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function IsValidNextPart ( APart : TFpPascalExpressionPart ) : Boolean; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorMemberIn }

    // enum in set
    TFpPascalExpressionPartOperatorMemberIn = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;

    { TFpPascalExpressionPartOperatorArraySliceController }

    TFpPascalExpressionPartOperatorArraySliceController = class ( TFpPascalExpressionPartBracketSubExpression ):
        private
        FDisableSlice : boolean
        FSlicePart : TFpPascalExpressionPartOperatorArraySlice
        FInResetEvaluationForIndex : Boolean
        FHasVariantPart : Boolean
        FCheckedForVariantPart : Boolean
        FNeedCopy : integer
        function GetCanDisableSlice : boolean
        protected
        function DoGetResultValue : TFpValue; override;
        function InternalDoGetResultValue ( ANeedCopy : boolean ) : TFpValue
        procedure DoParentIndexBraceClosed ( APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ); override;
        procedure ResetEvaluation; override;
        procedure ResetEvaluationForIndex
        procedure ResetEvaluationForAnchestors; override;
        public
        constructor Create ( AnExpressionData : TFpPascalExpressionSharedData ; ASlicePart : TFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar = nil )
        procedure BeginNeedCopy; override;
        procedure EndNeedCopy; override;
        function GetFullText ( AMaxLen : Integer = 0 ) : String; override;
        function DebugText ( AIndent : String ; AWithResults : Boolean ) : String; override;
        property SlicePart : TFpPascalExpressionPartOperatorArraySlice read FSlicePart
        property DisableSlice : boolean read FDisableSlice write FDisableSlice
        property CanDisableSlice : boolean read GetCanDisableSlice

    { TFpPascalExpressionPartOperatorArraySlice }

    // enum in set
    TFpPascalExpressionPartOperatorArraySlice = class ( TFpPascalExpressionPartBinaryOperator ):
        private
        FCurrentIndex : Int64
        FController : TFpPascalExpressionPartOperatorArraySliceController
        FPreviousArraySlice : TFpPascalExpressionPartOperatorArraySlice
        FHasUpperLimit : Boolean
        FUpperLimit : Integer
        protected
        FTouched : boolean
        procedure Init; override;
        procedure DoParentIndexBraceClosed ( APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ); override;
        function DoGetResultValue : TFpValue; override;
        function StartValue : Int64
        function EndValue : Int64
        procedure CheckForVariantExpressionParts
        procedure Assign ( ASourcePart : TFpPascalExpressionPart ); override;
        public
        destructor Destroy; override;
        function IsClosed : boolean; override;
        function AddController ( ACurPart : TFpPascalExpressionPart ) : TFpPascalExpressionPart
        function AddControllerRecursive ( ACurPart : TFpPascalExpressionPart ) : TFpPascalExpressionPart
        property Controller : TFpPascalExpressionPartOperatorArraySliceController read FController

    { TFpPasParserValueSlicedArrayIndex }

    TFpPasParserValueSlicedArrayIndex = class ( TFpSymbol ):
        private
        FLowBound : Int64
        public
        function GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean; override;

    { TFpPasParserValue }

    TFpPasParserValue = class ( TFpValue ):
        private
        FContext : TFpDbgSimpleLocationContext
        // Pos and Text from expressionpart / used in errors
        FExprPos : Integer
        FExprText : String
        protected
        function DebugText ( AIndent : String ) : String; virtual;
        function CreateErrorWithPos ( AnErrorCode : TFpErrorCode ; AData : array of const ) : TFpError
        public
        constructor Create ( AnExpressionPart : TFpPascalExpressionPart )
        constructor Create ( AContext : TFpDbgSimpleLocationContext ; AnExprPos : Integer ; AnExprText : String )
        property Context : TFpDbgSimpleLocationContext read FContext

    { TFpPasParserValueSlicedArray }

    TFpPasParserValueSlicedArray = class ( TFpPasParserValue ):
        private
        FLowBoundIndex : TFpPasParserValueSlicedArrayIndex
        FArraySlice : TFpPascalExpressionPartOperatorArraySliceController
        FOwnsController : Boolean
        FExpressionPartInValue : TFpPascalExpressionPart
        protected
        //function DebugText(AIndent: String): String; override;
        function SlicePart : TFpPascalExpressionPartOperatorArraySlice; inline;
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetTypeInfo : TFpSymbol; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        function GetMemberCount : Integer; override;
        function GetIndexType ( AIndex : Integer ) : TFpSymbol; override;
        function GetIndexTypeCount : Integer; override;
        function GetOrdLowBound : Int64; override;
        public
        constructor Create ( ASlice : TFpPascalExpressionPartOperatorArraySliceController ; AnOwnsController : boolean = False )
        destructor Destroy; override;
        function SliceBracketStartOffs : integer
        function SliceBracketLength : integer

implementation

var
    DBG_WARNINGS : PLazLoggerLogGroup

const
    // 1 highest
    PRECEDENCE_MEMBER_OF = 1
    // foo.bar
    PRECEDENCE_MAKE_REF = 1
    // ^TFoo
    PRECEDENCE_ARG_LIST = 2
    // foo() / TFoo()
    PRECEDENCE_ARRAY_IDX = 2
    // foo[1]
    PRECEDENCE_DEREF = 5
    // a^    // Precedence acts only to the left side
    PRECEDENCE_ADRESS_OF = 6
    // @a
    //PRECEDENCE_POWER      = 10;        // ** (power) must be stronger than unary -
    PRECEDENCE_UNARY_SIGN = 11
    // -a
    PRECEDENCE_UNARY_NOT = 11
    // NOT a
    PRECEDENCE_MUL_DIV = 12
    // a * b
    PRECEDENCE_AND = 12
    // a AND b
    PRECEDENCE_BIT_SHIFT = 12
    // << >> shr shr
    PRECEDENCE_PLUS_MINUS = 13
    // a + b
    PRECEDENCE_OR = 13
    // a OR b  // XOR
    PRECEDENCE_IN = 19
    // enum IN set // officially the same as PRECEDENCE_COMPARE
    PRECEDENCE_COMPARE = 20
    // a <> b // a=b
    PRECEDENCE_QUEST_COLON = 27
    // ? :
    PRECEDENCE_ARRAY_SLICE = 30
    // array[5..9] // array slice
    PRECEDENCE_SEPARATOR_COLON = MaxInt
    // : used as separator in intrinsics // Operator used to hold both sides

type

    { TFpPascalExpressionPartListForwarder }

    TFpPascalExpressionPartListForwarder = class ( TObject , TFpValueListIntf ):
        private
        FExpressionPart : TFpPascalExpressionPartContainer
        FListOffset , FCount : Integer
        protected
        function GetItems ( AIndex : Integer ) : TFpValue
        public
        constructor Create ( AnExpressionPart : TFpPascalExpressionPartContainer ; AListOffset , ACount : Integer )
        function Count : Integer

    {%region  DebugSymbol }

    { TPasParserSymbolPointer
    used by TFpPasParserValueMakeReftype.GetDbgSymbol
  }

    TPasParserSymbolPointer = class ( TFpSymbol ):
        private
        FPointerLevels : Integer
        FPointedTo : TFpSymbol
        FContext : TFpDbgSimpleLocationContext
        // Pos and Text from expressionpart / used in errors
        FExprPos : Integer
        FExprText : String
        protected
        // NameNeeded //  "^TPointedTo"
        procedure TypeInfoNeeded; override;
        function DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean; override;
        public
        constructor Create ( const APointedTo : TFpSymbol ; AContext : TFpDbgSimpleLocationContext ; AnExprPos : Integer ; AnExprText : String ; APointerLevels : Integer )
        constructor Create ( const APointedTo : TFpSymbol ; AnExpressionPart : TFpPascalExpressionPart ; APointerLevels : Integer )
        constructor Create ( const APointedTo : TFpSymbol ; AnExpressionPart : TFpPascalExpressionPart )
        destructor Destroy; override;
        function TypeCastValue ( AValue : TFpValue ) : TFpValue; override;

    { TPasParserSymbolArrayDeIndex }

    // 1 index level off
    TPasParserSymbolArrayDeIndex = class ( TFpSymbolForwarder ):
        private
        FArray : TFpSymbol
        protected
        //procedure ForwardToSymbolNeeded; override;
        function GetNestedSymbolCount : Integer; override;
        function GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol; override;
        public
        constructor Create ( const AnArray : TFpSymbol )
        destructor Destroy; override;

    {%endregion  DebugSymbol }

    {%region  DebugSymbolValue }

    { TFpPasParserValueCastToPointer
    used by TPasParserSymbolPointer.TypeCastValue (which is used by TFpPasParserValueMakeReftype.GetDbgSymbol)
  }

    TFpPasParserValueCastToPointer = class ( TFpPasParserValue ):
        private
        FValue : TFpValue
        FTypeSymbol : TFpSymbol
        protected
        function DebugText ( AIndent : String ) : String; override;
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetTypeInfo : TFpSymbol; override;
        function GetAsCardinal : QWord; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        function GetAddress : TFpDbgMemLocation; override;
        function GetDerefAddress : TFpDbgMemLocation; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        public
        constructor Create ( AValue : TFpValue ; ATypeInfo : TFpSymbol ; AContext : TFpDbgSimpleLocationContext ; AnExprPos : Integer ; AnExprText : String )
        destructor Destroy; override;

    { TFpPasParserValueMakeReftype }

    TFpPasParserValueMakeReftype = class ( TFpPasParserValue ):
        private
        FSourceTypeSymbol , FTypeSymbol : TFpSymbol
        FRefLevel : Integer
        protected
        function DebugText ( AIndent : String ) : String; override;
        protected
        // returns a TPasParserSymbolPointer
        function GetDbgSymbol : TFpSymbol; override;
        public
        constructor Create ( ATypeInfo : TFpSymbol ; AnExpressionPart : TFpPascalExpressionPart )
        destructor Destroy; override;
        procedure IncRefLevel
        function GetTypeCastedValue ( ADataVal : TFpValue ) : TFpValue; override;

    { TFpPasParserValueDerefPointer
    Used as address source in typecast
  }

    TFpPasParserValueDerefPointer = class ( TFpPasParserValue ):
        private
        FValue : TFpValue
        FAddressOffset : Int64
        // Add to address
        FCardinal : QWord
        // todo: TFpDbgMemLocation ?
        FCardinalRead : Boolean
        protected
        function DebugText ( AIndent : String ) : String; override;
        protected
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAddress : TFpDbgMemLocation; override;
        function DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean; override;
        // reads men
        function GetAsCardinal : QWord; override;
        // TODO: Cardinal? Why? // TODO: does not handle AOffset
        function GetTypeInfo : TFpSymbol; override;
        public
        constructor Create ( AValue : TFpValue ; AnExpressionPart : TFpPascalExpressionPart )
        constructor Create ( AValue : TFpValue ; AnExpressionPart : TFpPascalExpressionPart ; AOffset : Int64 )
        destructor Destroy; override;

    { TFpPasParserValueAddressOf }

    TFpPasParserValueAddressOf = class ( TFpPasParserValue ):
        private
        FValue : TFpValue
        FTypeInfo : TFpSymbol
        function GetPointedToValue : TFpValue
        protected
        function DebugText ( AIndent : String ) : String; override;
        protected
        function GetKind : TDbgSymbolKind; override;
        function GetFieldFlags : TFpValueFieldFlags; override;
        function GetAsInteger : Int64; override;
        function GetAsCardinal : QWord; override;
        function GetTypeInfo : TFpSymbol; override;
        function GetDerefAddress : TFpDbgMemLocation; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        function GetAsString : AnsiString; override;
        function GetAsWideString : WideString; override;
        public
        constructor Create ( AValue : TFpValue ; AnExpressionPart : TFpPascalExpressionPart )
        destructor Destroy; override;
        property PointedToValue : TFpValue read GetPointedToValue

    {%endregion  DebugSymbolValue }

    {%region  Intrinsic Flatten}

    { TFpValueFlatteArray }

    TFpValueFlatteArray = class ( TFpValueConstArray ):
        private
        FList : TRefCntObjList
        FFullEvaluated : boolean
        protected
        function GetOrdHighBound : Int64; override;
        public
        constructor Create ( ALowBound : Integer )
        destructor Destroy; override;
        function GetMember ( AIndex : Int64 ) : TFpValue; override;
        function GetMemberCount : Integer; override;
    PFpValueFlatteArray = ^ TFpValueFlatteArray

    TFpPascalExpressionFlattenFlag = ( iffShowNil , iffShowNoMember , iffShowRecurse , iffShowSeen , iffShowErrAny , iffDerefPtr , iffObj1 , iffObj2 , iffObj3 , iffObj4 )
    TFpPascalExpressionFlattenFlags = set of TFpPascalExpressionFlattenFlag

    { TFpPascalExpressionCacheFlattenKey }

    TFpPascalExpressionCacheFlattenKey = record:
        CtxThread , CtxStack : Integer
        Key : String
        Flags : TFpPascalExpressionFlattenFlags
        ExpandArrayDepth : integer

        class operator = ( a , b : TFpPascalExpressionCacheFlattenKey ) : boolean
        class operator < ( a , b : TFpPascalExpressionCacheFlattenKey ) : boolean
        class operator > ( a , b : TFpPascalExpressionCacheFlattenKey ) : boolean
    PFpPascalExpressionCacheFlattenKey = ^ TFpPascalExpressionCacheFlattenKey

    { TFpPascalExpressionCacheFlatten }

    TFpPascalExpressionCacheFlatten = class ( specialize TFPGMap < TFpPascalExpressionCacheFlattenKey , TFpValueFlatteArray > ):
        private
        function DoKeyPtrComp ( Key1 , Key2 : Pointer ) : Integer
        protected
        procedure Deref ( Item : Pointer ); override;
        public
        constructor Create
        function Add ( const AKey : TFpPascalExpressionCacheFlattenKey ; const AData : TFpValueFlatteArray ) : Integer; inline;
        function Replace ( const AKey : TFpPascalExpressionCacheFlattenKey ; const AData : TFpValueFlatteArray ) : Integer; inline;

    { TAddrSeenList }

    TAddrSeenList = class ( specialize TFPGMap < TFpDbgMemLocation , Integer > ):
        private
        function DoKeyPtrComp ( Key1 , Key2 : Pointer ) : Integer
        public
        constructor Create

    {%endregion  Intrinsic Flatten}

    {%region  Intrinsic Separator ":" }

    { TFpPascalExpressionPartOperatorColonAsSeparator }

    // + -
    TFpPascalExpressionPartOperatorColonAsSeparator = class ( TFpPascalExpressionPartBinaryOperator ):
        protected
        procedure Init; override;
        function DoGetResultValue : TFpValue; override;
        public
        function IsClosed : boolean; override;

    {%endregion  Intrinsic Separator ":" }

function DbgsResultValue ( AVal : TFpValue ; AIndent : String ) : String:
    if AVal is TFpPasParserValue then:
        Result := LineEnding + TFpPasParserValue ( AVal ) . DebugText ( AIndent )
    else if AVal <> nil then:
        Result := DbgSName ( AVal ) + ' DbsSym=' + DbgSName ( AVal . DbgSymbol ) + ' Type=' + DbgSName ( AVal . TypeInfo )
    else:
        Result := DbgSName ( AVal )

function DbgsSymbol ( AVal : TFpSymbol ; {%H-} AIndent : String ) : String:
    Result := DbgSName ( AVal )

function ValueToExprText ( AnValue : TFpValue ; AMaxLen : Integer = 0 ) : String:
    if AnValue is TFpPasParserValue then:
        Result := TFpPasParserValue ( AnValue ) . FExprText
    else if AnValue . DbgSymbol <> nil then:
        Result := AnValue . DbgSymbol . Name
    else:
        Result := '?'

procedure ForwardError ( ATarget , ASrc : TFpValue ); inline:
    if ( ATarget = nil ) or ( ASrc = nil ) then:
        exit
    if not IsError ( ATarget . LastError ) and IsError ( ASrc . LastError ) then:
        ATarget . SetLastError ( ASrc . LastError )

{ TFpPascalExpressionPartListForwarder }

function TFpPascalExpressionPartListForwarder . Count : Integer:
    Result := FCount

function TFpPascalExpressionPartListForwarder . GetItems ( AIndex : Integer ) : TFpValue:
    Result := FExpressionPart . Items [ AIndex + FListOffset ] . ResultValue

constructor TFpPascalExpressionPartListForwarder . Create ( AnExpressionPart : TFpPascalExpressionPartContainer ; AListOffset , ACount : Integer ):
    FExpressionPart := AnExpressionPart
    FListOffset := AListOffset
    FCount := ACount

function TFpPasParserValue . DebugText ( AIndent : String ) : String:
    Result := AIndent + DbgSName ( Self ) + ' DbsSym=' + DbgSName ( DbgSymbol ) + ' Type=' + DbgSName ( TypeInfo ) + LineEnding

function TFpPasParserValue . CreateErrorWithPos ( AnErrorCode : TFpErrorCode ; AData : array of const ) : TFpError:
    if FExprPos = 1 then:
        Result := CreateError ( AnErrorCode , AData , CreateError ( fpErrPasParser_AtStart , [ ] ) )
    else:
        Result := CreateError ( AnErrorCode , AData , CreateError ( fpErrPasParser_Position , [ FExprPos ] ) )

constructor TFpPasParserValue . Create ( AnExpressionPart : TFpPascalExpressionPart ):
    Create ( AnExpressionPart . ExpressionData . Scope . LocationContext , AnExpressionPart . GetPos , AnExpressionPart . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) )
    inherited Create

constructor TFpPasParserValue . Create ( AContext : TFpDbgSimpleLocationContext ; AnExprPos : Integer ; AnExprText : String ):
    FContext := AContext
    FExprPos := AnExprPos
    FExprText := AnExprText
    inherited Create

{ TPasParserSymbolValueCastToPointer }

function TFpPasParserValueCastToPointer . DebugText ( AIndent : String ) : String:
    Result := inherited DebugText ( AIndent ) + AIndent + '-Value= ' + DbgsResultValue ( FValue , AIndent + ' ' ) + LineEnding + AIndent + '-Symbol = ' + DbgsSymbol ( FTypeSymbol , AIndent + ' ' ) + LineEnding

function TFpPasParserValueCastToPointer . GetKind : TDbgSymbolKind:
    Result := skPointer

function TFpPasParserValueCastToPointer . GetFieldFlags : TFpValueFieldFlags:
    var
        t : TFpSymbol
        Size : TFpDbgValueSize
    if ( FValue . FieldFlags * [ svfAddress , svfOrdinal ] <> [ ] ) then:
        Result := [ svfOrdinal , svfCardinal , svfSizeOfPointer , svfDataAddress ]

        t := TypeInfo
        if ( t <> nil ) then:
            t := t . TypeInfo
        if ( t <> nil ) and ( t . Kind = skChar ) then:
            // pchar
            if not t . ReadSize ( nil , Size ) then:
                Size := ZeroSize
            case Size . Size of:
                1:
                    Result := Result + [ svfString ]
                2:
                    Result := Result + [ svfWideString ]
    else:
        Result := [ ]

function TFpPasParserValueCastToPointer . GetTypeInfo : TFpSymbol:
    Result := FTypeSymbol

function TFpPasParserValueCastToPointer . GetAsCardinal : QWord:
    var
        f : TFpValueFieldFlags
    Result := 0
    f := FValue . FieldFlags
    if svfOrdinal in f then:
        Result := FValue . AsCardinal
    else if svfAddress in f then:
        if not FContext . ReadUnsignedInt ( FValue . Address , SizeVal ( FContext . SizeOfAddress ) , Result ) then:
            Result := 0
            SetLastError ( FContext . LastMemError )
    else:
        if FValue is TFpPasParserValue then:
            SetLastError ( CreateErrorWithPos ( fpErrCannotCastToPointer_p , [ ValueToExprText ( FValue , MAX_ERR_EXPR_QUOTE_LEN ) ] ) )

function TFpPasParserValueCastToPointer . GetAsString : AnsiString:
    var
        t : TFpSymbol
        Size : TFpDbgValueSize
        a : TFpDbgMemLocation
    Result := ''
    if ( FValue = nil ) or ( Context . MemManager = nil ) then:
        exit

    t := TypeInfo
    if t <> nil then:
        t := t . TypeInfo
    if ( t = nil ) or ( t . Kind <> skChar ) then:
        exit

    a := GetDerefAddress
    if not IsReadableMem ( a ) then:
        exit

    // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
    if not t . ReadSize ( nil , Size ) then:
        exit

    if Size = 2 then:
        Result := GetAsWideString
    else if Size = 1 then:
        // pchar
        if not Context . MemManager . ReadPChar ( a , 0 , Result ) then:
            Result := ''
            SetLastError ( Context . LastMemError )
            exit
    else:
        Result := inherited GetAsString

function TFpPasParserValueCastToPointer . GetAsWideString : WideString:
    var
        t : TFpSymbol
        Size : TFpDbgValueSize
        a : TFpDbgMemLocation
    Result := ''
    if ( FValue = nil ) or ( Context . MemManager = nil ) then:
        exit

    t := TypeInfo
    if t <> nil then:
        t := t . TypeInfo
    if ( t = nil ) or ( t . Kind <> skChar ) then:
        exit

    a := GetDerefAddress
    if not IsReadableMem ( a ) then:
        exit

    // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
    if not t . ReadSize ( nil , Size ) then:
        exit

    if Size = 1 then:
        Result := GetAsString
    else if Size = 2 then:
        // pchar
        if not Context . MemManager . ReadPWChar ( a , 0 , Result ) then:
            Result := ''
            SetLastError ( Context . LastMemError )
            exit
    else:
        Result := inherited GetAsWideString

function TFpPasParserValueCastToPointer . GetAddress : TFpDbgMemLocation:
    Result := FValue . Address

function TFpPasParserValueCastToPointer . GetDerefAddress : TFpDbgMemLocation:
    Result := TargetLoc ( TDbgPtr ( AsCardinal ) )

function TFpPasParserValueCastToPointer . GetMember ( AIndex : Int64 ) : TFpValue:
    var
        ti : TFpSymbol
        addr : TFpDbgMemLocation
        Tmp : TFpValueConstAddress
        Size : TFpDbgValueSize
    Result := nil

    ti := FTypeSymbol . TypeInfo
    addr := DerefAddress
    if not IsTargetAddr ( addr ) then:
        SetLastError ( CreateErrorWithPos ( fpErrCannotDeref_p , [ ValueToExprText ( FValue , MAX_ERR_EXPR_QUOTE_LEN ) ] ) )
        exit
    {$PUSH}
    {$R-}
    {$Q-}
    // TODO: check overflow
    if ( ti <> nil ) and ( AIndex <> 0 ) then:
        // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
        // TODO: Size of member[0] ?
        if not ti . ReadSize ( nil , Size ) then:
            SetLastError ( CreateError ( fpErrAnyError , [ 'Can index element of unknown size' ] ) )
            exit
        AIndex := AIndex * SizeToFullBytes ( Size )
    addr . Address := addr . Address + AIndex
    {$POP}

    Tmp := TFpValueConstAddress . Create ( addr )
    if ti <> nil then:
        Result := ti . TypeCastValue ( Tmp )
        if Result is TFpValueDwarfBase then:
            TFpValueDwarfBase ( Result ) . Context := Context
        Tmp . ReleaseReference
    else:
        Result := Tmp

constructor TFpPasParserValueCastToPointer . Create ( AValue : TFpValue ; ATypeInfo : TFpSymbol ; AContext : TFpDbgSimpleLocationContext ; AnExprPos : Integer ; AnExprText : String ):
    inherited Create ( AContext , AnExprPos , AnExprText )
    FValue := AValue
    FValue . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FValue , 'TPasParserSymbolValueCastToPointer' ) {$ENDIF}
    FTypeSymbol := ATypeInfo
    FTypeSymbol . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FTypeSymbol , 'TPasParserSymbolValueCastToPointer' ) {$ENDIF}
    Assert ( ( FTypeSymbol = nil ) or ( FTypeSymbol . Kind = skPointer ) , 'TPasParserSymbolValueCastToPointer.Create' )

destructor TFpPasParserValueCastToPointer . Destroy:
    FValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FValue , 'TPasParserSymbolValueCastToPointer' ) {$ENDIF}
    FTypeSymbol . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FTypeSymbol , 'TPasParserSymbolValueCastToPointer' ) {$ENDIF}
    inherited Destroy

{ TPasParserSymbolValueMakeReftype }

function TFpPasParserValueMakeReftype . DebugText ( AIndent : String ) : String:
    Result := inherited DebugText ( AIndent ) + AIndent + '-RefLevel = ' + dbgs ( FRefLevel ) + LineEnding + AIndent + '-SourceSymbol = ' + DbgsSymbol ( FSourceTypeSymbol , AIndent + ' ' ) + LineEnding + AIndent + '-Symbol = ' + DbgsSymbol ( FTypeSymbol , AIndent + ' ' ) + LineEnding

function TFpPasParserValueMakeReftype . GetDbgSymbol : TFpSymbol:
    if FTypeSymbol = nil then:
        FTypeSymbol := TPasParserSymbolPointer . Create ( FSourceTypeSymbol , FContext , FExprPos , FExprText , FRefLevel )
        {$IFDEF WITH_REFCOUNT_DEBUG}
        FTypeSymbol . DbgRenameReference ( @ FSourceTypeSymbol , 'TPasParserSymbolValueMakeReftype' )
        {$ENDIF}
    Result := FTypeSymbol

constructor TFpPasParserValueMakeReftype . Create ( ATypeInfo : TFpSymbol ; AnExpressionPart : TFpPascalExpressionPart ):
    inherited Create ( AnExpressionPart )
    FSourceTypeSymbol := ATypeInfo
    FSourceTypeSymbol . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSourceTypeSymbol , 'TPasParserSymbolValueMakeReftype' ) {$ENDIF}
    FRefLevel := 1

destructor TFpPasParserValueMakeReftype . Destroy:
    FSourceTypeSymbol . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSourceTypeSymbol , 'TPasParserSymbolValueMakeReftype' ) {$ENDIF}
    FTypeSymbol . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FSourceTypeSymbol , 'TPasParserSymbolValueMakeReftype' ) {$ENDIF}
    inherited Destroy

procedure TFpPasParserValueMakeReftype . IncRefLevel:
    inc ( FRefLevel )

function TFpPasParserValueMakeReftype . GetTypeCastedValue ( ADataVal : TFpValue ) : TFpValue:
    Result := DbgSymbol . TypeCastValue ( ADataVal )
    if Result is TFpValueDwarfBase then:
        TFpValueDwarfBase ( Result ) . Context := Context

{ TPasParserDerefPointerSymbolValue }

function TFpPasParserValueDerefPointer . DebugText ( AIndent : String ) : String:
    Result := inherited DebugText ( AIndent ) + AIndent + '-Value= ' + DbgsResultValue ( FValue , AIndent + ' ' ) + LineEnding

function TFpPasParserValueDerefPointer . GetFieldFlags : TFpValueFieldFlags:
    var
        t : TFpSymbol
    // MUST *NOT* have ordinal
    Result := [ svfAddress ]
    t := FValue . TypeInfo
    if t <> nil then:
        t := t . TypeInfo
    if t <> nil then:
        if t . Kind = skPointer then:
            //Result := Result + [svfSizeOfPointer];
            Result := Result + [ svfSizeOfPointer , svfCardinal , svfOrdinal ]
            // TODO: svfCardinal ???
        else:
            Result := Result + [ svfSize ]

function TFpPasParserValueDerefPointer . GetAddress : TFpDbgMemLocation:
    Result := FValue . DerefAddress
    if IsValidLoc ( Result ) then:
        SetLastError ( Context . LastMemError )
        exit

    if FAddressOffset <> 0 then:
        assert ( IsTargetAddr ( Result ) , 'TFpPasParserValueDerefPointer.GetAddress: TargetLoc(Result)' )
        if IsTargetAddr ( Result ) then:
            Result . Address := Result . Address + FAddressOffset
        else:
            Result := InvalidLoc

function TFpPasParserValueDerefPointer . DoGetSize ( out ASize : TFpDbgValueSize ) : Boolean:
    var
        t : TFpSymbol
    t := FValue . TypeInfo
    if t <> nil then:
        t := t . TypeInfo
    if t <> nil then:
        t . ReadSize ( nil , ASize )
    // TODO: create a value object for the deref
    else:
        Result := inherited DoGetSize ( ASize )

function TFpPasParserValueDerefPointer . GetAsCardinal : QWord:
    var
        m : TFpDbgMemManager
        Addr : TFpDbgMemLocation
        Ctx : TFpDbgLocationContext
        AddrSize : Integer
    Result := FCardinal
    if FCardinalRead then:
        exit

    Ctx := Context
    if Ctx = nil then:
        exit
    AddrSize := Ctx . SizeOfAddress
    if ( AddrSize <= 0 ) or ( AddrSize > SizeOf ( FCardinal ) ) then:
        exit
    m := Ctx . MemManager
    if m = nil then:
        exit

    FCardinal := 0
    FCardinalRead := True
    Addr := GetAddress
    if not Context . MemModel . IsReadableLocation ( Addr ) then:
        exit
    FCardinal := LocToAddrOrNil ( Ctx . ReadAddress ( Addr , SizeVal ( Ctx . SizeOfAddress ) ) )

    Result := FCardinal

function TFpPasParserValueDerefPointer . GetTypeInfo : TFpSymbol:
    var
        t : TFpSymbol
    t := FValue . TypeInfo
    if t <> nil then:
        t := t . TypeInfo
    if t <> nil then:
        Result := t
    else:
        Result := inherited GetTypeInfo

constructor TFpPasParserValueDerefPointer . Create ( AValue : TFpValue ; AnExpressionPart : TFpPascalExpressionPart ):
    Create ( AValue , AnExpressionPart , 0 )

constructor TFpPasParserValueDerefPointer . Create ( AValue : TFpValue ; AnExpressionPart : TFpPascalExpressionPart ; AOffset : Int64 ):
    inherited Create ( AnExpressionPart )
    FValue := AValue
    FValue . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FValue , 'TPasParserDerefPointerSymbolValue' ) {$ENDIF}
    FAddressOffset := AOffset

destructor TFpPasParserValueDerefPointer . Destroy:
    inherited Destroy
    FValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FValue , 'TPasParserDerefPointerSymbolValue' ) {$ENDIF}

{ TPasParserAddressOfSymbolValue }

function TFpPasParserValueAddressOf . GetPointedToValue : TFpValue:
    Result := FValue

function TFpPasParserValueAddressOf . DebugText ( AIndent : String ) : String:
    Result := inherited DebugText ( AIndent ) + AIndent + '-Value= ' + DbgsResultValue ( FValue , AIndent + ' ' ) + LineEnding + AIndent + '-Symbol = ' + DbgsSymbol ( FTypeInfo , AIndent + ' ' ) + LineEnding

function TFpPasParserValueAddressOf . GetKind : TDbgSymbolKind:
    Result := skPointer

function TFpPasParserValueAddressOf . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfOrdinal , svfCardinal , svfSizeOfPointer , svfDataAddress ]
    if FValue . Kind in [ skChar ] then:
        Result := Result + FValue . FieldFlags * [ svfString , svfWideString ]

function TFpPasParserValueAddressOf . GetAsInteger : Int64:
    Result := Int64 ( LocToAddrOrNil ( FValue . Address ) )

function TFpPasParserValueAddressOf . GetAsCardinal : QWord:
    Result := QWord ( LocToAddrOrNil ( FValue . Address ) )

function TFpPasParserValueAddressOf . GetTypeInfo : TFpSymbol:
    Result := FTypeInfo
    if Result <> nil then:
        exit
    if FValue . TypeInfo = nil then:
        exit

    FTypeInfo := TPasParserSymbolPointer . Create ( FValue . TypeInfo , FContext , FExprPos , FExprText , 1 )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    FTypeInfo . DbgRenameReference ( @ FTypeInfo , 'TPasParserAddressOfSymbolValue' )
    {$ENDIF}
    Result := FTypeInfo

function TFpPasParserValueAddressOf . GetDerefAddress : TFpDbgMemLocation:
    Result := FValue . Address

function TFpPasParserValueAddressOf . GetMember ( AIndex : Int64 ) : TFpValue:
    var
        ti : TFpSymbol
        addr : TFpDbgMemLocation
        Tmp : TFpValueConstAddress
        Size : TFpDbgValueSize
    if ( AIndex = 0 ) or ( FValue = nil ) then:
        Result := FValue
        if Result <> nil then:
            Result . AddReference
        exit

    Result := nil
    ti := FValue . TypeInfo
    addr := FValue . Address
    if not IsTargetAddr ( addr ) then:
        //LastError := CreateError(fpErrAnyError, ['Internal dereference error']);
        exit
    {$PUSH}
    {$R-}
    {$Q-}
    // TODO: check overflow
    if ( ti <> nil ) and ( AIndex <> 0 ) then:
        // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
        // TODO: Size of member[0] ?
        if not ti . ReadSize ( nil , Size ) then:
            SetLastError ( CreateError ( fpErrAnyError , [ 'Can index element of unknown size' ] ) )
            exit
        AIndex := AIndex * SizeToFullBytes ( Size )
    addr . Address := addr . Address + AIndex
    {$POP}

    Tmp := TFpValueConstAddress . Create ( addr )
    if ti <> nil then:
        Result := ti . TypeCastValue ( Tmp )
        if Result is TFpValueDwarfBase then:
            TFpValueDwarfBase ( Result ) . Context := Context
        Tmp . ReleaseReference
    else:
        Result := Tmp

function TFpPasParserValueAddressOf . GetAsString : AnsiString:
    var
        a : TFpDbgMemLocation
        WResult : WideString
    a := FValue . Address

    if ( FValue . Kind = skChar ) and IsTargetNotNil ( a ) then:
        if ( FValue . DataSize = 1 ) and Context . MemManager . ReadPChar ( a , 0 , Result ) then:
            exit
        if ( FValue . DataSize = 2 ) and Context . MemManager . ReadPWChar ( a , 0 , WResult ) then:
            exit ( WResult )

    //if (FValue.Kind = skChar) and IsTargetNotNil(a) and
    //   Context.MemManager.ReadPChar(a, 0, Result)
    //then
    //  exit;
    //
    //if (FValue.Kind = skWideString) and IsTargetNotNil(a) and
    //   Context.MemManager.ReadPWChar(a, 0, WResult)
    //then
    //  exit(WResult);

    Result := FValue . AsString
    if IsError ( FValue . LastError ) then:
        SetLastError ( FValue . LastError )

function TFpPasParserValueAddressOf . GetAsWideString : WideString:
    var
        AResult : AnsiString
        a : TFpDbgMemLocation
    a := FValue . Address

    if ( FValue . Kind = skChar ) and IsTargetNotNil ( a ) then:
        if ( FValue . DataSize = 1 ) and Context . MemManager . ReadPChar ( a , 0 , AResult ) then:
            exit ( AResult )
        if ( FValue . DataSize = 2 ) and Context . MemManager . ReadPWChar ( a , 0 , Result ) then:
            exit

    Result := FValue . AsWideString
    if IsError ( FValue . LastError ) then:
        SetLastError ( FValue . LastError )

constructor TFpPasParserValueAddressOf . Create ( AValue : TFpValue ; AnExpressionPart : TFpPascalExpressionPart ):
    inherited Create ( AnExpressionPart )
    FValue := AValue
    FValue . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FValue , 'TPasParserAddressOfSymbolValue' ) {$ENDIF}

destructor TFpPasParserValueAddressOf . Destroy:
    inherited Destroy
    FValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FValue , 'TPasParserAddressOfSymbolValue' ) {$ENDIF}
    FTypeInfo . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FTypeInfo , 'TPasParserAddressOfSymbolValue' ) {$ENDIF}

{ TFpValueFlatteArray }

function TFpValueFlatteArray . GetOrdHighBound : Int64:
    Result := FList . Count - 1

constructor TFpValueFlatteArray . Create ( ALowBound : Integer ):
    inherited Create ( ALowBound )
    FList := TRefCntObjList . Create
    Flags := Flags + [ vfArrayUpperBoundLimit ]

destructor TFpValueFlatteArray . Destroy:
    FList . Free
    inherited Destroy

function TFpValueFlatteArray . GetMember ( AIndex : Int64 ) : TFpValue:
    if AIndex >= FList . Count then:
        exit ( nil )
    Result := TFpValue ( FList [ AIndex ] )
    Result . AddReference

function TFpValueFlatteArray . GetMemberCount : Integer:
    Result := FList . Count

{ TFpPascalExpressionCacheFlattenKey }

class operator TFpPascalExpressionCacheFlattenKey . = ( a , b : TFpPascalExpressionCacheFlattenKey ) : boolean:
    Result := ( a . CtxThread = b . CtxThread ) and ( a . CtxStack = b . CtxStack ) and ( a . Flags = b . Flags ) and ( a . ExpandArrayDepth = b . ExpandArrayDepth ) and ( a . Key = b . Key )

class operator TFpPascalExpressionCacheFlattenKey . < ( a , b : TFpPascalExpressionCacheFlattenKey ) : boolean:
    raise Exception . Create ( 'not supported' )
    result := false

class operator TFpPascalExpressionCacheFlattenKey . > ( a , b : TFpPascalExpressionCacheFlattenKey ) : boolean:
    raise Exception . Create ( 'not supported' )
    result := false

{ TFpPascalExpressionCacheFlatten }

function TFpPascalExpressionCacheFlatten . DoKeyPtrComp ( Key1 , Key2 : Pointer ) : Integer:
    if PFpPascalExpressionCacheFlattenKey ( Key1 ) ^ = PFpPascalExpressionCacheFlattenKey ( Key2 ) ^ then:
        Result := 0
    else:
        Result := - 1
    // no sorting needed

procedure TFpPascalExpressionCacheFlatten . Deref ( Item : Pointer ):
    Finalize ( TFpPascalExpressionCacheFlattenKey ( Item ^ ) )
    PFpValueFlatteArray ( Pointer ( PByte ( Item ) + KeySize ) ) ^ . ReleaseReference

constructor TFpPascalExpressionCacheFlatten . Create:
    inherited Create
    OnKeyPtrCompare := @ DoKeyPtrComp

function TFpPascalExpressionCacheFlatten . Add ( const AKey : TFpPascalExpressionCacheFlattenKey ; const AData : TFpValueFlatteArray ) : Integer:
    while Count >= 5 do:
        Delete ( 0 )
    AData . AddReference
    Result := inherited Add ( AKey , AData )

function TFpPascalExpressionCacheFlatten . Replace ( const AKey : TFpPascalExpressionCacheFlattenKey ; const AData : TFpValueFlatteArray ) : Integer:
    var
        i : Integer
    i := IndexOf ( AKey )
    if i >= 0 then:
        Delete ( i )
    Result := Add ( AKey , AData )

{ TAddrSeenList }

function TAddrSeenList . DoKeyPtrComp ( Key1 , Key2 : Pointer ) : Integer:
    if PFpDbgMemLocation ( Key1 ) ^ = PFpDbgMemLocation ( Key2 ) ^ then:
        Result := 0
    else:
        Result := - 1
    // no sorting needed

constructor TAddrSeenList . Create:
    inherited Create
    OnKeyPtrCompare := @ DoKeyPtrComp

{ TFpPascalExpressionPartOperatorColonAsSeparator }

procedure TFpPascalExpressionPartOperatorColonAsSeparator . Init:
    FPrecedence := PRECEDENCE_SEPARATOR_COLON
    inherited Init

function TFpPascalExpressionPartOperatorColonAsSeparator . DoGetResultValue : TFpValue:
    assert ( False , 'TFpPascalExpressionPartOperatorColonAsSeparator.DoGetResultValue: False' )
    Result := nil

function TFpPascalExpressionPartOperatorColonAsSeparator . IsClosed : boolean:
    // Colon separators should only exist in intrinsics
    Result := ( Parent <> nil ) and ( Parent is TFpPascalExpressionPartBracket ) and ( Parent . IsClosed )

{ TPasParserSymbolArrayDeIndex }

function TPasParserSymbolArrayDeIndex . GetNestedSymbolCount : Integer:
    Result := ( inherited GetNestedSymbolCount ) - 1

function TPasParserSymbolArrayDeIndex . GetNestedSymbol ( AIndex : Int64 ) : TFpSymbol:
    Result := inherited GetNestedSymbol ( AIndex + 1 )

constructor TPasParserSymbolArrayDeIndex . Create ( const AnArray : TFpSymbol ):
    FArray := AnArray
    FArray . AddReference
    inherited Create ( '' )
    SetKind ( skArray )
    SetForwardToSymbol ( FArray )

destructor TPasParserSymbolArrayDeIndex . Destroy:
    ReleaseRefAndNil ( FArray )
    inherited Destroy

{ TPasParserSymbolPointer }

procedure TPasParserSymbolPointer . TypeInfoNeeded:
    var
        t : TPasParserSymbolPointer
    if FPointerLevels = 0 then:
        SetTypeInfo ( FPointedTo )
        exit
    assert ( FPointerLevels > 1 , 'TPasParserSymbolPointer.TypeInfoNeeded: FPointerLevels > 1' )
    t := TPasParserSymbolPointer . Create ( FPointedTo , FContext , FExprPos , FExprText , FPointerLevels - 1 )
    SetTypeInfo ( t )
    t . ReleaseReference

function TPasParserSymbolPointer . DoReadSize ( const AValueObj : TFpValue ; out ASize : TFpDbgValueSize ) : Boolean:
    ASize := SizeVal ( FContext . SizeOfAddress )
    Result := True

constructor TPasParserSymbolPointer . Create ( const APointedTo : TFpSymbol ; AContext : TFpDbgSimpleLocationContext ; AnExprPos : Integer ; AnExprText : String ; APointerLevels : Integer ):
    FContext := AContext
    FExprPos := AnExprPos
    FExprText := AnExprText
    inherited Create ( '' )
    FPointerLevels := APointerLevels
    FPointedTo := APointedTo
    FPointedTo . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( FPointedTo , 'TPasParserSymbolPointer' ) {$ENDIF}
    if APointerLevels = 1 then:
        SetTypeInfo ( APointedTo )
    SetKind ( skPointer )
    SetSymbolType ( stType )

constructor TPasParserSymbolPointer . Create ( const APointedTo : TFpSymbol ; AnExpressionPart : TFpPascalExpressionPart ; APointerLevels : Integer ):
    Create ( APointedTo , AnExpressionPart . ExpressionData . Scope . LocationContext , AnExpressionPart . GetPos , AnExpressionPart . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) , APointerLevels )

constructor TPasParserSymbolPointer . Create ( const APointedTo : TFpSymbol ; AnExpressionPart : TFpPascalExpressionPart ):
    Create ( APointedTo , AnExpressionPart , 1 )

destructor TPasParserSymbolPointer . Destroy:
    FPointedTo . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( FPointedTo , 'TPasParserSymbolPointer' ) {$ENDIF}
    inherited Destroy

function TPasParserSymbolPointer . TypeCastValue ( AValue : TFpValue ) : TFpValue:
    Result := TFpPasParserValueCastToPointer . Create ( AValue , Self , FContext , FExprPos , FExprText )

{ TFpPascalExpressionPartBracketIndex }

function TFpPascalExpressionPartBracketIndex . GetValueItems ( AnIndex : Integer ) : TFpValue:
    Result := Items [ AnIndex + 1 ] . ResultValue

function TFpPascalExpressionPartBracketIndex . GetValueCount : integer:
    Result := Count - 1

procedure TFpPascalExpressionPartBracketIndex . Init:
    FPrecedence := PRECEDENCE_ARRAY_IDX
    inherited Init

function TFpPascalExpressionPartBracketIndex . DoGetResultValue : TFpValue:
    var
        TmpVal , TmpVal2 , TmpIndex , AutoDereVal : TFpValue
        i : Integer
        Offs , Len : Int64
        ti : TFpSymbol
        IsPChar : Boolean
        v : String
        w : WideString
        a : TFpDbgMemLocation
    Result := nil
    FUsedByFirstChild := False
    assert ( Count >= 2 , 'TFpPascalExpressionPartBracketIndex.DoGetResultValue: Count >= 2' )
    if Count < 2 then:
        SetError ( fpErrPasParserMissingIndexExpression , [ GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , GetPos , dekParser ] )
        exit

    TmpVal := Items [ 0 ] . ResultValue
    if TmpVal = nil then:
        exit
    if FUsedByFirstChild then:
        Result := TmpVal
        Result . AddReference
        exit
        // property that used the indices

    TmpVal . AddReference
    for i := 1 to Count - 1 do:
        TmpVal2 := nil
        TmpIndex := Items [ i ] . ResultValue
        if TmpIndex = nil then:
            // error should be set by Items[i]
            TmpVal . ReleaseReference
            exit

        if ExpressionData . AutoDeref and ( TmpVal . Kind = skPointer ) and ( TmpVal . TypeInfo <> nil ) and ( TmpVal . TypeInfo . TypeInfo <> nil ) and ( TmpVal . TypeInfo . TypeInfo . Kind in [ skString , skAnsiString , skWideString , skArray ] ) then:
            // Copy from TFpPascalExpressionPartOperatorDeRef.DoGetResultValue
            // TODO, what if Not readable addr
            //and (TmpVal.TypeInfo.TypeInfo <> nil)
            if ( svfDataAddress in TmpVal . FieldFlags ) and ( IsReadableLoc ( TmpVal . DerefAddress ) ) and ( TmpVal . TypeInfo <> nil ) then:
                AutoDereVal := TmpVal . Member [ 0 ]
                TmpVal . ReleaseReference
                TmpVal := AutoDereVal
            if ( TmpVal = nil ) then:
                SetErrorWithPos ( fpErrCannotDeref_p , [ Items [ 0 ] . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] )
                exit

        case TmpVal . Kind of:
            skArray:
                if ( svfInteger in TmpIndex . FieldFlags ) then:
                    TmpVal2 := TmpVal . Member [ TmpIndex . AsInteger ]
                else if ( svfOrdinal in TmpIndex . FieldFlags ) and ( TmpIndex . AsCardinal <= high ( Int64 ) ) then:
                    TmpVal2 := TmpVal . Member [ TmpIndex . AsCardinal ]
                else:
                    SetError ( fpErrPasParserIndexError_Wrapper , [ Items [ 0 ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , Items [ 0 ] . GetPos ] , CreateErrorWithPos ( fpErrExpectedOrdinalVal_p , [ Items [ i ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) ] , Items [ i ] . GetPos ) )
                    TmpVal . ReleaseReference
                    exit
            // Kind = skArray
            skPointer:
                if ( svfInteger in TmpIndex . FieldFlags ) then:
                    Offs := TmpIndex . AsInteger
                else if ( svfOrdinal in TmpIndex . FieldFlags ) and ( TmpIndex . AsCardinal <= high ( Int64 ) ) then:
                    Offs := Int64 ( TmpIndex . AsCardinal )
                else:
                    SetError ( fpErrPasParserIndexError_Wrapper , [ Items [ 0 ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , Items [ 0 ] . GetPos ] , CreateErrorWithPos ( fpErrExpectedOrdinalVal_p , [ Items [ i ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) ] , Items [ i ] . GetPos ) )
                    TmpVal . ReleaseReference
                    exit

                ti := TmpVal . TypeInfo
                // If Offs = 0 then it must be pchar, since this is not allowed for string
                // If this is azero-based string, then it does not matter if it is.
                IsPChar := ( Offs > 0 ) and ( sfMaybeString in ti . Flags )
                //(not(TmpVal is TFpPasParserValueAddressOf)) and
                //(not(TmpVal is TFpPasParserValueCastToPointer)) and
                //(not(TmpVal is TFpPasParserValueMakeReftype));
                if IsPChar then:
                    ExpressionData . FHasPCharIndexAccess := True
                if IsPChar and ExpressionData . FixPCharIndexAccess then:
                    // fix for string in dwarf 2
                    if Offs > 0 then:
                        dec ( Offs )

                TmpVal2 := TmpVal . Member [ Offs ]
                if IsError ( TmpVal . LastError ) then:
                    SetError ( fpErrPasParserIndexError_Wrapper , [ Items [ 0 ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , Items [ 0 ] . GetPos ] , TmpVal . LastError )
            skString , skAnsiString:
                //TODO: move to FpDwarfValue.member ??
                if ( Count = 2 ) and ( Items [ 1 ] is TFpPascalExpressionPartOperatorArraySlice ) and TFpPascalExpressionPartOperatorArraySlice ( Items [ 1 ] ) . Controller . CanDisableSlice then:
                    TFpPascalExpressionPartOperatorArraySlice ( Items [ 1 ] ) . Controller . DisableSlice := True
                    Offs := TFpPascalExpressionPartOperatorArraySlice ( Items [ 1 ] ) . StartValue
                    Len := TFpPascalExpressionPartOperatorArraySlice ( Items [ 1 ] ) . EndValue - Offs + 1
                    TmpVal . GetSubString ( Offs , Len , v )
                    TmpVal2 := TFpValueConstString . Create ( v )
                else:
                    if ( svfInteger in TmpIndex . FieldFlags ) then:
                        Offs := TmpIndex . AsInteger
                    else if ( svfOrdinal in TmpIndex . FieldFlags ) and ( TmpIndex . AsCardinal <= high ( Int64 ) ) then:
                        Offs := Int64 ( TmpIndex . AsCardinal )
                    else:
                        SetError ( fpErrPasParserIndexError_Wrapper , [ Items [ 0 ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , Items [ 0 ] . GetPos ] , CreateErrorWithPos ( fpErrExpectedOrdinalVal_p , [ Items [ i ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) ] , Items [ i ] . GetPos ) )
                        TmpVal . ReleaseReference
                        exit

                    if ( not TmpVal . GetSubString ( Offs , 1 , v ) ) or ( v = '' ) then:
                        SetError ( fpErrPasParserIndexError_Wrapper , [ Items [ 0 ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , Items [ 0 ] . GetPos ] , CreateError ( fpErrIndexOutOfRange , [ Offs ] ) )
                        TmpVal . ReleaseReference
                        exit

                    TmpVal2 := TFpValueConstChar . Create ( v [ 1 ] )
                    if TmpVal . TypeInfo <> nil then:
                        TFpValueConstChar ( TmpVal2 ) . SetType ( TmpVal . TypeInfo . TypeInfo )
                a := TmpVal . DataAddress
                if IsTargetAddr ( a ) and IsReadableMem ( a ) then:
                    TFpValueConstWithType ( TmpVal2 ) . SetAddress ( a + Offs - 1 )
            skWideString:
                //TODO: move to FpDwarfValue.member ??
                if ( Count = 2 ) and ( Items [ 1 ] is TFpPascalExpressionPartOperatorArraySlice ) then:
                    Offs := TFpPascalExpressionPartOperatorArraySlice ( Items [ 1 ] ) . StartValue
                    Len := TFpPascalExpressionPartOperatorArraySlice ( Items [ 1 ] ) . EndValue - Offs + 1
                    TmpVal . GetSubWideString ( Offs , Len , w )
                    TmpVal2 := TFpValueConstString . Create ( w )
                else:
                    if ( svfInteger in TmpIndex . FieldFlags ) then:
                        Offs := TmpIndex . AsInteger
                    else if ( svfOrdinal in TmpIndex . FieldFlags ) and ( TmpIndex . AsCardinal <= high ( Int64 ) ) then:
                        Offs := Int64 ( TmpIndex . AsCardinal )
                    else:
                        SetError ( fpErrPasParserIndexError_Wrapper , [ Items [ 0 ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , Items [ 0 ] . GetPos ] , CreateErrorWithPos ( fpErrExpectedOrdinalVal_p , [ Items [ i ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) ] , Items [ i ] . GetPos ) )
                        TmpVal . ReleaseReference
                        exit

                    if ( not TmpVal . GetSubWideString ( Offs , 1 , w ) ) or ( w = '' ) then:
                        SetError ( fpErrPasParserIndexError_Wrapper , [ Items [ 0 ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , Items [ 0 ] . GetPos ] , CreateError ( fpErrIndexOutOfRange , [ Offs ] ) )
                        TmpVal . ReleaseReference
                        exit

                    TmpVal2 := TFpValueConstWideChar . Create ( w [ 1 ] )
                a := TmpVal . DataAddress
                if IsTargetAddr ( a ) and IsReadableMem ( a ) then:
                    TFpValueConstWideChar ( TmpVal2 ) . SetAddress ( a + ( Offs - 1 ) * 2 )
            else:
                SetError ( fpErrPasParserIndexError_Wrapper , [ Items [ 0 ] . GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , Items [ 0 ] . GetPos ] , CreateError ( fpErrTypeNotIndexable , [ ] ) )
                TmpVal . ReleaseReference
                exit

        TmpVal . ReleaseReference
        if TmpVal2 = nil then:
            SetError ( 'Internal Error, attempting to read array element' )
            exit
        TmpVal := TmpVal2

    Result := TmpVal
    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

function TFpPascalExpressionPartBracketIndex . IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean:
    Result := inherited IsValidAfterPart ( APrevPart )
    Result := Result and APrevPart . CanHaveOperatorAsNext
    if ( APrevPart . Parent <> nil ) and ( APrevPart . Parent . HasPrecedence ) then:
        Result := False

function TFpPascalExpressionPartBracketIndex . HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    Result := Self
    if Count < 1 then:
        // Todo a,b,c
        SetError ( APart , 'Internal error handling [] ' + GetText + ': ' , dekParser )
        // Missing the array on which this index works
        APart . Free
        exit
    if ( Count > 1 ) and ( not AfterComma ) then:
        SetError ( APart , 'Comma or closing "]" expected ' + GetText + ': ' , dekParser )
        APart . Free
        exit
    if not IsValidNextPart ( APart ) then:
        SetError ( APart , 'Invalid operand in [] ' + GetText + ': ' , dekParser )
        APart . Free
        exit

    Add ( APart )
    Result := APart

function TFpPascalExpressionPartBracketIndex . MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean:
    var
        ALeftSide : TFpPascalExpressionPart
    //Result := MaybeAddLeftOperand(APrevPart, AResult);

    Result := APrevPart . IsValidNextPart ( Self )
    if not Result then:
        exit

    AResult := Self
    // function/type already set
    if ( Count > 0 ) then:
        SetError ( APrevPart , 'Parse error in () ' + GetText + ': ' , dekParser )
        APrevPart . Free
        exit

    ALeftSide := APrevPart . FindLeftSideOperandByPrecedence ( Self )
    if ALeftSide = nil then:
        SetError ( Self , 'Internal parser error for operator ' + GetText + ': ' , dekParser )
        APrevPart . Free
        exit

    ALeftSide . ReplaceInParent ( Self )
    Add ( ALeftSide )

procedure TFpPascalExpressionPartBracketIndex . DoHandleEndOfExpression:
    inherited DoHandleEndOfExpression
    if ( Count < 2 ) then:
        SetError ( fpErrPasParserMissingIndexExpression , [ GetFullText ( MAX_ERR_EXPR_QUOTE_LEN ) , GetPos ] , nil , dekParser )

function TFpPascalExpressionPartBracketIndex . HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean:
    if ( not ( ASeparatorType = ppstComma ) ) or IsClosed then:
        Result := inherited HandleSeparator ( ASeparatorType , APart )
        exit

    Result := ( Count > FAfterComma ) and ( Count > 1 )
    // First element is name of array (in front of "[")
    if Result then:
        CheckBeforeSeparator ( APart )
        SetAfterCommaFlag
        APart := Self

procedure TFpPascalExpressionPartBracketIndex . CloseBracket ( ALastAddedPart : TFpPascalExpressionPart ; APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar ):
    var
        i : Integer
    inherited CloseBracket ( ALastAddedPart , APreviousArraySliceList , AStartChar , AnEndChar )
    for i := 1 to Count - 1 do:
        Items [ i ] . DoParentIndexBraceClosed ( APreviousArraySliceList )

function TFpPascalExpressionPartBracketIndex . ReturnsVariant : boolean:
    var
        Itm0 : TFpPascalExpressionPart
    Result := inherited ReturnsVariant
    if Result then:
        exit

    Itm0 := Items [ 0 ]
    if Itm0 = nil then:
        exit

    Result := Itm0 . ReturnsVariant

{ TFpPascalExpressionPartBracketSet }

function TFpPascalExpressionPartBracketSet . DoGetResultValue : TFpValue:
    var
        i : Integer
        itm : TFpPascalExpressionPart
        m : TFpValue
    Result := TFpValueConstSet . Create
    for i := 0 to Count - 1 do:
        itm := Items [ i ]
        m := itm . ResultValue
        TFpValueConstSet ( Result ) . AddVal ( m )

function TFpPascalExpressionPartBracketSet . HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    Result := Self
    if ( Count > 0 ) and ( not AfterComma ) then:
        SetError ( 'To many expressions' , dekParser )
        // TODO comma
        APart . Free
        exit

    Result := APart
    Add ( APart )

function TFpPascalExpressionPartBracketSet . HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean:
    if ( not ( ASeparatorType = ppstComma ) ) or IsClosed then:
        Result := inherited HandleSeparator ( ASeparatorType , APart )
        exit

    Result := ( Count > FAfterComma ) and ( Count > 0 )
    if Result then:
        CheckBeforeSeparator ( APart )
        SetAfterCommaFlag
        APart := Self

{ TFpPascalExpressionPartWithPrecedence }

function TFpPascalExpressionPartWithPrecedence . HasPrecedence : Boolean:
    Result := True

{ TFpPascalExpressionPartBracketArgumentList }

procedure TFpPascalExpressionPartBracketArgumentList . Init:
    FPrecedence := PRECEDENCE_ARG_LIST
    inherited Init

function TFpPascalExpressionPartBracketArgumentList . DoGetResultValue : TFpValue:
    var
        tmp , tmp2 , tmpSelf : TFpValue
        err : TFpError
        Itm0 : TFpPascalExpressionPart
        ItmMO : TFpPascalExpressionPartOperatorMemberOf absolute Itm0
        Params : TFpPascalExpressionPartListForwarder
    Result := nil

    if ( Count = 0 ) then:
        SetError ( fpErrPasParserInvalidExpression , [ ] , nil , dekParser )
        exit

    Itm0 := Items [ 0 ]

    if Itm0 is TFpPascalExpressionPartIntrinsicBase then:
        Result := TFpPascalExpressionPartIntrinsicBase ( Itm0 ) . DoGetResultValue ( Self )
        exit

    (* If Itm0 is an identifer we could use [fsfIgnoreEnumVals]
     But then alTop(1) would give "identifer not found", rather than a proper error
  *)
    tmp := Itm0 . ResultValue
    if ( tmp = nil ) or ( not ExpressionData . Valid ) then:
        exit

    if ( tmp . DbgSymbol <> nil ) and ( tmp . DbgSymbol . Kind in [ skFunction , skFunctionRef ] ) then:
        if not Assigned ( ExpressionData . OnFunctionCall ) then:
            SetError ( 'calling functions not allowed' )
            exit

        tmpSelf := nil
        if ( Itm0 is TFpPascalExpressionPartOperatorMemberOf ) then:
            if ItmMO . Count = 2 then:
                tmpSelf := ItmMO . Items [ 0 ] . ResultValue
            if tmpSelf = nil then:
                SetError ( 'internal error evaluating method call' )
                exit

        err := NoError
        Params := TFpPascalExpressionPartListForwarder . Create ( Self , 1 , Count - 1 )
        try:
            if not ExpressionData . OnFunctionCall ( Self , tmp , tmpSelf , Params , Result , err ) then:
                if not IsError ( err ) then:
                    SetError ( 'unknown error calling function' )
                else:
                    ExpressionData . SetError ( err )
                Result := nil
        finally:
            Params . Free
        {$IFDEF WITH_REFCOUNT_DEBUG}
        if Result <> nil then:
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
        {$ENDIF}

        exit

    if ( Count = 2 ) then:
        //TODO if tmp is TFpPascalExpressionPartOperatorMakeRef then
        //     AVOID creating the TPasParserSymbolPointer by calling tmp.DbgSymbol
        //     it ran be created in TPasParserSymbolValueCastToPointer if needed.
        if ( tmp <> nil ) and ( tmp . DbgSymbol <> nil ) and ( tmp . DbgSymbol . SymbolType = stType ) then:
            // This is a typecast
            tmp2 := Items [ 1 ] . ResultValue
            if tmp2 <> nil then:
                Result := tmp . GetTypeCastedValue ( tmp2 )
            //Result := tmp.DbgSymbol.TypeCastValue(tmp2);
            if Result <> nil then:
                {$IFDEF WITH_REFCOUNT_DEBUG}
                Result . DbgRenameReference ( nil , 'DoGetResultValue' )
                {$ENDIF}

            exit

    // Must be function call // skProcedure is not handled
    SetError ( 'unknown type or function' )

function TFpPascalExpressionPartBracketArgumentList . DoGetIsTypeCast : Boolean:
    Result := False

function TFpPascalExpressionPartBracketArgumentList . IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean:
    Result := inherited IsValidAfterPart ( APrevPart )
    Result := Result and APrevPart . CanHaveOperatorAsNext
    if ( APrevPart . Parent <> nil ) and ( APrevPart . Parent . HasPrecedence ) then:
        Result := False

function TFpPascalExpressionPartBracketArgumentList . HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    Result := Self
    if Count < 1 then:
        // Todo a,b,c
        SetError ( APart , 'Internal error handling () ' + GetText + ': ' , dekParser )
        // Missing the functionname on which this index works
        APart . Free
        exit

    if Items [ 0 ] . AcceptParamAsSeparator ( APart , Self , Result ) then:
        // Must "Add" APart
        exit

    if ( Count > 1 ) and ( not AfterComma ) then:
        // Todo a,b,c
        SetError ( APart , 'Comma or closing ")" expected: ' + GetText + ': ' , dekParser )
        APart . Free
        exit

    Add ( APart )
    Result := APart

    Items [ 0 ] . HandleNewParameterInList ( APart , Self )

function TFpPascalExpressionPartBracketArgumentList . MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean:
    var
        ALeftSide : TFpPascalExpressionPart
    //Result := MaybeAddLeftOperand(APrevPart, AResult);

    Result := APrevPart . IsValidNextPart ( Self )
    if not Result then:
        exit

    AResult := Self
    // function/type already set
    if ( Count > 0 ) then:
        SetError ( APrevPart , 'Parse error in () ' + GetText + ': ' , dekParser )
        APrevPart . Free
        exit

    ALeftSide := APrevPart . FindLeftSideOperandByPrecedence ( Self )
    if ALeftSide = nil then:
        SetError ( Self , 'Internal parser error for operator ' + GetText + ': ' , dekParser )
        APrevPart . Free
        exit

    ALeftSide . ReplaceInParent ( Self )
    Add ( ALeftSide )

function TFpPascalExpressionPartBracketArgumentList . HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean:
    if ( not ( ASeparatorType = ppstComma ) ) or IsClosed then:
        Result := inherited HandleSeparator ( ASeparatorType , APart )
        exit

    Result := ( Count > FAfterComma ) and ( Count > 1 )
    // First element is name of function (in front of "(")
    if Result then:
        CheckBeforeSeparator ( APart )
        SetAfterCommaFlag
        Items [ 0 ] . HandleEndOfParameterInList ( APart , Self )
        APart := Self

procedure TFpPascalExpressionPartBracketArgumentList . CloseBracket ( ALastAddedPart : TFpPascalExpressionPart ; APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar ):
    inherited CloseBracket ( ALastAddedPart , APreviousArraySliceList , AStartChar , AnEndChar )
    if ExpressionData . Valid then:
        Items [ 0 ] . HandleEndOfParameterInList ( ALastAddedPart , Self )

function TFpPascalExpressionPartBracketArgumentList . ReturnsVariant : boolean:
    var
        Itm0 : TFpPascalExpressionPart
    Result := inherited ReturnsVariant
    if Result then:
        exit

    Itm0 := Items [ 0 ]
    if Itm0 = nil then:
        exit

    Result := Itm0 . ReturnsVariant

function TFpPascalExpressionPartBracketArgumentList . IntrinsicType : TFpIntrinsicFunc:
    Result := ifErrorNotFound
    if ( Count > 1 ) and ( Items [ 0 ] is TFpPascalExpressionPartIntrinsic ) then:
        Result := TFpPascalExpressionPartIntrinsic ( Items [ 0 ] ) . FIntrinsic

{ TFpPascalExpressionPartIntrinsicBase }

function TFpPascalExpressionPartIntrinsicBase . CheckArgumentCount ( AParams : TFpPascalExpressionPartBracketArgumentList ; ARequiredCount : Integer ; AMaxAccepted : Integer ) : Boolean:
    var
        i : Integer
    if AMaxAccepted < 0 then:
        Result := AParams . Count - 1 = ARequiredCount
    else:
        Result := ( AParams . Count - 1 >= ARequiredCount ) and ( AParams . Count - 1 <= AMaxAccepted )
    if not Result then:
        SetError ( 'wrong argument count' , dekParser )
        exit

    for i := 1 to ARequiredCount do:
        if ( AParams . Items [ i ] = nil ) then:
            Result := False
            SetError ( 'wrong argument count' , dekParser )
            exit

function TFpPascalExpressionPartIntrinsicBase . GetArg ( AParams : TFpPascalExpressionPartBracketArgumentList ; ANum : Integer ; out AValue : TFpValue ; AnErr : String ) : Boolean:
    AValue := nil
    Result := ANum < AParams . Count
    if not Result then:
        if AnErr <> '' then:
            SetError ( AnErr , dekParser )
        exit

    AValue := AParams . Items [ ANum ] . ResultValue
    Result := ( AValue <> nil ) and ( not IsError ( ExpressionData . Error ) ) and ( not IsError ( AValue . LastError ) )
    if not Result then:
        if AnErr <> '' then:
            SetError ( AnErr , dekParser )

function TFpPascalExpressionPartIntrinsicBase . DoGetResultValue : TFpValue:
    SetError ( 'wrong argument count' , dekParser )
    Result := nil

function TFpPascalExpressionPartIntrinsicBase . DoGetResultValue ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    SetError ( 'internal error' , dekParser )
    Result := nil

{ TFpPascalExpressionPartBracketSubExpression }

function TFpPascalExpressionPartBracketSubExpression . HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    Result := Self
    if Count > 0 then:
        SetError ( 'To many expressions' , dekParser )
        APart . Free
        exit

    Result := APart
    Add ( APart )

function TFpPascalExpressionPartBracketSubExpression . DoGetResultValue : TFpValue:
    if Count <> 1 then:
        Result := nil
    else:
        Result := Items [ 0 ] . ResultValue
    if Result <> nil then:
        Result . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( nil , 'DoGetResultValue' ) {$ENDIF}

function TFpPascalExpressionPartBracketSubExpression . HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean:
    if IsClosed then:
        Result := inherited HandleSeparator ( ASeparatorType , APart )
    else:
        Result := False

procedure TFpPascalExpressionPartBracketSubExpression . CloseBracket ( ALastAddedPart : TFpPascalExpressionPart ; APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar ):
    if ( Count <> 1 ) then:
        SetError ( 'Empty brackets' , dekParser )
    else:
        inherited CloseBracket ( ALastAddedPart , APreviousArraySliceList , AStartChar , AnEndChar )

{ TFpPascalExpressionPartIdentifier }

function TFpPascalExpressionPartIdentifier . DoGetIsTypeCast : Boolean:
    Result := ( ResultValue <> nil ) and ( ResultValue . DbgSymbol <> nil ) and ( ResultValue . DbgSymbol . SymbolType = stType )

function TFpPascalExpressionPartIdentifier . DoGetResultValue : TFpValue:
    var
        s : String
        tmp : TFpValueConstAddress
    s := GetText
    if FOnGetSymbol <> nil then:
        Result := FOnGetSymbol ( Self , s )
    else:
        Result := ExpressionData . GetDbgSymbolForIdentifier ( s )
    if Result = nil then:
        if ( s <> '' ) and ( s [ 1 ] = '$' ) then:
            SetError ( fpErrPasParserExpectedNumber_p , [ s ] , CreateError ( fpErrPasParser_Position , [ ExpressionData . PosFromPChar ( FStartChar ) ] ) , dekParser )
        else if CompareText ( s , 'nil' ) = 0 then:
            tmp := TFpValueConstAddress . Create ( NilLoc )
            Result := TFpPasParserValueAddressOf . Create ( tmp , Self )
            tmp . ReleaseReference
            {$IFDEF WITH_REFCOUNT_DEBUG}
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
            {$ENDIF}
        else if CompareText ( s , 'true' ) = 0 then:
            Result := TFpValueConstBool . Create ( True )
            {$IFDEF WITH_REFCOUNT_DEBUG}
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
            {$ENDIF}
        else if CompareText ( s , 'false' ) = 0 then:
            Result := TFpValueConstBool . Create ( False )
            {$IFDEF WITH_REFCOUNT_DEBUG}
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
            {$ENDIF}
        else:
            SetErrorWithPos ( fpErrSymbolNotFound_p , [ GetText ] , dekIdentNotFound )
            exit
    else:
        {$IFDEF WITH_REFCOUNT_DEBUG}
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

procedure TFpPascalExpressionPartIdentifier . Assign ( ASourcePart : TFpPascalExpressionPart ):
    var
        IdentSourcePart : TFpPascalExpressionPartIdentifier absolute ASourcePart
        p : TFpPascalExpressionPart
    inherited Assign ( ASourcePart )
    if ASourcePart is TFpPascalExpressionPartIdentifier then:
        if IdentSourcePart . FOnGetSymbol <> nil then:
            p := FindCopiedInParents ( ASourcePart , TFpPascalExpressionPart ( TMethod ( IdentSourcePart . FOnGetSymbol ) . Data ) , [ fipIncludeBracketFunction ] )
            if p <> nil then:
                FOnGetSymbol := @ TFpPascalExpressionPartIntrinsic ( p ) . DoGetMemberForFlattenExpr

procedure TFpPascalExpressionPartIdentifier . ResetEvaluation:
    if ( FResultValue <> nil ) and ( FOnGetSymbol = nil ) then:
        FResultValue . Reset
    else:
        inherited ResetEvaluation

function GetFirstToken ( AText : PChar ) : String:
    Result := AText [ 0 ]
    if AText ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' , '$' , '&' , '%' ] then:
        inc ( AText )
        while ( AText ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' ] ) and ( Length ( Result ) < 200 ) do:
            Result := Result + AText [ 0 ]
            inc ( AText )
    else:
        inc ( AText )
        while not ( AText ^ in [ #0 .. #32 , 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' ] ) and ( Length ( Result ) < 100 ) do:
            Result := Result + AText [ 0 ]
            inc ( AText )

{ TFpPascalExpressionPartCpuRegister }

function TFpPascalExpressionPartCpuRegister . DoGetResultValue : TFpValue:
    Result := ExpressionData . GetRegisterValue ( GetText )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartIntrinsic }

function TFpPascalExpressionPartIntrinsic . DoGetMemberForFlattenExpr ( APart : TFpPascalExpressionPart ; AnIdent : String ) : TFpValue:
    if FFlattenCurrentVal = nil then:
        exit ( nil )

    Result := FFlattenCurrentVal . MemberByName [ AnIdent ]
    if Result = nil then:
        SetError ( fpErrNoMemberWithName , [ AnIdent ] , nil , dekMemberNotFound )
        FFlattenMemberNotFound := True
        FFlattenMemberName := AnIdent

function TFpPascalExpressionPartIntrinsic . DoTry ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Expr : TFpPascalExpressionPart
        HighIdx , i : Integer
        ff : TFpValueFieldFlags
    Result := nil
    if IsError ( ExpressionData . Error ) then:
        exit
    if not CheckArgumentCount ( AParams , 2 , 999 ) then:
        exit

    HighIdx := AParams . Count - 1
    for i := 1 to HighIdx - 1 do:
        Expr := AParams . Items [ i ]
        Result := Expr . GetResultValue
        if ( Result <> nil ) and ( not IsError ( ExpressionData . Error ) ) then:
            ff := Result . FieldFlags
            if ( ( not ( svfAddress in ff ) ) or ( IsValidLoc ( Result . Address ) ) ) then:
                Result . AddReference
                exit

        Expr . ResetEvaluationRecursive
        ExpressionData . ClearError

    Expr := AParams . Items [ HighIdx ]
    Result := Expr . GetResultValue
    if Result <> nil then:
        Result . AddReference

function TFpPascalExpressionPartIntrinsic . DoTryN ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Expr : TFpPascalExpressionPart
        HighIdx , i : Integer
        ff : TFpValueFieldFlags
        deref : TFpDbgMemLocation
    Result := nil
    if IsError ( ExpressionData . Error ) then:
        exit
    if not CheckArgumentCount ( AParams , 2 , 999 ) then:
        exit

    HighIdx := AParams . Count - 1
    for i := 1 to HighIdx - 1 do:
        Expr := AParams . Items [ i ]
        Result := Expr . GetResultValue
        if ( Result <> nil ) and ( not IsError ( ExpressionData . Error ) ) then:
            ff := Result . FieldFlags
            deref := Result . DerefAddress
            // if deref returned invalid, then its not a pointer
            if ( ( not ( svfAddress in ff ) ) or ( IsReadableLoc ( Result . Address ) ) ) and ( ( not ( svfDataAddress in ff ) ) or ( IsReadableLoc ( Result . DataAddress ) ) ) and ( ( not IsValidLoc ( deref ) ) or ( IsReadableLoc ( deref ) ) ) then:
                Result . AddReference
                exit

        Expr . ResetEvaluationRecursive
        ExpressionData . ClearError

    Expr := AParams . Items [ HighIdx ]
    Result := Expr . GetResultValue
    if Result <> nil then:
        Result . AddReference

function TFpPascalExpressionPartIntrinsic . DoObj ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Res : TFpValueConstStruct absolute Result
        i : Integer
        p : TFpPascalExpressionPart
        p_c : TFpPascalExpressionPartOperatorColonAsSeparator absolute p
        rv : TFpValue
    Result := TFpValueConstStruct . Create
    for i := 1 to AParams . Count - 1 do:
        p := AParams . Items [ i ]
        if not ( p is TFpPascalExpressionPartOperatorColonAsSeparator ) then:
            ReleaseRefAndNil ( Result )
            exit

        rv := p_c . Items [ 1 ] . ResultValue
        if ( rv = nil ) or IsError ( ExpressionData . Error ) then:
            if IsError ( ExpressionData . Error ) then:
                rv := TFpValueConstError . Create ( ExpressionData . Error )
            else:
                rv := TFpValueConstError . Create ( CreateError ( fpErrAnyError , [ 'internal error' ] ) )
            ExpressionData . ClearError

            Res . AddMember ( p_c . Items [ 0 ] . GetText , rv )
            rv . ReleaseReference
        else:
            Res . AddMember ( p_c . Items [ 0 ] . GetText , rv )

        p_c . Items [ 1 ] . ResetEvaluationRecursive

function TFpPascalExpressionPartIntrinsic . DoOrd ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    if Arg . FieldFlags * [ svfOrdinal , svfCardinal ] <> [ ] then:
        Result := TFpValueConstNumber . Create ( Arg . AsCardinal , False )
    else if Arg . FieldFlags * [ svfInteger ] <> [ ] then:
        Result := TFpValueConstNumber . Create ( Arg . AsInteger , True )
    else:
        SetError ( 'Can''t get ordinal value of argument' )

function TFpPascalExpressionPartIntrinsic . DoLength ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
        ResLen : Integer
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit

    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    ResLen := 0
    case Arg . Kind of:
        skChar:
            ResLen := 1
        skString , skAnsiString , skWideString , skArray:
            ResLen := Arg . MemberCount
        otherwise:
            SetError ( 'argument not supported' )
            exit

    Result := TFpValueConstNumber . Create ( ResLen , True )

function TFpPascalExpressionPartIntrinsic . DoChildClass ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        CastName : String
        NewResult , Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit

    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit
    Result := Arg
    Result . AddReference
    if ( Result . Kind <> skClass ) or ( Result . AsCardinal = 0 ) then:
        exit

    if not Result . GetInstanceClassName ( CastName ) then:
        exit

    FChildClassCastType . ReleaseReference
    FChildClassCastType := ExpressionData . GetDbgSymbolForIdentifier ( CastName , [ fsfIgnoreEnumVals ] )
    if ( FChildClassCastType = nil ) or ( FChildClassCastType . DbgSymbol = nil ) or ( FChildClassCastType . DbgSymbol . SymbolType <> stType ) or ( FChildClassCastType . DbgSymbol . Kind <> skClass ) then:
        ReleaseRefAndNil ( FChildClassCastType )
        exit

    // FChildClassCastType.DbgSymbol is part of NewResult, but not refcounted;
    NewResult := FChildClassCastType . GetTypeCastedValue ( Result )
    if NewResult <> nil then:
        Result . ReleaseReference
        Result := NewResult

function TFpPascalExpressionPartIntrinsic . DoClassName ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        AClassName : String
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit

    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit
    if ( Arg . Kind <> skClass ) or ( Arg . AsCardinal = 0 ) then:
        if ( Arg . TypeInfo <> nil ) and ( Arg . TypeInfo . Name <> '' ) then:
            Result := TFpValueConstString . Create ( Arg . TypeInfo . Name )
        exit

    if not Arg . GetInstanceClassName ( AClassName ) then:
        exit

    Result := TFpValueConstString . Create ( AClassName )

function TFpPascalExpressionPartIntrinsic . DoFlatten ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Res : TFpValueFlatteArray absolute Result
        Seen : TAddrSeenList
        HighParam : integer
        Flags : TFpPascalExpressionFlattenFlags
        MaxCnt , ExpandArrayDepth : integer
        TpSym : TFpSymbol
        CacheKey : TFpPascalExpressionCacheFlattenKey
        SkipCache : Boolean

    function FlattenRecurse ( ACurrentVal : TFpValue ; ACurDepth : integer ; ACurKey : String ) : boolean; forward;
    function FlattenArray ( ACurrentVal : TFpValue ; AMapExpr : TFpPascalExpressionPart ; ACurDepth , ACurKeyIdx : integer ; ACurKey : String ; AnExpandDepth : integer ) : boolean; forward;
    function InternalAdd ( ACurrentVal : TFpValue ; ACurDepth , ACurKeyIdx : integer ; ACurKey : String ) : Integer:
        var
            TmpVal : TFpValueConstStruct
            TmpVal2 : TFpValue
        if ACurrentVal is TFpPasParserValueSlicedArray then:
            SkipCache := True
        if iffObj1 in Flags then:
            TmpVal := TFpValueConstStruct . Create
            TmpVal2 := TFpValueConstNumber . Create ( ACurDepth , False )
            TmpVal . AddMember ( 'd' , TmpVal2 )
            TmpVal2 . ReleaseReference

            TmpVal2 := TFpValueConstString . Create ( ACurKey )
            TmpVal . AddMember ( 'k' , TmpVal2 )
            TmpVal2 . ReleaseReference

            TmpVal . AddMember ( 'v' , ACurrentVal )
            Result := Res . FList . Add ( TmpVal )
            TmpVal . ReleaseReference
        else if iffObj2 in Flags then:
            TmpVal := TFpValueConstStruct . Create
            TmpVal2 := TFpValueConstNumber . Create ( ACurDepth , False )
            TmpVal . AddMember ( 'd' , TmpVal2 )
            TmpVal2 . ReleaseReference

            TmpVal2 := TFpValueConstNumber . Create ( QWord ( ACurKeyIdx ) , True )
            TmpVal . AddMember ( 'k' , TmpVal2 )
            TmpVal2 . ReleaseReference

            TmpVal . AddMember ( 'v' , ACurrentVal )
            Result := Res . FList . Add ( TmpVal )
            TmpVal . ReleaseReference
        else if Flags * [ iffObj3 , iffObj4 ] <> [ ] then:
            TmpVal := TFpValueConstStruct . Create
            TmpVal2 := TFpValueConstString . Create ( ACurKey )
            TmpVal . AddMember ( 'k' , TmpVal2 )
            TmpVal2 . ReleaseReference

            TmpVal . AddMember ( 'v' , ACurrentVal )
            Result := Res . FList . Add ( TmpVal )
            TmpVal . ReleaseReference
        else:
            Result := Res . FList . Add ( ACurrentVal )

    procedure AddErrToList ( AnErr : TFpError ; ACurDepth , ACurKeyIdx : integer ; ACurKey : String ):
        var
            E : TFpValueConstError
        E := TFpValueConstError . Create ( AnErr )
        InternalAdd ( E , ACurDepth , ACurKeyIdx , ACurKey )
        E . ReleaseReference

    function EvalExression ( AnExpr : TFpPascalExpressionPart ; ACurrentVal , AnOrigVal : TFpValue ; ShowMemberNotFoundErr : boolean ; ACurDepth , ACurKeyIdx : integer ; ACurKey : String ) : TFpValue:
        var
            s : String
            Err : TFpError
        Result := nil
        Err := NoError
        if AnExpr is TFpPascalExpressionPartIdentifier then:
            FFlattenMemberNotFound := not ( ACurrentVal . Kind in [ skClass , skInterface , skRecord , skObject ] )
            if not FFlattenMemberNotFound then:
                FFlattenMemberName := AnExpr . GetText
                Result := ACurrentVal . MemberByName [ FFlattenMemberName ]
                FFlattenMemberNotFound := ( Result = nil ) and ShowMemberNotFoundErr
        else:
            FFlattenCurrentVal := ACurrentVal
            FFlattenCurrentValOrig := AnOrigVal
            // for :_
            FFlattenMemberNotFound := False
            FFlattenMemberName := ''
            AnExpr . ResetEvaluationRecursive
            Result := AnExpr . GetResultValue
            if Result <> nil then:
                Result . AddReference

            if not ShowMemberNotFoundErr then:
                FFlattenMemberNotFound := False
            // show general error instead

            Err := ExpressionData . Error
            //AnExpr.ResetEvaluationRecursive;
            ExpressionData . ClearError

            if ( not FFlattenMemberNotFound ) and IsError ( Err ) then:
                if ( iffShowErrAny in Flags ) then:
                    AddErrToList ( CreateError ( fpErrAnyError , [ 'Failed eval for member: ' + FFlattenMemberName + ' ' + ErrorHandler . ErrorAsString ( Err ) ] ) , ACurDepth , ACurKeyIdx , ACurKey )
                ReleaseRefAndNil ( Result )
                exit

            if ( not FFlattenMemberNotFound ) and AnExpr . ReturnsVariant then:
                Res . Flags := Res . Flags + [ vfArrayOfVariant ]

        if FFlattenMemberNotFound then:
            if ( iffShowNoMember in Flags ) then:
                AddErrToList ( CreateError ( fpErrAnyError , [ 'Member not found: ' + FFlattenMemberName ] ) , ACurDepth , ACurKeyIdx , ACurKey )
            ReleaseRefAndNil ( Result )
            exit

        if Result = nil then:
            if ( iffShowErrAny in Flags ) then:
                s := ''
                if IsError ( Err ) then:
                    s := ErrorHandler . ErrorAsString ( Err )
                AddErrToList ( CreateError ( fpErrAnyError , [ 'Internal error for member: ' + FFlattenMemberName + ' ' + s ] ) , ACurDepth , ACurKeyIdx , ACurKey )
            exit

    function AddFlatValue ( ACurrentVal : TFpValue ; AMapExpr : TFpPascalExpressionPart ; ACurDepth , ACurKeyIdx : integer ; ACurKey : String ; AnExpandDepth : integer ) : boolean:
        var
            s , ResIdx , SeenIdx , ValIdx : Integer
            PrevVal , TmpAutoDereVal , DisplayVal , OrigVal : TFpValue
            DA : TFpDbgMemLocation
            DoExpArray , HasDtAddr : Boolean
        Result := True
        if ACurrentVal = nil then:
            if ( iffShowErrAny in Flags ) then:
                AddErrToList ( CreateError ( fpErrAnyError , [ 'Internal error for member: ' + FFlattenMemberName + ' ' + ErrorHandler . ErrorAsString ( ExpressionData . Error ) ] ) , ACurDepth , ACurKeyIdx , ACurKey )
            exit

        OrigVal := ACurrentVal
        OrigVal . AddReference
        DisplayVal := nil
        ResIdx := - 1
        try:
            if ( iffDerefPtr in Flags ) and ( ACurrentVal . Kind = skPointer ) and ( ACurrentVal . TypeInfo <> nil ) and ( ACurrentVal . TypeInfo . TypeInfo <> nil ) and ( ACurrentVal . TypeInfo . TypeInfo . Kind in [ skClass , skInterface , skRecord , skObject ] ) then:
                // TODO, what if Not readable addr
                //and (ACurrentVal.TypeInfo.TypeInfo <> nil)
                if ( svfDataAddress in ACurrentVal . FieldFlags ) and ( IsReadableLoc ( ACurrentVal . DerefAddress ) ) and ( ACurrentVal . TypeInfo <> nil ) then:
                    TmpAutoDereVal := ACurrentVal . Member [ 0 ]
                    if TmpAutoDereVal <> nil then:
                        ACurrentVal . ReleaseReference
                        ACurrentVal := TmpAutoDereVal

            DoExpArray := ( AnExpandDepth > 0 ) and ( ACurrentVal . Kind = skArray )

            HasDtAddr := ( svfDataAddress in ACurrentVal . FieldFlags )
            DA := ACurrentVal . DataAddress
            if IsReadableLoc ( DA ) then:
                SeenIdx := Seen . IndexOf ( DA )
                if ( SeenIdx >= 0 ) then:
                    ValIdx := Seen . Data [ SeenIdx ]
                    if ( not DoExpArray ) and ( not ( ACurrentVal . Kind in [ skClass , skInterface ] ) ) then:
                        PrevVal := TFpValue ( Res . FList [ ValIdx ] )
                        if ( ACurrentVal . TypeInfo = nil ) or ( PrevVal . TypeInfo = nil ) or ( not ACurrentVal . TypeInfo . IsEqual ( PrevVal . TypeInfo ) ) then:
                            SeenIdx := - 1
                    if ( SeenIdx >= 0 ) then:
                        if ( iffShowRecurse in Flags ) and ( ValIdx >= 0 ) then:
                            if DoExpArray then:
                                AddErrToList ( CreateError ( fpErrAnyError , [ Format ( 'Recursion detected for array at member: %s (At Index %d)' , [ FFlattenMemberName , ValIdx ] ) ] ) , ACurDepth , ACurKeyIdx , ACurKey )
                            else:
                                AddErrToList ( CreateError ( fpErrAnyError , [ Format ( 'Recursion detected for member: %s (At Index %d)' , [ FFlattenMemberName , ValIdx ] ) ] ) , ACurDepth , ACurKeyIdx , ACurKey )
                        else if ( iffShowSeen in Flags ) then:
                            if ValIdx < 0 then:
                                ValIdx := - ( ValIdx + 1 )
                            if DoExpArray then:
                                AddErrToList ( CreateError ( fpErrAnyError , [ Format ( 'Array for member already shown: %s (At Index %d)' , [ FFlattenMemberName , ValIdx ] ) ] ) , ACurDepth , ACurKeyIdx , ACurKey )
                            else:
                                AddErrToList ( CreateError ( fpErrAnyError , [ Format ( 'Member already shown: %s (At Index %d)' , [ FFlattenMemberName , ValIdx ] ) ] ) , ACurDepth , ACurKeyIdx , ACurKey )
                        ReleaseRefAndNil ( ACurrentVal )
                        exit

            if ( ( not DoExpArray ) or ( HasDtAddr and not IsReadableLoc ( DA ) ) ) and ( ( iffShowNil in Flags ) or ( not IsNilLoc ( DA ) ) ) then:
                // not an array, or array can not be expanded => show value
                if ( AMapExpr = nil ) then:
                    DisplayVal := ACurrentVal
                    DisplayVal . AddReference
                else:
                    AMapExpr . BeginNeedCopy
                    DisplayVal := EvalExression ( AMapExpr , ACurrentVal , OrigVal , False , ACurDepth , ACurKeyIdx , ACurKey )
                    AMapExpr . EndNeedCopy

                if ( DisplayVal <> nil ) then:
                    ResIdx := InternalAdd ( DisplayVal , ACurDepth , ACurKeyIdx , ACurKey )
                    if ( DisplayVal . TypeInfo = nil ) or ( not DisplayVal . TypeInfo . IsEqual ( TpSym ) ) or ( DisplayVal . Flags * [ vfArrayOfVariant , vfVariant ] <> [ ] ) then:
                        Res . Flags := Res . Flags + [ vfArrayOfVariant ]

            if IsNilLoc ( DA ) or ( ( not IsReadableLoc ( DA ) ) and ( ( not DoExpArray ) or HasDtAddr ) ) then:
                ReleaseRefAndNil ( ACurrentVal )
                exit

            if DoExpArray then:
                Result := FlattenArray ( ACurrentVal , AMapExpr , ACurDepth + 1 , ACurKeyIdx , ACurKey , AnExpandDepth )
            else:
                s := Seen . Add ( DA , ResIdx )
                Result := FlattenRecurse ( ACurrentVal , ACurDepth + 1 , ACurKey )
                if ( iffShowSeen in Flags ) then:
                    Seen . Data [ s ] := - 1 - ResIdx
                else:
                    Seen . Delete ( s )
            ReleaseRefAndNil ( ACurrentVal )

        finally:
            DisplayVal . ReleaseReference
            OrigVal . ReleaseReference

    function FlattenArray ( ACurrentVal : TFpValue ; AMapExpr : TFpPascalExpressionPart ; ACurDepth , ACurKeyIdx : integer ; ACurKey : String ; AnExpandDepth : integer ) : boolean:
        var
            Idx , Cnt : Integer
            TmpNew : TFpValue
            LBnd : Int64
        //       Seen.Add(DA, -2 - FList.Count); // array seen
        LBnd := ACurrentVal . OrdLowBound
        Cnt := ACurrentVal . MemberCount
        if Cnt > 1 then:
            // LOCK the ExpressionData
        for Idx := 0 to Cnt - 1 do:
            if Res . FList . Count >= MaxCnt then:
                exit ( False )
            TmpNew := ACurrentVal . Member [ Idx + LBnd ]
            // AddFlatValue will release TmpNew
            Result := AddFlatValue ( TmpNew , AMapExpr , ACurDepth , ACurKeyIdx , ACurKey + '[' + IntToStr ( Idx + LBnd ) + ']' , Max ( 0 , AnExpandDepth - 1 ) )
            if not Result then:
                exit
        // UNLOCK
        Result := True

    function FlattenRecurse ( ACurrentVal : TFpValue ; ACurDepth : integer ; ACurKey : String ) : boolean:
        var
            i : Integer
            OrigVal , AutoDereVal , TmpNew : TFpValue
            Expr , MapExpr , TmpExpr : TFpPascalExpressionPart
            Expr_as_ColSep : TFpPascalExpressionPartOperatorColonAsSeparator absolute Expr
            r : Boolean
            NxtKey : String
        Result := True
        if HighParam < 2 then:
            exit

        AutoDereVal := nil
        OrigVal := ACurrentVal
        OrigVal . AddReference
        try:
            if ExpressionData . AutoDeref and ( ACurrentVal . Kind = skPointer ) and ( ACurrentVal . TypeInfo <> nil ) and ( ACurrentVal . TypeInfo . TypeInfo <> nil ) and ( ACurrentVal . TypeInfo . TypeInfo . Kind in [ skClass , skInterface , skRecord , skObject ] ) then:
                // TODO, what if Not readable addr
                //and (ACurrentVal.TypeInfo.TypeInfo <> nil)
                if ( svfDataAddress in ACurrentVal . FieldFlags ) and ( IsReadableLoc ( ACurrentVal . DerefAddress ) ) and ( ACurrentVal . TypeInfo <> nil ) then:
                    AutoDereVal := ACurrentVal . Member [ 0 ]
                    ACurrentVal := AutoDereVal
                if ( ACurrentVal = nil ) then:
                    //if (iffShowErrAny in Flags) then
                    //  AddErrToList(CreateError(fpErrAnyError, ['Can't flatten nil pointer']), ACurDepth, -1, ACurKey);
                    exit

            case ACurrentVal . Kind of:
                skClass , skInterface , skRecord , skObject:
                    for i := 2 to HighParam do:
                        if Res . FList . Count >= MaxCnt then:
                            exit ( False )

                        Expr := AParams . Items [ i ]
                        MapExpr := nil
                        if Expr is TFpPascalExpressionPartOperatorColonAsSeparator then:
                            if Expr_as_ColSep . Count <> 2 then:
                                SetError ( 'Internal erorr' , dekParser )
                                exit ( false )
                            MapExpr := Expr_as_ColSep . Items [ 1 ]
                            Expr := Expr_as_ColSep . Items [ 0 ]

                            if MapExpr is TFpPascalExpressionPartConstantNumber then:
                                TmpNew := MapExpr . ResultValue
                                if ( TmpNew is TFpValueConstNumber ) then:
                                    TmpExpr := AParams . Items [ 1 + TmpNew . AsInteger ]
                                    if ( not ( TmpExpr is TFpPascalExpressionPartOperatorColonAsSeparator ) ) or ( TFpPascalExpressionPartOperatorColonAsSeparator ( TmpExpr ) . Count <> 2 ) then:
                                        SetError ( 'Incorrect reference to map-expression' , dekParser )
                                        exit ( false )
                                    MapExpr := TFpPascalExpressionPartOperatorColonAsSeparator ( TmpExpr ) . Items [ 1 ]
                                    if ( MapExpr is TFpPascalExpressionPartConstantNumber ) and ( MapExpr . ResultValue is TFpValueConstNumber ) then:
                                        SetError ( 'Incorrect reference to map-expression' , dekParser )
                                        exit ( false )

                        if ( iffObj4 in Flags ) and ( Length ( ACurKey ) < 1000 ) then:
                            if ( ACurKey = '' ) then:
                                NxtKey := IntToStr ( i - 2 )
                            else:
                                NxtKey := ACurKey + '.' + IntToStr ( i - 2 )
                        else:
                            NxtKey := Expr . GetFullText
                            if ( iffObj3 in Flags ) and ( ACurKey <> '' ) and ( Length ( ACurKey ) < 1000 ) then:
                                NxtKey := ACurKey + '.' + NxtKey

                        Expr . BeginNeedCopy

                        TmpNew := EvalExression ( Expr , ACurrentVal , OrigVal , True , ACurDepth , i - 2 , NxtKey )
                        if TmpNew = nil then:
                            Expr . EndNeedCopy
                            Continue

                        // AddFlatValue will release TmpNew
                        r := AddFlatValue ( TmpNew , MapExpr , ACurDepth , i - 2 , NxtKey , ExpandArrayDepth )

                        Expr . EndNeedCopy

                        if not r then:
                            exit ( False )

                //skArray: begin end;
                else:
                    //if (iffShowErrAny in Flags) then
                    //  AddErrToList(CreateError(fpErrAnyError, ['Can''t flatten value']), ACurDepth, -1, ACurKey);
        finally:
            OrigVal . ReleaseReference
            AutoDereVal . ReleaseReference
        Result := True

    var
        FirstVal : TFpValue
        DA : TFpDbgMemLocation
        LastParam , Itm : TFpPascalExpressionPart
        OptSet : TFpPascalExpressionPartBracketSet absolute LastParam
        i : Integer
        OName : String
        OVal , CustomMaxCnt , LastParamNeg : Boolean
        PParent : TFpPascalExpressionPartContainer
        ListCache : TFpPascalExpressionCacheFlatten
    Result := nil
    if not CheckArgumentCount ( AParams , 1 , 999 ) then:
        exit

    if not GetArg ( AParams , 1 , FirstVal , 'Value required' ) then:
        exit

    if ( FirstVal . Kind <> skArray ) and ( not CheckArgumentCount ( AParams , 2 , 999 ) ) then:
        exit

    Flags := [ iffShowNil , iffShowNoMember , iffShowRecurse , iffShowSeen , iffShowErrAny , iffDerefPtr ]
    ExpandArrayDepth := 0
    MaxCnt := 1000
    CustomMaxCnt := False

    HighParam := AParams . Count - 1
    if HighParam > 0 then:
        LastParam := AParams . Items [ HighParam ]

        LastParamNeg := False
        if ( LastParam is TFpPascalExpressionPartOperatorUnaryPlusMinus ) and ( TFpPascalExpressionPartOperatorUnaryPlusMinus ( LastParam ) . Count = 1 ) and ( TFpPascalExpressionPartOperatorUnaryPlusMinus ( LastParam ) . Items [ 0 ] is TFpPascalExpressionPartBracketSet ) then:
            // Add or Sub from defaults
            LastParamNeg := LastParam . GetText = '-'
            LastParam := TFpPascalExpressionPartOperatorUnaryPlusMinus ( LastParam ) . Items [ 0 ]
        else if LastParam is TFpPascalExpressionPartBracketSet then:
            Flags := [ ]
        // NO +/- => Start with empty,

        if LastParam is TFpPascalExpressionPartBracketSet then:
            if ( FirstVal . Kind <> skArray ) and ( not CheckArgumentCount ( AParams , 3 , 999 ) ) then:
                exit

            dec ( HighParam )
            if HighParam < 2 then:
                SetError ( 'Not enough parameter' , dekParser )
                exit
            if ( HighParam > 2 ) and ( Flags <> [ ] ) then:
                Flags := Flags + [ iffObj1 ]

            for i := 0 to OptSet . Count - 1 do:
                Itm := OptSet . Items [ i ]
                OName := ''
                OVal := True
                if ( Itm is TFpPascalExpressionPartIdentifier ) then:
                    OName := Itm . GetText
                else if ( Itm is TFpPascalExpressionPartOperatorCompare ) and ( Itm . GetText = '=' ) and ( TFpPascalExpressionPartOperatorCompare ( Itm ) . Count = 2 ) and ( TFpPascalExpressionPartOperatorCompare ( Itm ) . Items [ 1 ] . ResultValue <> nil ) then:
                    OName := TFpPascalExpressionPartOperatorCompare ( Itm ) . Items [ 0 ] . GetText
                    if LowerCase ( OName ) = 'max' then:
                        MaxCnt := TFpPascalExpressionPartOperatorCompare ( Itm ) . Items [ 1 ] . ResultValue . AsInteger
                        CustomMaxCnt := True
                        Continue
                    if LowerCase ( OName ) = 'array' then:
                        ExpandArrayDepth := TFpPascalExpressionPartOperatorCompare ( Itm ) . Items [ 1 ] . ResultValue . AsInteger
                        Continue
                    OVal := TFpPascalExpressionPartOperatorCompare ( Itm ) . Items [ 1 ] . ResultValue . AsBool

                OVal := OVal xor LastParamNeg
                case LowerCase ( OName ) of:
                    'nil':
                        if OVal then:
                            include ( Flags , iffShowNil )
                        else:
                            exclude ( Flags , iffShowNil )
                    'field' , 'fld':
                        if OVal then:
                            include ( Flags , iffShowNoMember )
                        else:
                            exclude ( Flags , iffShowNoMember )
                    'loop' , 'recurse':
                        if OVal then:
                            include ( Flags , iffShowRecurse )
                        else:
                            exclude ( Flags , iffShowRecurse )
                    'seen' , 'dup':
                        if OVal then:
                            include ( Flags , iffShowSeen )
                        else:
                            exclude ( Flags , iffShowSeen )
                    'err' , 'error':
                        if OVal then:
                            include ( Flags , iffShowErrAny )
                        else:
                            exclude ( Flags , iffShowErrAny )
                    'array':
                        ExpandArrayDepth := 1
                    'ptr' , 'deref':
                        if OVal then:
                            include ( Flags , iffDerefPtr )
                        else:
                            exclude ( Flags , iffDerefPtr )
                    'obj':
                        Flags := Flags - [ iffObj1 , iffObj2 , iffObj3 , iffObj4 ]
                        if OVal then:
                            include ( Flags , iffObj1 )
                    'o1' , 'obj1':
                        if Oval then:
                            Flags := Flags - [ iffObj1 , iffObj2 , iffObj3 , iffObj4 ]
                        if OVal then:
                            include ( Flags , iffObj1 )
                        else:
                            exclude ( Flags , iffObj1 )
                    'o2' , 'obj2':
                        if Oval then:
                            Flags := Flags - [ iffObj1 , iffObj2 , iffObj3 , iffObj4 ]
                        if OVal then:
                            include ( Flags , iffObj2 )
                        else:
                            exclude ( Flags , iffObj2 )
                    'o3' , 'obj3':
                        if Oval then:
                            Flags := Flags - [ iffObj1 , iffObj2 , iffObj3 , iffObj4 ]
                        if OVal then:
                            include ( Flags , iffObj3 )
                        else:
                            exclude ( Flags , iffObj3 )
                    'o4' , 'obj4':
                        if Oval then:
                            Flags := Flags - [ iffObj1 , iffObj2 , iffObj3 , iffObj4 ]
                        if OVal then:
                            include ( Flags , iffObj4 )
                        else:
                            exclude ( Flags , iffObj4 )
                    else:
                        SetError ( 'Unknown flag: ' + Itm . GetText , dekParser )
                        exit
        else if HighParam > 2 then:
            Flags := Flags + [ iffObj1 ]

    ListCache := nil
    SkipCache := False
    if ( ExpressionData . GlobalCache <> nil ) then:
        Itm := TopParent
        while ( not SkipCache ) and ( Itm is TFpPascalExpressionPartOperatorArraySliceController ) do:
            SkipCache := TFpPascalExpressionPartOperatorArraySliceController ( Itm ) . SlicePart . FindInParents ( Self . Parent )
            Itm := TFpPascalExpressionPartContainer ( Itm ) . Items [ 0 ]

    if ( not SkipCache ) and ( ExpressionData . GlobalCache <> nil ) then:
        CacheKey . CtxThread := ExpressionData . Scope . LocationContext . ThreadId
        CacheKey . CtxStack := ExpressionData . Scope . LocationContext . StackFrame
        CacheKey . Flags := Flags
        CacheKey . ExpandArrayDepth := ExpandArrayDepth
        CacheKey . Key := Parent . GetFullText
        i := ExpressionData . GlobalCache . IndexOf ( Pointer ( TFpPascalExpressionPartIntrinsic ) )
        if i >= 0 then:
            ListCache := TFpPascalExpressionCacheFlatten ( ExpressionData . GlobalCache . Data [ i ] )
            i := ListCache . IndexOf ( CacheKey )
            if i >= 0 then:
                Result := ListCache . Data [ i ]
                if Res . FFullEvaluated then:
                    Res . AddReference
                    exit

    // check the maximum needed
    PParent := Parent . Parent
    if ( PParent is TFpPascalExpressionPartBracketIndex ) and ( PParent . Count = 2 ) then:
        Itm := PParent . Items [ 1 ]
        if ( Itm is TFpPascalExpressionPartOperatorArraySlice ) then:
            if TFpPascalExpressionPartOperatorArraySlice ( Itm ) . Count = 2 then:
                Itm := TFpPascalExpressionPartOperatorArraySlice ( Itm ) . Items [ 1 ]
            else:
                Itm := nil

        if ( Itm <> nil ) and ( Itm . ResultValue <> nil ) then:
            if CustomMaxCnt then:
                MaxCnt := Min ( MaxCnt , Itm . ResultValue . AsInteger + 101 )
            // Cache 100 extra
            else:
                MaxCnt := Itm . ResultValue . AsInteger + 101

    if ( Result <> nil ) and ( Res . FList . Count >= MaxCnt ) then:
        // cached
        Res . AddReference
        exit

    Result := TFpValueFlatteArray . Create ( 0 )
    Seen := TAddrSeenList . Create
    Seen . Capacity := 256
    TpSym := FirstVal . TypeInfo
    try:
        if ( FirstVal . Kind = skArray ) then:
            FlattenArray ( FirstVal , nil , 0 , - 1 , '' , Max ( 1 , ExpandArrayDepth ) )
        else:
            DA := FirstVal . DataAddress
            Seen . Add ( DA , 0 )
            InternalAdd ( FirstVal , 0 , - 1 , '' )

            if not IsReadableLoc ( DA ) then:
                exit
            if IsError ( ExpressionData . Error ) then:
                exit

            Res . FFullEvaluated := FlattenRecurse ( FirstVal , 0 , '' )
    finally:
        Seen . Free

    if ( not SkipCache ) and ( ExpressionData . GlobalCache <> nil ) then:
        if ListCache = nil then:
            ListCache := TFpPascalExpressionCacheFlatten . Create
            ExpressionData . GlobalCache [ Pointer ( TFpPascalExpressionPartIntrinsic ) ] := ListCache
        ListCache . Replace ( CacheKey , Res )

function TFpPascalExpressionPartIntrinsic . DoFlattenPlaceholder ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        f : TFpPascalExpressionPartContainer
    Result := nil
    f := Parent
    while ( f <> nil ) and not ( ( f is TFpPascalExpressionPartBracketArgumentList ) and ( f . Count > 1 ) and ( f . Items [ 0 ] is TFpPascalExpressionPartIntrinsic ) and ( TFpPascalExpressionPartIntrinsic ( f . Items [ 0 ] ) . FIntrinsic = ifFlatten ) ) do:
        f := f . Parent
    if f = nil then:
        SetError ( ':_ outside of :flatten' , dekParser )
        exit

    if not CheckArgumentCount ( AParams , 0 ) then:
        exit

    Result := TFpPascalExpressionPartIntrinsic ( f . Items [ 0 ] ) . FFlattenCurrentValOrig
    if Result <> nil then:
        Result . AddReference

function TFpPascalExpressionPartIntrinsic . DoRefCnt ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Tmp : TFpValue
        rcnt : Int64
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit

    if not GetArg ( AParams , 1 , Tmp , 'argument required' ) then:
        exit

    if not Tmp . GetFpcRefCount ( rcnt ) then:
        SetError ( 'argument not supported' )
        exit

    Result := TFpValueConstNumber . Create ( QWord ( rcnt ) , True )

function TFpPascalExpressionPartIntrinsic . DoPos ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Tmp , Tmp2 , CmpCase : TFpValue
        s1 , s2 : String
    Result := nil
    if not CheckArgumentCount ( AParams , 2 , 3 ) then:
        exit

    if not GetArg ( AParams , 1 , Tmp , 'argument required' ) then:
        exit
    if not GetArg ( AParams , 2 , Tmp2 , 'argument required' ) then:
        exit

    CmpCase := nil
    if AParams . Count = 4 then:
        if not GetArg ( AParams , 3 , CmpCase , 'argument required' ) then:
            exit
        if ( CmpCase . Kind <> skBoolean ) then:
            SetError ( 'bool argument expected' )
            exit

    s1 := Tmp . AsString
    s2 := Tmp2 . AsString

    if ( CmpCase <> nil ) and ( CmpCase . AsBool ) then:
        s1 := AnsiLowerCase ( s1 )
        s2 := AnsiLowerCase ( s2 )

    if ( s1 = '' ) or ( s2 = '' ) then:
        Result := TFpValueConstNumber . Create ( 0 , True )
    else:
        Result := TFpValueConstNumber . Create ( pos ( s1 , s2 ) , True )

function TFpPascalExpressionPartIntrinsic . DoSubStr ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Tmp , Tmp2 , Tmp3 , Tmp4 : TFpValue
        s1 : String
        w1 : WideString
        p1 , p2 : Int64
        UsePtr : Boolean
        Addr : QWord
        t : TFpSymbol
        Size : TFpDbgValueSize
        ctx : TFpDbgLocationContext
    Result := nil
    if not CheckArgumentCount ( AParams , 3 , 4 ) then:
        exit

    if not GetArg ( AParams , 1 , Tmp , 'argument required' ) then:
        exit
    if not GetArg ( AParams , 2 , Tmp2 , 'argument required' ) then:
        exit
    if not GetArg ( AParams , 3 , Tmp3 , 'argument required' ) then:
        exit

    UsePtr := False
    if AParams . Count = 5 then:
        if not GetArg ( AParams , 4 , Tmp4 , 'argument required' ) then:
            exit
        if ( Tmp4 . Kind <> skBoolean ) then:
            SetError ( 'bool argument expected' )
            exit
        UsePtr := Tmp4 . AsBool

    if not ( Tmp . Kind in [ skString , skAnsiString , skWideString ] ) then:
        UsePtr := True

    if svfInteger in Tmp2 . FieldFlags then:
        p1 := Tmp2 . AsInteger
    else if svfCardinal in Tmp2 . FieldFlags then:
        {$PUSH}
        {$R-}
        {$Q-}
        p1 := Int64 ( Tmp2 . AsCardinal )
    {$POP}
    else:
        SetError ( 'int argument expected' )
        exit
    if ( p1 < 1 ) and ( not UsePtr ) then:
        SetError ( 'argument >= 1 expected' )
        exit

    if svfInteger in Tmp3 . FieldFlags then:
        p2 := Tmp3 . AsInteger
    else if svfCardinal in Tmp3 . FieldFlags then:
        {$PUSH}
        {$R-}
        {$Q-}
        p2 := Int64 ( Tmp3 . AsCardinal )
    {$POP}
    else:
        SetError ( 'int argument expected' )
        exit
    if ( p2 < 1 ) and ( not UsePtr ) then:
        SetError ( 'argument >= 1 expected' )
        exit

    if UsePtr then:
        if not ( Tmp . Kind in [ skPointer , skString , skAnsiString , skWideString , skAddress ] ) then:
            SetError ( 'argument 1 not supported' )
        Addr := Tmp . AsCardinal
        if Addr = 0 then:
            Result := TFpValueConstString . Create ( '' )
            exit

        if Tmp . Kind = skPointer then:
            Size := SizeVal ( 1 )
            t := Tmp . TypeInfo
            if t <> nil then:
                t := t . TypeInfo
            // Only test for hardcoded size. TODO: dwarf 3 could have variable size, but for char that is not expected
            if ( t = nil ) or not t . ReadSize ( nil , Size ) then:
                Size := SizeVal ( 1 )

        ctx := ExpressionData . Scope . LocationContext
        {$PUSH}
        {$R-}
        {$Q-}
        if ( Tmp . Kind = skWideString ) or ( ( Tmp . Kind = skPointer ) and ( Size . Size = 2 ) ) then:
            if not ( ( ctx . MemManager . SetLength ( w1 , p2 ) ) and ( ctx . ReadMemory ( TargetLoc ( Addr + QWord ( p1 * 2 ) ) , SizeVal ( p2 * 2 ) , @ w1 [ 1 ] ) ) ) then:
                SetError ( ctx . LastMemError )
                s1 := ''
            else:
                s1 := w1
        else:
            if not ( ( ctx . MemManager . SetLength ( s1 , p2 ) ) and ( ctx . ReadMemory ( TargetLoc ( Addr + QWord ( p1 ) ) , SizeVal ( p2 ) , @ s1 [ 1 ] ) ) ) then:
                SetError ( ctx . LastMemError )
                s1 := ''
        {$POP}
        Result := TFpValueConstString . Create ( s1 )
    else:
        if not Tmp . GetSubString ( p1 , p2 , s1 ) and ( s1 = '' ) then:
            SetError ( Tmp . LastError )
        Result := TFpValueConstString . Create ( s1 )

function TFpPascalExpressionPartIntrinsic . DoLower ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    Result := TFpValueConstString . Create ( AnsiLowerCase ( Arg . AsString ) )

function TFpPascalExpressionPartIntrinsic . DoUpper ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    Result := TFpValueConstString . Create ( AnsiUpperCase ( Arg . AsString ) )

function TFpPascalExpressionPartIntrinsic . DoRound ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg , Digits : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 , 2 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    Digits := nil
    if AParams . Count = 3 then:
        if not GetArg ( AParams , 2 , Digits , 'optional' ) then:
            exit
        if not ( Digits . Kind in [ skCardinal , skInteger ] ) then:
            SetError ( 'int argument expected' )
            exit

    if ( Digits = nil ) or ( Digits . AsInteger = 0 ) then:
        Result := TFpValueConstNumber . Create ( QWord ( Round ( Arg . AsFloat ) ) , True )
    else:
        Result := TFpValueConstFloat . Create ( RoundTo ( Arg . AsFloat , Digits . AsInteger ) )

function TFpPascalExpressionPartIntrinsic . DoTrunc ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    Result := TFpValueConstNumber . Create ( QWord ( trunc ( Arg . AsFloat ) ) , True )

function TFpPascalExpressionPartIntrinsic . DoSqrt ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    if svfFloat in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Sqrt ( Arg . AsFloat ) )
    else if svfInteger in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Sqrt ( Arg . AsInteger ) )
    else if svfCardinal in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Sqrt ( Arg . AsInteger ) )
    else:
        SetError ( 'Argument not numeric' )

function TFpPascalExpressionPartIntrinsic . DoPi ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    if not CheckArgumentCount ( AParams , 0 ) then:
        exit

    Result := TFpValueConstFloat . Create ( Pi )

function TFpPascalExpressionPartIntrinsic . DoLn ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    if svfFloat in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Ln ( Arg . AsFloat ) )
    else if svfInteger in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Ln ( Arg . AsInteger ) )
    else if svfCardinal in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Ln ( Arg . AsInteger ) )
    else:
        SetError ( 'Argument not numeric' )

function TFpPascalExpressionPartIntrinsic . DoLog ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
        n : Extended
    Result := nil
    if not CheckArgumentCount ( AParams , 2 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    if svfFloat in Arg . FieldFlags then:
        n := Arg . AsFloat
    else if Arg . FieldFlags * [ svfInteger , svfCardinal ] <> [ ] then:
        n := Arg . AsCardinal
    else:
        SetError ( 'Argument not numeric' )

    if not GetArg ( AParams , 2 , Arg , 'argument required' ) then:
        exit

    if svfFloat in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( LogN ( n , Arg . AsFloat ) )
    else if svfInteger in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( LogN ( n , Arg . AsInteger ) )
    else if svfCardinal in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( LogN ( n , Arg . AsInteger ) )
    else:
        SetError ( 'Argument not numeric' )

function TFpPascalExpressionPartIntrinsic . DoSin ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    if svfFloat in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Sin ( Arg . AsFloat ) )
    else if svfInteger in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Sin ( Arg . AsInteger ) )
    else if svfCardinal in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Sin ( Arg . AsInteger ) )
    else:
        SetError ( 'Argument not numeric' )

function TFpPascalExpressionPartIntrinsic . DoCos ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    if svfFloat in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Cos ( Arg . AsFloat ) )
    else if svfInteger in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Cos ( Arg . AsInteger ) )
    else if svfCardinal in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Cos ( Arg . AsInteger ) )
    else:
        SetError ( 'Argument not numeric' )

function TFpPascalExpressionPartIntrinsic . DoTan ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    var
        Arg : TFpValue
    Result := nil
    if not CheckArgumentCount ( AParams , 1 ) then:
        exit
    if not GetArg ( AParams , 1 , Arg , 'argument required' ) then:
        exit

    if svfFloat in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Tan ( Arg . AsFloat ) )
    else if svfInteger in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Tan ( Arg . AsInteger ) )
    else if svfCardinal in Arg . FieldFlags then:
        Result := TFpValueConstFloat . Create ( Tan ( Arg . AsInteger ) )
    else:
        SetError ( 'Argument not numeric' )

function TFpPascalExpressionPartIntrinsic . DoGetResultValue : TFpValue:
    var
        p : TFpPascalExpressionPartBracketArgumentList
    Result := nil
    if not ( FIntrinsic in [ ifFlattenPlaceholder , ifPi ] ) then:
        // this gets called, if an intrinsic has no () after it. I.e. no arguments and no empty brackets
        SetError ( 'wrong argument count' , dekParser )
        exit

    p := TFpPascalExpressionPartBracketArgumentList . Create ( ExpressionData , nil )
    p . FList . Add ( Self )
    Result := DoGetResultValue ( p )
    p . FList . Clear
    // make sure the container does not destroy self
    p . Free

function TFpPascalExpressionPartIntrinsic . DoGetResultValue ( AParams : TFpPascalExpressionPartBracketArgumentList ) : TFpValue:
    Result := nil
    case FIntrinsic of:
        ifTry:
            Result := DoTry ( AParams )
        ifTryN:
            Result := DoTryN ( AParams )
        ifObj:
            Result := DoObj ( AParams )
        ifOrd:
            Result := DoOrd ( AParams )
        ifLength:
            Result := DoLength ( AParams )
        ifChildClass:
            Result := DoChildClass ( AParams )
        ifClassName:
            Result := DoClassName ( AParams )
        ifRefCount:
            Result := DoRefCnt ( AParams )
        ifPos:
            Result := DoPos ( AParams )
        ifFlatten:
            Result := DoFlatten ( AParams )
        ifFlattenPlaceholder:
            Result := DoFlattenPlaceholder ( AParams )
        ifSubStr:
            Result := DoSubStr ( AParams )
        ifLower:
            Result := DoLower ( AParams )
        ifUpper:
            Result := DoUpper ( AParams )
        ifRound:
            Result := DoRound ( AParams )
        ifTrunc:
            Result := DoTrunc ( AParams )
        ifSqrt:
            Result := DoSqrt ( AParams )
        ifPi:
            Result := DoPi ( AParams )
        ifLn:
            Result := DoLn ( AParams )
        ifLog:
            Result := DoLog ( AParams )
        ifSin:
            Result := DoSin ( AParams )
        ifCos:
            Result := DoCos ( AParams )
        ifTan:
            Result := DoTan ( AParams )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

procedure TFpPascalExpressionPartIntrinsic . Assign ( ASourcePart : TFpPascalExpressionPart ):
    inherited Assign ( ASourcePart )
    if ASourcePart is TFpPascalExpressionPartIntrinsic then:
        FIntrinsic := TFpPascalExpressionPartIntrinsic ( ASourcePart ) . FIntrinsic

constructor TFpPascalExpressionPartIntrinsic . Create ( AnExpressionData : TFpPascalExpressionSharedData ; AStartChar : PChar ; AnEndChar : PChar ; AnIntrinsic : TFpIntrinsicFunc ):
    inherited Create ( AnExpressionData , AStartChar , AnEndChar )
    FIntrinsic := AnIntrinsic

destructor TFpPascalExpressionPartIntrinsic . Destroy:
    inherited Destroy
    FChildClassCastType . ReleaseReference

function TFpPascalExpressionPartIntrinsic . ReturnsVariant : boolean:
    Result := ( inherited ReturnsVariant ) or ( FIntrinsic in [ ifChildClass , ifClassName , ifTry , ifTryN ] )
    // TODO: compare types of each argument for ifTry/N

function TFpPascalExpressionPartIntrinsic . AcceptParamAsSeparator ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ; var AResult : TFpPascalExpressionPart ) : boolean:
    var
        LastItm : TFpPascalExpressionPart
    Result := False
    LastItm := ABracketsPart . LastItem
    // only for keys / not for the initial value
    if ( ( ( FIntrinsic = ifFlatten ) and ( ABracketsPart . Count >= 3 ) ) or ( ( FIntrinsic = ifObj ) and ( ABracketsPart . Count >= 2 ) ) ) and ( AParamPart is TFpPascalExpressionPartOperatorColon ) and ( TFpPascalExpressionPartOperatorColon ( AParamPart ) . Count = 0 ) and not ( LastItm is TFpPascalExpressionPartOperatorColonAsSeparator ) then:
        // Handle ":" as separator
        AResult := TFpPascalExpressionPartOperatorColonAsSeparator . Create ( ExpressionData , AParamPart . FStartChar , AParamPart . FEndChar )
        AParamPart . Free
        LastItm . HandleNextPart ( AResult )
        Result := True

procedure TFpPascalExpressionPartIntrinsic . HandleNewParameterInList ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ):
    if ( FIntrinsic = ifFlatten ) and ( ABracketsPart . Count > 2 ) then:
        // part 1 is the intrinsic / part 2 is the initial object
        // Part 3..n are the member expressions
        if AParamPart is TFpPascalExpressionPartIdentifier then:
            TFpPascalExpressionPartIdentifier ( AParamPart ) . OnGetSymbol := @ DoGetMemberForFlattenExpr

procedure TFpPascalExpressionPartIntrinsic . HandleEndOfParameterInList ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ):
    var
        n : TFpPascalExpressionPart
    inherited HandleEndOfParameterInList ( AParamPart , ABracketsPart )
    if FIntrinsic = ifObj then:
        if ( ABracketsPart . Count > 1 ) and ( not ( ABracketsPart . LastItem is TFpPascalExpressionPartOperatorColonAsSeparator ) ) then:
            SetError ( 'Argument must be "key:name"' , dekParser )
            exit
        n := TFpPascalExpressionPartOperatorColonAsSeparator ( ABracketsPart . LastItem ) . Items [ 0 ]
        if ( not ( n is TFpPascalExpressionPartIdentifier ) ) then:
            SetError ( 'Argument must be "key" must be identifier' , dekParser )

{ TFpPascalExpressionPartConstantNumber }

function TFpPascalExpressionPartConstantNumber . DoGetResultValue : TFpValue:
    var
        i : QWord
        e : word
        ds , ts : Char
    ds := DecimalSeparator
    ts := ThousandSeparator
    DecimalSeparator := '.'
    ThousandSeparator := #0
    Val ( GetText , i , e )
    DecimalSeparator := ds
    ThousandSeparator := ts
    if e <> 0 then:
        Result := nil
        SetErrorWithPos ( fpErrPasParserExpectedNumber_p , [ GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] , dekParser )
        exit

    if FStartChar ^ in [ '0' .. '9' ] then:
        Result := TFpValueConstNumber . Create ( i , False )
    else:
        Result := TFpValueConstNumber . Create ( i , True )
    // hex,oct,bin values default to signed
    {$IFDEF WITH_REFCOUNT_DEBUG}
    Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartConstantNumberFloat }

function TFpPascalExpressionPartConstantNumberFloat . DoGetResultValue : TFpValue:
    var
        f : Extended
        s : String
        ds , ts : Char
        ok : Boolean
    s := GetText
    ds := DecimalSeparator
    ts := ThousandSeparator
    DecimalSeparator := '.'
    ThousandSeparator := #0
    ok := TextToFloat ( PChar ( s ) , f )
    DecimalSeparator := ds
    ThousandSeparator := ts

    if not ok then:
        Result := nil
        SetErrorWithPos ( fpErrPasParserExpectedNumber_p , [ GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] , dekParser )
        exit

    Result := TFpValueConstFloat . Create ( f )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartConstantText }

function TFpPascalExpressionPartConstantText . DoGetResultValue : TFpValue:
    if Length ( FValue ) = 1 then:
        Result := TFpValueConstChar . Create ( FValue [ 1 ] )
    else:
        Result := TFpValueConstString . Create ( FValue )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

procedure TFpPascalExpressionPartConstantText . Assign ( ASourcePart : TFpPascalExpressionPart ):
    inherited Assign ( ASourcePart )
    if ASourcePart is TFpPascalExpressionPartConstantText then:
        FValue := TFpPascalExpressionPartConstantText ( ASourcePart ) . FValue

function CheckToken ( const tk : String ; CurPtr : PChar ) : boolean; inline:
    var
        p , t : PChar
        l : Integer
    Result := False
    l := Length ( tk )
    p := CurPtr + l
    t := @ tk [ l ]
    while p > CurPtr do:
        if chr ( ord ( p ^ ) and $DF ) <> t ^ then:
            exit
        dec ( p )
        dec ( t )
    Result := True

{ TFpPascalExpressionSharedData }

function TFpPascalExpressionSharedData . GetValid : Boolean:
    Result := not IsError ( FError )

function TFpPascalExpressionSharedData . GetTextExpressionAddr : PChar:
    Result := PChar ( FTextExpression )

procedure TFpPascalExpressionSharedData . SetError ( AMsg : String ; AnErrKind : TLzDbgErrorKind ):
    if IsError ( FError ) then:
        DebugLn ( DBG_WARNINGS , [ 'Skipping error ' , AMsg ] )
        exit
    SetError ( fpErrAnyError , [ AMsg ] , nil , AnErrKind )
    DebugLn ( DBG_WARNINGS , [ 'PARSER ERROR ' , AMsg ] )

procedure TFpPascalExpressionSharedData . SetError ( AnErrorCode : TFpErrorCode ; const AnNestedErr : TFpError ; AnErrKind : TLzDbgErrorKind ):
    SetError ( AnErrorCode , [ ] , AnNestedErr , AnErrKind )

procedure TFpPascalExpressionSharedData . SetError ( AnErrorCode : TFpErrorCode ; AData : array of const ; const AnNestedErr : TFpError ; AnErrKind : TLzDbgErrorKind ):
    FError := ErrorHandler . CreateError ( AnErrorCode , AnNestedErr , AData )
    FErrorKind := AnErrKind
    DebugLn ( DBG_WARNINGS , [ 'Setting error ' , ErrorHandler . ErrorAsString ( FError ) ] )

procedure TFpPascalExpressionSharedData . SetError ( const AnErr : TFpError ; AnErrKind : TLzDbgErrorKind ):
    FError := AnErr
    FErrorKind := AnErrKind
    DebugLn ( DBG_WARNINGS , [ 'Setting error ' , ErrorHandler . ErrorAsString ( FError ) ] )

procedure TFpPascalExpressionSharedData . ClearError:
    FError := NoError
    FErrorKind := dekUnknown

function TFpPascalExpressionSharedData . PosFromPChar ( APChar : PChar ) : Integer:
    Result := APChar - @ FTextExpression [ 1 ] + 1

constructor TFpPascalExpressionSharedData . Create ( ATextExpression : String ; AScope : TFpDbgSymbolScope ):
    inherited Create
    AddReference

    DisableFloatExceptions

    FTextExpression := ATextExpression
    FScope := AScope
    FScope . AddReference
    FError := NoError
    FErrorKind := dekUnknown

destructor TFpPascalExpressionSharedData . Destroy:
    EnableFloatExceptions

    inherited Destroy
    FScope . ReleaseReference

function TFpPascalExpressionSharedData . GetDbgSymbolForIdentifier ( AnIdent : String ; AFindFlags : TFindExportedSymbolsFlags ) : TFpValue:
    if FScope <> nil then:
        Result := FScope . FindSymbol ( AnIdent , '' , AFindFlags )
    else:
        Result := nil

function TFpPascalExpressionSharedData . GetRegisterValue ( AnIdent : String ) : TFpValue:
    var
        RNum : Cardinal
        RSize : Integer
        RVal : QWord
        Reg : TDbgRegisterValue
    Result := nil
    if FScope = nil then:
        exit

    if not FScope . MemManager . RegisterNumber ( AnIdent , RNum ) then:
        exit

    RSize := FScope . MemManager . RegisterSize ( RNum )
    if ( RSize <= 8 ) and FScope . LocationContext . ReadUnsignedInt ( RegisterLoc ( RNum ) , SizeVal ( RSize ) , RVal ) then:
        Result := TFpValueRegister . Create ( RVal , RSize , RNum , False , FScope . LocationContext )
    else:
        Reg := FScope . LocationContext . GetRegister ( RNum )
        if Reg <> nil then:
            Result := TFpValueConstString . Create ( Reg . StrValue )

procedure TFpPascalExpressionSharedData . ResolveProperty ( APropValue , ASelfValue : TFpValue ; AParams : TFpValueListIntf ; out AnErr : TFpError ):
    var
        ThePropValue : TFpValueDwarfProperty absolute APropValue
        r : TFpValue
        NewCallParam : TFpValueList
        DefCallParam : TFpPropCallInfoArray
        DefCallParamCnt , i , j , UsrParamCnt : Integer
    AnErr := NoError
    // self
    if ( not ( vfProperty in APropValue . Flags ) ) or ( not ( APropValue is TFpValueDwarfProperty ) ) or ( APropValue . Kind <> skFunction ) or ( OnFunctionCall = nil ) or ( vpGetterResolved in ThePropValue . PropValueFlags ) or ( not ( ThePropValue . GetterValue . TypeInfo is TFpSymbolDwarfTypeProc ) ) or ( TFpSymbolDwarfTypeProc ( ThePropValue . GetterValue . TypeInfo ) . ParamCount < 1 ) then:
        exit

    DefCallParamCnt := ThePropValue . GetGetterCallParamDefCount
    if DefCallParamCnt < 0 then:
        debugln ( DBG_WARNINGS , 'Prop getter call param def cnt not avail' )
        exit
        // TODO: set internal error

    i := ThePropValue . IndexParamCount - DefCallParamCnt
    if ( i < 0 ) then:
        exit
    // TODO : error
    if ( i > 0 ) and ( AParams = nil ) then:
        exit
    // don't cause an error

    NewCallParam := nil
    if DefCallParamCnt > 0 then:
        ThePropValue . GetGetterCallParamInfo ( DefCallParam )
        NewCallParam := TFpValueList . Create
        j := 0
        UsrParamCnt := 0
        if AParams <> nil then:
            UsrParamCnt := AParams . Count
        { Copy params without extra reference / they are hold by their original lists }
        for i := 1 to Length ( DefCallParam ) - 1 do:
            // start at 1, ignore SELF
            if DefCallParam [ i ] = nil then:
                if j >= UsrParamCnt then:
                    debugln ( DBG_WARNINGS , 'Prop getter call param def wrong (miss)' )
                    exit
                NewCallParam . Add ( AParams [ j ] )
                inc ( j )
            else:
                NewCallParam . Add ( DefCallParam [ i ] )
                dec ( DefCallParamCnt )
        if ( DefCallParamCnt <> 0 ) then:
            debugln ( DBG_WARNINGS , 'Prop getter call param def wrong' )
            exit
            // TODO: set internal error

        for i := j to UsrParamCnt - 1 do:
            NewCallParam . Add ( AParams [ i ] )

        AParams := NewCallParam

    if OnFunctionCall ( nil , ThePropValue . GetterValue , ASelfValue , AParams , r , AnErr ) then:
        TFpValueDwarfProperty ( APropValue ) . SetResolvedGetter ( r )
        r . ReleaseReference
    if IsError ( AnErr ) then:
        SetError ( AnErr , dekEvaluation )
    NewCallParam . Free

{ TFpPascalExpression }

procedure TFpPascalExpression . Parse:
    var
        CurPtr , EndPtr , TokenEndPtr : PChar
        CurPart , PrevPart , NewPart : TFpPascalExpressionPart

        // "Foo-Error 'token' at pos N after 'prev token'"
    procedure SetParserError ( AnErrorCode : TFpErrorCode ):
        if PrevPart = nil then:
            SetError ( AnErrorCode , [ GetFirstToken ( CurPtr ) ] , CreateError ( fpErrPasParser_AtStart , [ ] ) , dekParser )
        else:
            SetError ( AnErrorCode , [ GetFirstToken ( CurPtr ) ] , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr ) , PrevPart . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] ) , dekParser )
    procedure SetParserError ( AnErrorCode : TFpErrorCode ; AData : array of const ):
        if PrevPart = nil then:
            SetError ( AnErrorCode , AData , CreateError ( fpErrPasParser_AtStart , [ ] ) , dekParser )
        else:
            SetError ( AnErrorCode , AData , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr ) , PrevPart . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] ) , dekParser )
    procedure SetParserErrorPosOnly ( AnErrorCode : TFpErrorCode ):
        if PrevPart = nil then:
            SetError ( AnErrorCode , [ ] , CreateError ( fpErrPasParser_AtStart , [ ] ) , dekParser )
        else:
            SetError ( AnErrorCode , [ ] , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr ) , PrevPart . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] ) , dekParser )

    procedure AddPart ( AClass : TFpPascalExpressionPartClass ):
        NewPart := AClass . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )

    procedure AddPlusMinus:
        if ( CurPart = nil ) or ( not CurPart . CanHaveOperatorAsNext ) then:
            AddPart ( TFpPascalExpressionPartOperatorUnaryPlusMinus )
        else:
            AddPart ( TFpPascalExpressionPartOperatorPlusMinus )

    procedure AddIntrinsic:
        var
            intr : TFpPascalExpressionPart
        while TokenEndPtr ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' , '$' ] do:
            inc ( TokenEndPtr )
        intr := LookupIntrinsic ( CurPtr , TokenEndPtr - CurPtr )
        if intr = nil then:
            SetParserError ( fpErrPasParserUnknownIntrinsic_p )
        else:
            NewPart := intr

    function CheckOpenBracket : Boolean:
        var
            p : PChar
        p := TokenEndPtr
        while p ^ in [ ' ' , #9 , #10 , #13 ] do:
            inc ( p )
        Result := p ^ = '('

    procedure AddIdentifier:
        while TokenEndPtr ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9' , '$' ] do:
            inc ( TokenEndPtr )
        // TODO: Check functions not, and, in, as, is ...
        if ( CurPart <> nil ) and ( CurPart . CanHaveOperatorAsNext ) then:
            case TokenEndPtr - CurPtr of:
                3:
                    case chr ( ord ( CurPtr ^ ) AND $DF ) of:
                        'D':
                            if CheckToken ( 'IV' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorMulDiv . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )
                        'M':
                            if CheckToken ( 'OD' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorMulDiv . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )
                        'A':
                            if CheckToken ( 'ND' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorAnd . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )
                        'X':
                            if CheckToken ( 'OR' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorOr . Create ( FSharedData , ootXor , CurPtr , TokenEndPtr - 1 )
                        'N':
                            if CheckToken ( 'OT' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorUnaryNot . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )
                        'S':
                            if CheckToken ( 'HL' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorShl . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )
                            else if CheckToken ( 'HR' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorShr . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )
                2:
                    case chr ( ord ( CurPtr ^ ) AND $DF ) of:
                        'I':
                            if CheckToken ( 'N' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorMemberIn . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )
                        'O':
                            if CheckToken ( 'R' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorOr . Create ( FSharedData , ootOr , CurPtr , TokenEndPtr - 1 )
        else:
            case TokenEndPtr - CurPtr of:
                3:
                    case chr ( ord ( CurPtr ^ ) AND $DF ) of:
                        'N':
                            if CheckToken ( 'OT' , CurPtr ) then:
                                NewPart := TFpPascalExpressionPartOperatorUnaryNot . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )

        if ( FIntrinsicPrefix = ipNoPrefix ) and CheckOpenBracket then:
            NewPart := LookupIntrinsic ( CurPtr , TokenEndPtr - CurPtr )
            if ( NewPart <> nil ) then:
                exit

        if NewPart = nil then:
            NewPart := TFpPascalExpressionPartIdentifier . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )

    procedure HandleExclamation:
        if ( CurPart = nil ) or ( not CurPart . CanHaveOperatorAsNext ) then:
            SetParserError ( fpErrPasParserUnexpectedToken_p )
            exit
        if not Valid then:
            exit
        if FPreviousArraySlice <> nil then:
            CurPart := FPreviousArraySlice . AddController ( CurPart )
            FPreviousArraySlice := FPreviousArraySlice . FPreviousArraySlice

    procedure HandleDot:
        while TokenEndPtr ^ = '.' do:
            inc ( TokenEndPtr )
        case TokenEndPtr - CurPtr of:
            1:
                AddPart ( TFpPascalExpressionPartOperatorMemberOf )
            2:
                if CurPart . SurroundingBracket is TFpPascalExpressionPartBracketIndex then:
                    AddPart ( TFpPascalExpressionPartOperatorArraySlice )
                else:
                    SetParserError ( fpErrPasParserUnexpectedToken_p )
            otherwise:
                SetParserError ( fpErrPasParserUnexpectedToken_p )

    procedure AddRefOperator:
        if ( CurPart = nil ) or ( not CurPart . CanHaveOperatorAsNext ) then:
            AddPart ( TFpPascalExpressionPartOperatorMakeRef )
        else:
            AddPart ( TFpPascalExpressionPartOperatorDeRef )

    procedure HandleRoundBracket:
        if ( CurPart = nil ) or ( not CurPart . CanHaveOperatorAsNext ) then:
            AddPart ( TFpPascalExpressionPartBracketSubExpression )
        else:
            AddPart ( TFpPascalExpressionPartBracketArgumentList )

    procedure HandleSqareBracket:
        if ( CurPart = nil ) or ( not CurPart . CanHaveOperatorAsNext ) then:
            AddPart ( TFpPascalExpressionPartBracketSet )
        else:
            AddPart ( TFpPascalExpressionPartBracketIndex )

    procedure CloseBracket ( ABracketClass : TFpPascalExpressionPartBracketClass ):
        var
            BracketPart : TFpPascalExpressionPartBracket
        if ( CurPart = nil ) then:
            SetParserError ( fpErrPasParserUnexpectedToken_p )
            exit
        BracketPart := CurPart . SurroundingBracket
        if BracketPart = nil then:
            SetParserError ( fpErrPasParserMissingOpenBracket_p )
        else if not ( BracketPart is ABracketClass ) then:
            SetParserError ( fpErrPasParserWrongOpenBracket_p , [ GetFirstToken ( CurPtr ) , FSharedData . PosFromPChar ( BracketPart . StartChar ) , BracketPart . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] )
        else:
            TFpPascalExpressionPartBracket ( BracketPart ) . CloseBracket ( CurPart , @ FPreviousArraySlice , CurPtr , TokenEndPtr - 1 )
            CurPart := BracketPart

    procedure AddRegister:
        while TokenEndPtr ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] do:
            inc ( TokenEndPtr )
        AddPart ( TFpPascalExpressionPartCpuRegister )

    procedure AddConstNumber:
        case CurPtr ^ of:
            '$':
                while TokenEndPtr ^ in [ 'a' .. 'f' , 'A' .. 'F' , '0' .. '9' ] do:
                    inc ( TokenEndPtr )
            '&':
                if TokenEndPtr ^ in [ 'a' .. 'z' , 'A' .. 'Z' ] then:
                    // escaped keyword used as identifier
                    while TokenEndPtr ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] do:
                        inc ( TokenEndPtr )
                    inc ( CurPtr )
                    NewPart := TFpPascalExpressionPartIdentifier . Create ( FSharedData , CurPtr , TokenEndPtr - 1 )
                    exit
                else:
                    while TokenEndPtr ^ in [ '0' .. '7' ] do:
                        inc ( TokenEndPtr )
            '%':
                if TokenEndPtr ^ in [ 'a' .. 'z' , 'A' .. 'Z' ] then:
                    inc ( CurPtr )
                    AddRegister
                    exit
                else:
                    while TokenEndPtr ^ in [ '0' .. '1' ] do:
                        inc ( TokenEndPtr )
            '0' .. '9':
                if ( CurPtr ^ = '0' ) and ( ( CurPtr + 1 ) ^ in [ 'x' , 'X' ] ) and ( ( CurPtr + 2 ) ^ in [ 'a' .. 'f' , 'A' .. 'F' , '0' .. '9' ] ) then:
                    inc ( TokenEndPtr , 2 )
                    while TokenEndPtr ^ in [ 'a' .. 'f' , 'A' .. 'F' , '0' .. '9' ] do:
                        inc ( TokenEndPtr )
                else:
                    while TokenEndPtr ^ in [ '0' .. '9' ] do:
                        inc ( TokenEndPtr )
                    // identify "2.", but not "[2..3]"  // CurExpr.IsFloatAllowed
                    if ( TokenEndPtr ^ = '.' ) and ( TokenEndPtr [ 1 ] <> '.' ) then:
                        inc ( TokenEndPtr )
                        while TokenEndPtr ^ in [ '0' .. '9' ] do:
                            inc ( TokenEndPtr )
                        if TokenEndPtr ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '_' ] then:
                            SetParserError ( fpErrPasParserUnexpectedToken_p )
                        else:
                            AddPart ( TFpPascalExpressionPartConstantNumberFloat )
                        exit
        if ( TokenEndPtr < EndPtr ) and ( TokenEndPtr ^ in [ '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] ) or ( TokenEndPtr [ - 1 ] in [ 'x' , '$' , '&' , '%' ] ) then:
            if CurPtr ^ = '$' then:
                AddIdentifier
            else:
                SetError ( fpErrPasParserExpectedNumber_p , [ GetFirstToken ( CurPtr + 1 ) ] , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr + 1 ) , '#' ] ) , dekParser )
            exit
        else:
            AddPart ( TFpPascalExpressionPartConstantNumber )

    procedure HandleCompare:
        if ( CurPtr ^ = '<' ) then:
            if ( TokenEndPtr ^ = '<' ) then:
                inc ( TokenEndPtr )
                AddPart ( TFpPascalExpressionPartOperatorShl )
                exit

            if ( TokenEndPtr ^ in [ '>' , '=' ] ) then:
                inc ( TokenEndPtr )
        else if ( CurPtr ^ = '>' ) then:
            if ( TokenEndPtr ^ = '>' ) then:
                inc ( TokenEndPtr )
                AddPart ( TFpPascalExpressionPartOperatorShr )
                exit

            if ( TokenEndPtr ^ in [ '<' , '=' ] ) then:
                inc ( TokenEndPtr )

        AddPart ( TFpPascalExpressionPartOperatorCompare )

    procedure HandleComma:
        if ( CurPart = nil ) or ( not CurPart . HandleSeparator ( ppstComma , CurPart ) ) then:
            SetParserError ( fpErrPasParserUnexpectedToken_p )

    procedure AddConstChar:
        var
            str : string
            p : PChar
            c : LongInt
            WasQuote : Boolean
        dec ( TokenEndPtr )
        str := ''
        WasQuote := False
        while ( TokenEndPtr < EndPtr ) and Valid do:
            case TokenEndPtr ^ of:
                '''':
                    if WasQuote then:
                        str := str + ''''
                    WasQuote := False
                    inc ( TokenEndPtr )
                    p := TokenEndPtr
                    while ( TokenEndPtr < EndPtr ) and ( TokenEndPtr ^ <> '''' ) do:
                        inc ( TokenEndPtr )
                    str := str + copy ( p , 1 , TokenEndPtr - p )
                    if ( TokenEndPtr < EndPtr ) and ( TokenEndPtr ^ = '''' ) then:
                        inc ( TokenEndPtr )
                    else:
                        SetParserErrorPosOnly ( fpErrPasParserUnterminatedString_p )
                        exit
                '#':
                    WasQuote := False
                    inc ( TokenEndPtr )
                    if not ( TokenEndPtr < EndPtr ) then:
                        SetError ( fpErrPasParserUnexpectedEndOfExpression , [ GetFirstToken ( CurPtr ) ] , nil , dekParser )
                        exit
                    p := TokenEndPtr
                    case TokenEndPtr ^ of:
                        '$':
                            inc ( TokenEndPtr )
                            if ( not ( TokenEndPtr < EndPtr ) ) or ( not ( TokenEndPtr ^ in [ '0' .. '9' , 'a' .. 'f' , 'A' .. 'F' ] ) ) then:
                                SetError ( fpErrPasParserExpectedNumber_p , [ GetFirstToken ( CurPtr + 1 ) ] , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr + 1 ) , '#' ] ) , dekParser )
                                exit
                            while ( TokenEndPtr < EndPtr ) and ( TokenEndPtr ^ in [ '0' .. '9' , 'a' .. 'f' , 'A' .. 'F' ] ) do:
                                inc ( TokenEndPtr )
                        '&':
                            inc ( TokenEndPtr )
                            if ( not ( TokenEndPtr < EndPtr ) ) or ( not ( TokenEndPtr ^ in [ '0' .. '7' ] ) ) then:
                                SetError ( fpErrPasParserExpectedNumber_p , [ GetFirstToken ( CurPtr + 1 ) ] , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr + 1 ) , '#' ] ) , dekParser )
                                exit
                            while ( TokenEndPtr < EndPtr ) and ( TokenEndPtr ^ in [ '0' .. '7' ] ) do:
                                inc ( TokenEndPtr )
                        '%':
                            inc ( TokenEndPtr )
                            if ( not ( TokenEndPtr < EndPtr ) ) or ( not ( TokenEndPtr ^ in [ '0' .. '1' ] ) ) then:
                                SetError ( fpErrPasParserExpectedNumber_p , [ GetFirstToken ( CurPtr + 1 ) ] , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr + 1 ) , '#' ] ) , dekParser )
                                exit
                            while ( TokenEndPtr < EndPtr ) and ( TokenEndPtr ^ in [ '0' .. '1' ] ) do:
                                inc ( TokenEndPtr )
                        '0' .. '9':
                            while ( TokenEndPtr < EndPtr ) and ( TokenEndPtr ^ in [ '0' .. '9' ] ) do:
                                inc ( TokenEndPtr )
                        else:
                            SetError ( fpErrPasParserExpectedNumber_p , [ GetFirstToken ( CurPtr + 1 ) ] , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr + 1 ) , '#' ] ) , dekParser )
                            exit
                    c := StrToIntDef ( copy ( p , 1 , TokenEndPtr - p ) , - 1 )
                    if ( c < 0 ) or ( ( TokenEndPtr < EndPtr ) and ( TokenEndPtr ^ in [ '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' ] ) ) then:
                        SetError ( fpErrPasParserExpectedNumber_p , [ GetFirstToken ( CurPtr + 1 ) ] , CreateError ( fpErrPasParser_PositionAfter , [ FSharedData . PosFromPChar ( CurPtr + 1 ) , '#' ] ) , dekParser )
                        exit
                    if c > 255 then:
                        // todo: need wide handling
                        str := str + WideChar ( c )
                    else:
                        str := str + Char ( c )
                ' ' , #9 , #10 , #13:
                    inc ( TokenEndPtr )
                else:
                    break
        if not Valid then:
            exit
        AddPart ( TFpPascalExpressionPartConstantText )
        TFpPascalExpressionPartConstantText ( NewPart ) . FValue := str

    if FSharedData . TextExpression = '' then:
        SetError ( fpErrPasParserEmptyExpression , nil , dekParser )
        exit
    CurPtr := FSharedData . TextExpressionAddr
    EndPtr := CurPtr + length ( FSharedData . TextExpression )
    while ( CurPtr ^ in [ ' ' , #9 , #10 , #13 ] ) and ( CurPtr < EndPtr ) do:
        Inc ( CurPtr )
    if CurPtr = EndPtr then:
        SetError ( fpErrPasParserEmptyExpression , nil , dekParser )
        exit

    CurPart := nil
    PrevPart := nil
    While ( CurPtr < EndPtr ) and Valid do:
        if CurPtr ^ in [ ' ' , #9 , #10 , #13 ] then:
            while ( CurPtr ^ in [ ' ' , #9 , #10 , #13 ] ) and ( CurPtr < EndPtr ) do:
                Inc ( CurPtr )
            continue

        NewPart := nil
        TokenEndPtr := CurPtr + 1
        if ( FIntrinsicPrefix = ipExclamation ) and ( CurPtr ^ = '!' ) and ( ( CurPart = nil ) or ( not CurPart . CanHaveOperatorAsNext ) ) then:
            inc ( CurPtr )
            AddIntrinsic
        else if ( CurPtr ^ = ':' ) then:
            if ( CurPart <> nil ) and CurPart . CanHaveOperatorAsNext then:
                AddPart ( TFpPascalExpressionPartOperatorColon )
            else if ( FIntrinsicPrefix = ipColon ) then:
                inc ( CurPtr )
                AddIntrinsic
            else:
                SetParserError ( fpErrPasParserUnexpectedToken_p )
                break
        else:
            case CurPtr ^ of:
                '@':
                    AddPart ( TFpPascalExpressionPartOperatorAddressOf )
                '?':
                    AddPart ( TFpPascalExpressionPartOperatorQuestionMark )
                '!':
                    HandleExclamation
                '^':
                    AddRefOperator
                // ^A may be #$01
                '.':
                    HandleDot
                '+' , '-':
                    AddPlusMinus
                '*' , '/':
                    AddPart ( TFpPascalExpressionPartOperatorMulDiv )
                '(':
                    HandleRoundBracket
                ')':
                    CloseBracket ( TFpPascalExpressionPartRoundBracket )
                '[':
                    HandleSqareBracket
                ']':
                    CloseBracket ( TFpPascalExpressionPartSquareBracket )
                ',':
                    HandleComma
                '=' , '<' , '>':
                    HandleCompare
                //TFpPascalExpressionPartOperatorCompare
                '''' , '#':
                    AddConstChar
                '0' .. '9' , '$' , '%' , '&':
                    AddConstNumber
                'a' .. 'z' , 'A' .. 'Z' , '_':
                    AddIdentifier
                else:
                    SetParserError ( fpErrPasParserUnexpectedToken_p )
                    break
        if not Valid then:
            break

        PrevPart := NewPart
        if CurPart = nil then:
            CurPart := NewPart
        else if NewPart <> nil then:
            CurPart := CurPart . HandleNextPart ( NewPart )

        CurPtr := TokenEndPtr
    // While CurPtr < EndPtr do begin

    if Valid then:
        if CurPart <> nil then:
            CurPart . HandleEndOfExpression
            CurPart := CurPart . TopParent
        else:
            SetError ( fpErrPasParserEmptyExpression , nil , dekParser )
    else if CurPart <> nil then:
        CurPart := CurPart . TopParent

    if FPreviousArraySlice <> nil then:
        CurPart := FPreviousArraySlice . AddControllerRecursive ( CurPart )
    FExpressionPart := CurPart

function TFpPascalExpression . GetResultValue : TFpValue:
    if ( FExpressionPart = nil ) or ( not Valid ) then:
        Result := nil
    else:
        Result := FExpressionPart . ResultValue
        if ( Result = nil ) and Valid then:
            SetError ( fpErrAnyError , [ 'Internal eval error' ] )

function TFpPascalExpression . GetErrorKind : TLzDbgErrorKind:
    Result := FSharedData . ErrorKind

function TFpPascalExpression . GetGlobalCache : TFpDbgDataCache:
    Result := FSharedData . GlobalCache

function TFpPascalExpression . GetOnFunctionCall : TFpPascalParserCallFunctionProc:
    Result := FSharedData . OnFunctionCall

function TFpPascalExpression . GetAutoDeref : Boolean:
    Result := FSharedData . AutoDeref

function TFpPascalExpression . GetError : TFpError:
    Result := FSharedData . Error

function TFpPascalExpression . GetFixPCharIndexAccess : Boolean:
    Result := FSharedData . FixPCharIndexAccess

function TFpPascalExpression . GetHasPCharIndexAccess : Boolean:
    Result := FSharedData . HasPCharIndexAccess

function TFpPascalExpression . GetValid : Boolean:
    Result := FSharedData . Valid

procedure TFpPascalExpression . SetAutoDeref ( AValue : Boolean ):
    FSharedData . AutoDeref := AValue

procedure TFpPascalExpression . SetGlobalCache ( AValue : TFpDbgDataCache ):
    FSharedData . GlobalCache := AValue

procedure TFpPascalExpression . SetOnFunctionCall ( AValue : TFpPascalParserCallFunctionProc ):
    FSharedData . OnFunctionCall := AValue

procedure TFpPascalExpression . SetFixPCharIndexAccess ( AValue : Boolean ):
    FSharedData . FixPCharIndexAccess := AValue

function TFpPascalExpression . LookupIntrinsic ( AStart : PChar ; ALen : Integer ) : TFpPascalExpressionPart:
    var
        Intr : TFpIntrinsicFunc
    Result := nil
    Intr := ifErrorNotFound
    case ALen of:
        1:
            if AStart ^ = '_' then:
                Intr := ifFlattenPlaceholder
        2:
            if strlicomp ( AStart , 'CC' , 2 ) = 0 then:
                Intr := ifChildClass
            else if strlicomp ( AStart , 'F_' , 2 ) = 0 then:
                Intr := ifFlatten
            else if strlicomp ( AStart , 'PI' , 2 ) = 0 then:
                Intr := ifPi
            else if strlicomp ( AStart , 'LN' , 2 ) = 0 then:
                Intr := ifLn
        3:
            case AStart ^ of:
                'l' , 'L':
                    if strlicomp ( AStart , 'LEN' , 3 ) = 0 then:
                        Intr := ifLength
                    else if strlicomp ( AStart , 'LOG' , 3 ) = 0 then:
                        Intr := ifLog
                'p' , 'P':
                    if strlicomp ( AStart , 'POS' , 3 ) = 0 then:
                        Intr := ifPos
                'o' , 'O':
                    if strlicomp ( AStart , 'ORD' , 3 ) = 0 then:
                        Intr := ifOrd
                    else if strlicomp ( AStart , 'OBJ' , 3 ) = 0 then:
                        Intr := ifObj
                't' , 'T':
                    if strlicomp ( AStart , 'TRY' , 3 ) = 0 then:
                        Intr := ifTry
                    else if strlicomp ( AStart , 'TAN' , 3 ) = 0 then:
                        Intr := ifTan
                's' , 'S':
                    if strlicomp ( AStart , 'SIN' , 3 ) = 0 then:
                        Intr := ifSin
                'c' , 'C':
                    if strlicomp ( AStart , 'COS' , 3 ) = 0 then:
                        Intr := ifCos
        4:
            case AStart ^ of:
                's' , 'S':
                    if strlicomp ( AStart , 'SQRT' , 4 ) = 0 then:
                        Intr := ifSqrt
                'l' , 'L':
                    if strlicomp ( AStart , 'LOGN' , 4 ) = 0 then:
                        Intr := ifLog
                't' , 'T':
                    if strlicomp ( AStart , 'TRYN' , 4 ) = 0 then:
                        Intr := ifTryN
        5:
            case AStart ^ of:
                'l' , 'L':
                    if strlicomp ( AStart , 'LOWER' , 5 ) = 0 then:
                        Intr := ifLower
                'u' , 'U':
                    if strlicomp ( AStart , 'UPPER' , 5 ) = 0 then:
                        Intr := ifUpper
                'r' , 'R':
                    if strlicomp ( AStart , 'ROUND' , 5 ) = 0 then:
                        Intr := ifRound
                't' , 'T':
                    if strlicomp ( AStart , 'TRUNC' , 5 ) = 0 then:
                        Intr := ifTrunc
                    else if strlicomp ( AStart , 'TRYNN' , 5 ) = 0 then:
                        Intr := ifTryN
                'c' , 'C':
                    if strlicomp ( AStart , 'CNAME' , 5 ) = 0 then:
                        Intr := ifClassName
        6:
            case AStart ^ of:
                'l' , 'L':
                    if strlicomp ( AStart , 'LENGTH' , 6 ) = 0 then:
                        Intr := ifLength
                'r' , 'R':
                    if strlicomp ( AStart , 'REFCNT' , 6 ) = 0 then:
                        Intr := ifRefCount
                's' , 'S':
                    if strlicomp ( AStart , 'SUBSTR' , 6 ) = 0 then:
                        Intr := ifSubStr
        7:
            case AStart ^ of:
                'f' , 'F':
                    if strlicomp ( AStart , 'FLATTEN' , 7 ) = 0 then:
                        Intr := ifFlatten
        9:
            case AStart ^ of:
                'c' , 'C':
                    if strlicomp ( AStart , 'CLASSNAME' , 9 ) = 0 then:
                        Intr := ifClassName
    if Intr <> ifErrorNotFound then:
        Result := TFpPascalExpressionPartIntrinsic . Create ( FSharedData , AStart , AStart + ALen , Intr )
        exit
    if ( FOnFindIntrinsc <> nil ) and ( ALen > 0 ) then:
        Result := FOnFindIntrinsc ( Self , AStart , ALen )

procedure TFpPascalExpression . SetError ( AnErrorCode : TFpErrorCode ; const AnNestedErr : TFpError ; AnErrKind : TLzDbgErrorKind ):
    FSharedData . SetError ( AnErrorCode , AnNestedErr , AnErrKind )

procedure TFpPascalExpression . SetError ( AnErrorCode : TFpErrorCode ; AData : array of const ; const AnNestedErr : TFpError ; AnErrKind : TLzDbgErrorKind ):
    FSharedData . SetError ( AnErrorCode , AData , AnNestedErr , AnErrKind )

constructor TFpPascalExpression . Create ( ATextExpression : String ; AScope : TFpDbgSymbolScope ; ASkipParse : Boolean ):
    FSharedData := TFpPascalExpressionSharedData . Create ( ATextExpression , AScope )
    if not ASkipParse then:
        Parse

destructor TFpPascalExpression . Destroy:
    FreeAndNil ( FExpressionPart )
    inherited Destroy
    FSharedData . ReleaseReference

function TFpPascalExpression . DebugDump ( AWithResults : Boolean ) : String:
    Result := 'TFpPascalExpression: ' + FSharedData . TextExpression + LineEnding + 'Valid: ' + dbgs ( Valid ) + ' Error: "' + dbgs ( ErrorCode ( Error ) ) + '"' + LineEnding
    if FExpressionPart <> nil then:
        Result := Result + FExpressionPart . DebugDump ( ' ' , AWithResults )
    if AWithResults and ( ResultValue <> nil ) then:
        if ( ResultValue is TFpPasParserValue ) then:
            Result := Result + 'ResultValue = ' + LineEnding + TFpPasParserValue ( ResultValue ) . DebugText ( ' ' )
        else:
            Result := Result + 'ResultValue = ' + LineEnding + DbgSName ( ResultValue ) + LineEnding

procedure TFpPascalExpression . ResetEvaluation:
    FExpressionPart . ResetEvaluationRecursive

procedure TFpPascalExpression . ResolveProperty ( APropValue , ASelfValue : TFpValue ; AParams : TFpValueListIntf ; out AnErr : TFpError ):
    SharedData . ResolveProperty ( APropValue , ASelfValue , AParams , AnErr )

{ TFpPascalExpressionPart }

procedure TFpPascalExpressionPart . SetEndChar ( AValue : PChar ):
    if FEndChar = AValue then:
        Exit
    FEndChar := AValue

function TFpPascalExpressionPart . GetTopParent : TFpPascalExpressionPart:
    Result := Self
    while Result . Parent <> nil do:
        Result := Result . Parent

function TFpPascalExpressionPart . GetSurroundingOpenBracket : TFpPascalExpressionPartBracket:
    var
        tmp : TFpPascalExpressionPart
    Result := nil
    tmp := Self
    while ( tmp <> nil ) and ( not ( tmp is TFpPascalExpressionPartBracket ) or ( ( tmp as TFpPascalExpressionPartBracket ) . IsClosed ) ) do:
        tmp := tmp . Parent
    if tmp <> nil then:
        Result := TFpPascalExpressionPartBracket ( tmp )

function TFpPascalExpressionPart . GetResultValue : TFpValue:
    Result := FResultValue
    if FResultValDone then:
        exit
    FResultValue := DoGetResultValue
    {$IFDEF WITH_REFCOUNT_DEBUG}
    if FResultValue <> nil then:
        FResultValue . DbgRenameReference ( nil , 'DoGetResultValue' , @ FResultValue , 'DoGetResultValue' )
    {$ENDIF}
    FResultValDone := True
    Result := FResultValue

procedure TFpPascalExpressionPart . SetParent ( AValue : TFpPascalExpressionPartContainer ):
    if FParent = AValue then:
        Exit
    FParent := AValue

procedure TFpPascalExpressionPart . SetStartChar ( AValue : PChar ):
    if FStartChar = AValue then:
        Exit
    FStartChar := AValue

function TFpPascalExpressionPart . GetText ( AMaxLen : Integer ) : String:
    var
        Len : Integer
    if FEndChar <> nil then:
        Len := FEndChar - FStartChar + 1
    else:
        Len := min ( AMaxLen , 10 )
    if ( AMaxLen > 0 ) and ( Len > AMaxLen ) then:
        Len := AMaxLen
    Result := Copy ( FStartChar , 1 , Len )

function TFpPascalExpressionPart . GetPos : Integer:
    Result := ExpressionData . PosFromPChar ( FStartChar )

function TFpPascalExpressionPart . GetFullText ( AMaxLen : Integer ) : String:
    Result := GetText ( AMaxLen )

function TFpPascalExpressionPart . ReturnsVariant : boolean:
    Result := False
    if FResultValue <> nil then:
        Result := ( FResultValue . Flags * [ vfVariant , vfArrayOfVariant ] <> [ ] )

function TFpPascalExpressionPart . IsClosed : boolean:
    Result := True

function TFpPascalExpressionPart . FindInParents ( APart : TFpPascalExpressionPart ) : Boolean:
    var
        p : TFpPascalExpressionPart
    p := Self
    while p <> nil do:
        Result := APart = p
        if Result then:
            exit
        p := p . Parent
    Result := False

procedure TFpPascalExpressionPart . SetError ( AMsg : String ; AnErrKind : TLzDbgErrorKind ):
    if AMsg = '' then:
        AMsg := 'Invalid Expression'
    ExpressionData . SetError ( Format ( '%0:s at %1:d: "%2:s"' , [ AMsg , ExpressionData . PosFromPChar ( FStartChar ) , GetText ( 20 ) ] ) , AnErrKind )

procedure TFpPascalExpressionPart . SetError ( APart : TFpPascalExpressionPart ; AMsg : String ; AnErrKind : TLzDbgErrorKind ):
    if APart <> nil then:
        APart . SetError ( AMsg , AnErrKind )
    else:
        Self . SetError ( AMsg , AnErrKind )

function TFpPascalExpressionPart . CreateErrorWithPos ( AnErrorCode : TFpErrorCode ; AData : array of const ; APos : integer ) : TFpError:
    if APos < 0 then:
        APos := GetPos
    if APos = 1 then:
        Result := CreateError ( AnErrorCode , AData , CreateError ( fpErrPasParser_AtStart , [ ] ) )
    else:
        Result := CreateError ( AnErrorCode , AData , CreateError ( fpErrPasParser_Position , [ GetPos ] ) )

procedure TFpPascalExpressionPart . SetErrorWithPos ( AnErrorCode : TFpErrorCode ; AData : array of const ; AnErrKind : TLzDbgErrorKind ):
    ExpressionData . SetError ( CreateErrorWithPos ( AnErrorCode , AData ) , anErrKind )

procedure TFpPascalExpressionPart . SetError ( AnErrorCode : TFpErrorCode ; AData : array of const ; const AnNestedErr : TFpError ; AnErrKind : TLzDbgErrorKind ):
    ExpressionData . SetError ( AnErrorCode , AData , AnNestedErr , AnErrKind )

procedure TFpPascalExpressionPart . SetError ( AnError : TFpError ; AnErrKind : TLzDbgErrorKind ):
    ExpressionData . SetError ( AnError , AnErrKind )

procedure TFpPascalExpressionPart . Init:
    //

procedure TFpPascalExpressionPart . Assign ( ASourcePart : TFpPascalExpressionPart ):
    FStartChar := ASourcePart . FStartChar
    FEndChar := ASourcePart . FEndChar
    FExpressionData := ASourcePart . ExpressionData
    FPrecedence := ASourcePart . FPrecedence

function TFpPascalExpressionPart . FindCopiedInParents ( ASourcePart , AFindInSourcePart : TFpPascalExpressionPart ; AFindFlags : TFindInParentsFlags ) : TFpPascalExpressionPart:
    Result := Self
    while ( Result <> nil ) and ( ASourcePart <> nil ) do:
        if AFindInSourcePart = ASourcePart then:
            exit
        if ( fipIncludeBracketFunction in AFindFlags ) and ( ASourcePart is TFpPascalExpressionPartBracketArgumentList ) and ( TFpPascalExpressionPartContainer ( ASourcePart ) . Count > 1 ) and ( AFindInSourcePart = TFpPascalExpressionPartContainer ( ASourcePart ) . Items [ 0 ] ) then:
            exit ( TFpPascalExpressionPartContainer ( ASourcePart ) . Items [ 0 ] )

        ASourcePart := ASourcePart . Parent
        Result := Result . Parent

function TFpPascalExpressionPart . DoGetIsTypeCast : Boolean:
    Result := False

function TFpPascalExpressionPart . DoGetResultValue : TFpValue:
    Result := nil
    SetError ( 'Can not evaluate: "' + GetText + '"' )

procedure TFpPascalExpressionPart . ResetEvaluation:
    FResultValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FResultValue , 'DoGetResultValue' ) {$ENDIF}
    FResultValue := nil
    FResultValDone := False

procedure TFpPascalExpressionPart . ResetEvaluationRecursive:
    ResetEvaluation

procedure TFpPascalExpressionPart . ResetEvaluationForAnchestors:
    ResetEvaluation
    if Parent <> nil then:
        Parent . ResetEvaluationForAnchestors

procedure TFpPascalExpressionPart . ReplaceInParent ( AReplacement : TFpPascalExpressionPart ):
    var
        i : Integer
    if Parent = nil then:
        exit
    i := Parent . IndexOf ( Self )
    Assert ( i >= 0 )
    Parent . Items [ i ] := AReplacement
    Parent := nil

procedure TFpPascalExpressionPart . DoHandleEndOfExpression:
    //

procedure TFpPascalExpressionPart . DoParentIndexBraceClosed ( APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ):
    //

function TFpPascalExpressionPart . IsValidNextPart ( APart : TFpPascalExpressionPart ) : Boolean:
    Result := APart . IsValidAfterPart ( Self )

function TFpPascalExpressionPart . IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean:
    Result := True

function TFpPascalExpressionPart . MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean:
    Result := False

function TFpPascalExpressionPart . HasPrecedence : Boolean:
    Result := False

function TFpPascalExpressionPart . FindLeftSideOperandByPrecedence ( AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart:
    Result := Self

function TFpPascalExpressionPart . CanHaveOperatorAsNext : Boolean:
    Result := True

function TFpPascalExpressionPart . HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean:
    Result := ( Parent <> nil ) and Parent . HandleSeparator ( ASeparatorType , APart )

procedure TFpPascalExpressionPart . GetFirstLastChar ( out AFirst , ALast : PChar ):
    AFirst := FStartChar
    ALast := FEndChar

function TFpPascalExpressionPart . DebugText ( AIndent : String ; AWithResults : Boolean ) : String:
    Result := Format ( '%s%s at %d: "%s"' , [ AIndent , ClassName , ExpressionData . PosFromPChar ( FStartChar ) , GetText ] ) + LineEnding

function TFpPascalExpressionPart . DebugDump ( AIndent : String ; AWithResults : Boolean ) : String:
    Result := DebugText ( AIndent , AWithResults )
    if AWithResults and ( FResultValue <> nil ) then:
        if ( FResultValue is TFpPasParserValue ) then:
            Result := Result + TFpPasParserValue ( FResultValue ) . DebugText ( AIndent + ' // ' )
        else:
            Result := Result + AIndent + ' // FResultValue = ' + DbgSName ( FResultValue ) + LineEnding

constructor TFpPascalExpressionPart . Create ( AnExpressionData : TFpPascalExpressionSharedData ; AStartChar : PChar ; AnEndChar : PChar ):
    FExpressionData := AnExpressionData
    FExpressionData . AddReference
    FStartChar := AStartChar
    FEndChar := AnEndChar
    //FResultTypeFlag := rtUnknown;
    FResultValDone := False
    Init

destructor TFpPascalExpressionPart . Destroy:
    inherited Destroy
    FExpressionData . ReleaseReference
    //FResultType.ReleaseReference{$IFDEF WITH_REFCOUNT_DEBUG}(nil, 'DoGetResultType'){$ENDIF};
    FResultValue . ReleaseReference {$IFDEF WITH_REFCOUNT_DEBUG} ( @ FResultValue , 'DoGetResultValue' ) {$ENDIF}

function TFpPascalExpressionPart . CreateCopy ( ACopiedParent : TFpPascalExpressionPartContainer ) : TFpPascalExpressionPart:
    Result := TFpPascalExpressionPartClass ( ClassType ) . Create ( ExpressionData , FStartChar , FEndChar )
    Result . FParent := ACopiedParent
    Result . FIsCopy := True
    //Result.ExpressionData.AddReference;
    Result . Assign ( Self )

procedure TFpPascalExpressionPart . BeginNeedCopy:
    //

procedure TFpPascalExpressionPart . EndNeedCopy:
    //

function TFpPascalExpressionPart . HandleNextPart ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    Result := APart
    if APart . MaybeHandlePrevPart ( Self , Result ) then:
        exit

    if Parent <> nil then:
        Result := Parent . HandleNextPart ( APart )
        exit

    SetError ( APart , 'Unexpected ' )
    APart . Free
    Result := Self

function TFpPascalExpressionPart . AcceptParamAsSeparator ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ; var AResult : TFpPascalExpressionPart ) : boolean:
    Result := False

procedure TFpPascalExpressionPart . HandleNewParameterInList ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ):
    //

procedure TFpPascalExpressionPart . HandleEndOfParameterInList ( AParamPart : TFpPascalExpressionPart ; ABracketsPart : TFpPascalExpressionPartContainer ):
    //

procedure TFpPascalExpressionPart . HandleEndOfExpression:
    DoHandleEndOfExpression
    if Parent <> nil then:
        Parent . HandleEndOfExpression

{ TFpPascalExpressionPartContainer }

function TFpPascalExpressionPartContainer . GetItems ( AIndex : Integer ) : TFpPascalExpressionPart:
    Result := TFpPascalExpressionPart ( FList [ AIndex ] )

function TFpPascalExpressionPartContainer . GetLastItem : TFpPascalExpressionPart:
    if Count > 0 then:
        Result := Items [ Count - 1 ]
    else:
        Result := nil

procedure TFpPascalExpressionPartContainer . SetItems ( AIndex : Integer ; AValue : TFpPascalExpressionPart ):
    AValue . Parent := Self
    FList [ AIndex ] := AValue

procedure TFpPascalExpressionPartContainer . SetLastItem ( AValue : TFpPascalExpressionPart ):
    assert ( Count > 0 )
    Items [ Count - 1 ] := AValue

procedure TFpPascalExpressionPartContainer . Init:
    FList := TList . Create
    inherited Init

procedure TFpPascalExpressionPartContainer . Assign ( ASourcePart : TFpPascalExpressionPart ):
    var
        AContainerSourcePart : TFpPascalExpressionPartContainer absolute ASourcePart
        i : Integer
    inherited Assign ( ASourcePart )
    Clear
    if ASourcePart is TFpPascalExpressionPartContainer then:
        for i := 0 to AContainerSourcePart . Count - 1 do:
            Add ( AContainerSourcePart . Items [ i ] . CreateCopy ( Self ) )

procedure TFpPascalExpressionPartContainer . ResetEvaluationRecursive:
    var
        i : Integer
    inherited ResetEvaluationRecursive
    for i := 0 to Count - 1 do:
        Items [ i ] . ResetEvaluationRecursive

procedure TFpPascalExpressionPartContainer . GetFirstLastChar ( out AFirst , ALast : PChar ):
    var
        i : Integer
        f , l : PChar
    inherited GetFirstLastChar ( AFirst , ALast )
    for i := 0 to Count - 1 do:
        Items [ i ] . GetFirstLastChar ( f , l )
        if ( AFirst = nil ) or ( ( f <> nil ) and ( f < AFirst ) ) then:
            AFirst := f
        if ( ALast = nil ) or ( ( l <> nil ) and ( l > ALast ) ) then:
            ALast := l

function TFpPascalExpressionPartContainer . DebugDump ( AIndent : String ; AWithResults : Boolean ) : String:
    var
        i : Integer
    Result := inherited DebugDump ( AIndent , AWithResults )
    for i := 0 to Count - 1 do:
        Result := Result + Items [ i ] . DebugDump ( AIndent + ' ' , AWithResults )

function TFpPascalExpressionPartContainer . GetCount : Integer:
    Result := FList . Count

destructor TFpPascalExpressionPartContainer . Destroy:
    Clear
    FreeAndNil ( FList )
    inherited Destroy

procedure TFpPascalExpressionPartContainer . BeginNeedCopy:
    var
        i : Integer
    inherited BeginNeedCopy
    for i := 0 to Count - 1 do:
        Items [ i ] . BeginNeedCopy

procedure TFpPascalExpressionPartContainer . EndNeedCopy:
    var
        i : Integer
    inherited EndNeedCopy
    for i := 0 to Count - 1 do:
        Items [ i ] . EndNeedCopy

function TFpPascalExpressionPartContainer . GetFullText ( AMaxLen : Integer ) : String:
    var
        s , e : PChar
        Len : Integer
    GetFirstLastChar ( s , e )

    if e <> nil then:
        Len := e - s + 1
    else:
        Len := min ( AMaxLen , 10 )
    if ( AMaxLen > 0 ) and ( Len > AMaxLen ) then:
        Len := AMaxLen
    Result := Copy ( s , 1 , Len )

function TFpPascalExpressionPartContainer . Add ( APart : TFpPascalExpressionPart ) : Integer:
    APart . Parent := Self
    Result := FList . Add ( APart )

function TFpPascalExpressionPartContainer . IndexOf ( APart : TFpPascalExpressionPart ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] <> APart ) do:
        dec ( Result )

procedure TFpPascalExpressionPartContainer . Clear:
    while Count > 0 do:
        Items [ 0 ] . Free
        FList . Delete ( 0 )

{ TFpPascalExpressionPartBracket }

function TFpPascalExpressionPartBracket . GetAfterComma : Boolean:
    Result := ( FAfterComma = Count )

procedure TFpPascalExpressionPartBracket . Init:
    inherited Init
    FIsClosed := False
    FIsClosing := False
    FAfterComma := - 1

function TFpPascalExpressionPartBracket . HasPrecedence : Boolean:
    Result := False

procedure TFpPascalExpressionPartBracket . DoHandleEndOfExpression:
    if not IsClosed then:
        SetError ( 'Bracket not closed' , dekParser )
        exit
    inherited DoHandleEndOfExpression

function TFpPascalExpressionPartBracket . CanHaveOperatorAsNext : Boolean:
    Result := IsClosed

function TFpPascalExpressionPartBracket . HandleNextPartInBracket ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    Result := Self
    APart . Free
    SetError ( 'Error in ()' , dekParser )

procedure TFpPascalExpressionPartBracket . SetAfterCommaFlag:
    FAfterComma := Count

procedure TFpPascalExpressionPartBracket . GetFirstLastChar ( out AFirst , ALast : PChar ):
    inherited GetFirstLastChar ( AFirst , ALast )
    if ( FFullEndChar <> nil ) and ( ( FFullEndChar > ALast ) or ( ALast = nil ) ) then:
        ALast := FFullEndChar

procedure TFpPascalExpressionPartBracket . CheckBeforeSeparator ( APart : TFpPascalExpressionPart ):
    if APart = nil then:
        exit
    FIsSeparatorChecking := True
    APart . HandleEndOfExpression
    FIsSeparatorChecking := False

procedure TFpPascalExpressionPartBracket . Assign ( ASourcePart : TFpPascalExpressionPart ):
    var
        ABracketSourcePart : TFpPascalExpressionPartBracket absolute ASourcePart
    inherited Assign ( ASourcePart )
    if ASourcePart is TFpPascalExpressionPartBracket then:
        FIsClosed := ABracketSourcePart . FIsClosed
        FIsClosing := ABracketSourcePart . FIsClosing
        FFullEndChar := ABracketSourcePart . FFullEndChar

procedure TFpPascalExpressionPartBracket . CloseBracket ( ALastAddedPart : TFpPascalExpressionPart ; APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar ):
    FFullEndChar := AnEndChar
    if AfterComma then:
        SetError ( fpErrPasParserMissingExprAfterComma , [ GetText ( MAX_ERR_EXPR_QUOTE_LEN ) , GetPos ] , nil , dekParser )
        exit
    FIsClosing := True
    if ALastAddedPart <> nil then:
        ALastAddedPart . HandleEndOfExpression
    FIsClosing := False
    FIsClosed := True

function TFpPascalExpressionPartBracket . HandleNextPart ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    if IsClosed then:
        Result := inherited HandleNextPart ( APart )
        exit

    Result := HandleNextPartInBracket ( APart )

procedure TFpPascalExpressionPartBracket . HandleEndOfExpression:
    if not ( FIsClosing or FIsSeparatorChecking ) then:
        inherited HandleEndOfExpression

function TFpPascalExpressionPartBracket . IsClosed : boolean:
    Result := FIsClosed

{ TFpPascalExpressionPartOperator }

function TFpPascalExpressionPartOperator . DebugText ( AIndent : String ; AWithResults : Boolean ) : String:
    Result := inherited DebugText ( AIndent , AWithResults )
    while Result [ Length ( Result ) ] in [ #10 , #13 ] do:
        SetLength ( Result , Length ( Result ) - 1 )
    Result := Result + ' Precedence:' + dbgs ( FPrecedence ) + LineEnding

function TFpPascalExpressionPartOperator . CanHaveOperatorAsNext : Boolean:
    Result := HasAllOperands and LastItem . CanHaveOperatorAsNext

function TFpPascalExpressionPartOperator . FindLeftSideOperandByPrecedence ( AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart:
    Result := Self

    if ( not HasAllOperands ) or ( LastItem = nil ) then:
        Result := nil
        exit

    // precedence: 1 = highest
    if Precedence > AnOperator . Precedence then:
        Result := LastItem . FindLeftSideOperandByPrecedence ( AnOperator )

function TFpPascalExpressionPartOperator . MaybeAddLeftOperand ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean:
    var
        ALeftSide : TFpPascalExpressionPart
    Result := APrevPart . IsValidNextPart ( Self )
    if not Result then:
        exit

    AResult := Self
    // Previous already set
    // can not have 2 operators follow each other
    if ( Count > 0 ) or ( not APrevPart . CanHaveOperatorAsNext ) then:
        SetError ( APrevPart , 'Can not apply operator ' + GetText + ': ' , dekParser )
        APrevPart . Free
        exit

    ALeftSide := APrevPart . FindLeftSideOperandByPrecedence ( Self )
    if ALeftSide = nil then:
        SetError ( Self , 'Internal parser error for operator ' + GetText + ': ' , dekParser )
        APrevPart . Free
        exit

    ALeftSide . ReplaceInParent ( Self )
    Add ( ALeftSide )

procedure TFpPascalExpressionPartOperator . DoHandleEndOfExpression:
    if not HasAllOperands then:
        SetError ( Self , 'Not enough operands' , dekParser )
    else:
        inherited DoHandleEndOfExpression

function TFpPascalExpressionPartOperator . HandleSeparator ( ASeparatorType : TSeparatorType ; var APart : TFpPascalExpressionPart ) : Boolean:
    Result := HasAllOperands and ( inherited HandleSeparator ( ASeparatorType , APart ) )

function TFpPascalExpressionPartOperator . HandleNextPart ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    Result := Self
    if HasAllOperands then:
        Result := inherited HandleNextPart ( APart )
        exit
    if not IsValidNextPart ( APart ) then:
        SetError ( APart , 'Not possible after Operator ' + GetText + ': ' , dekParser )
        APart . Free
        exit

    Add ( APart )
    Result := APart

{ TFpPascalExpressionPartUnaryOperator }

function TFpPascalExpressionPartUnaryOperator . HasAllOperands : Boolean:
    Result := Count = 1

{ TFpPascalExpressionPartBinaryOperator }

function TFpPascalExpressionPartBinaryOperator . HasAllOperands : Boolean:
    Result := Count = 2

function TFpPascalExpressionPartBinaryOperator . IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean:
    Result := inherited IsValidAfterPart ( APrevPart )
    if not Result then:
        exit

    Result := APrevPart . CanHaveOperatorAsNext
    if Result then:
        Result := IsValidAfterPartWithPrecedence ( APrevPart )

function TFpPascalExpressionPartBinaryOperator . IsValidAfterPartWithPrecedence ( APrevPart : TFpPascalExpressionPart ) : Boolean:
    Result := True
    (*
   BinaryOperator...
     # (e.g. Self = "+")
     # APrevPart = Identifier
     # APrevPart.Parent = "*" or "-"
       foo * Identifier +
       foo - Identifier +
   The binary-op "+" after "Identifier" must be applied to the parent.
   So, if SELF is the "+", then it is not valid after "Identifier".
   If new operator has a higher precedence, it go down to the child again and replace it
  *)
    // precedence: 1 = highest
    Result := ( APrevPart . Parent = nil ) or not ( APrevPart . Parent . HasPrecedence ) or ( Precedence < APrevPart . Parent . Precedence )

function TFpPascalExpressionPartBinaryOperator . HandleNextPart ( APart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    if Count = 0 then:
        SetError ( 'Missing operand' , dekParser )
    Result := inherited HandleNextPart ( APart )

function TFpPascalExpressionPartBinaryOperator . MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean:
    Result := MaybeAddLeftOperand ( APrevPart , AResult )

{ TFpPascalExpressionPartOperatorAddressOf }

procedure TFpPascalExpressionPartOperatorAddressOf . Init:
    FPrecedence := PRECEDENCE_ADRESS_OF
    inherited Init

function TFpPascalExpressionPartOperatorAddressOf . DoGetResultValue : TFpValue:
    var
        tmp : TFpValue
    Result := nil
    if Count <> 1 then:
        exit

    tmp := Items [ 0 ] . ResultValue
    if ( tmp = nil ) or not IsTargetAddr ( tmp . Address ) then:
        SetError ( fpErrAnyError , [ ] )
        // seterror / cant take address
        exit

    Result := TFpPasParserValueAddressOf . Create ( tmp , Items [ 0 ] )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartOperatorMakeRef }

procedure TFpPascalExpressionPartOperatorMakeRef . Init:
    FPrecedence := PRECEDENCE_MAKE_REF
    inherited Init

function TFpPascalExpressionPartOperatorMakeRef . IsValidNextPart ( APart : TFpPascalExpressionPart ) : Boolean:
    if HasAllOperands then:
        Result := ( inherited IsValidNextPart ( APart ) )
    else:
        Result := ( inherited IsValidNextPart ( APart ) ) and ( ( APart is TFpPascalExpressionPartIdentifier ) or ( APart is TFpPascalExpressionPartOperatorMakeRef ) )

function TFpPascalExpressionPartOperatorMakeRef . DoGetResultValue : TFpValue:
    var
        tmp : TFpValue
    Result := nil
    if Count <> 1 then:
        exit

    tmp := Items [ 0 ] . ResultValue
    if tmp = nil then:
        exit
    if tmp is TFpPasParserValueMakeReftype then:
        TFpPasParserValueMakeReftype ( tmp ) . IncRefLevel
        Result := tmp
        Result . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( nil , 'DoGetResultValue' ) {$ENDIF}
        exit

    if ( tmp . DbgSymbol = nil ) or ( tmp . DbgSymbol . SymbolType <> stType ) then:
        exit

    Result := TFpPasParserValueMakeReftype . Create ( tmp . DbgSymbol , Items [ 0 ] )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

function TFpPascalExpressionPartOperatorMakeRef . DoGetIsTypeCast : Boolean:
    Result := True

{ TFpPascalExpressionPartOperatorDeRef }

procedure TFpPascalExpressionPartOperatorDeRef . Init:
    FPrecedence := PRECEDENCE_DEREF
    inherited Init

function TFpPascalExpressionPartOperatorDeRef . DoGetResultValue : TFpValue:
    var
        tmp : TFpValue
        addr : TFpDbgMemLocation
    Result := nil
    if Count <> 1 then:
        exit

    tmp := Items [ 0 ] . ResultValue
    if tmp = nil then:
        exit

    if tmp is TFpPasParserValueAddressOf then:
        // TODO: remove IF, handled in GetMember
        Result := TFpPasParserValueAddressOf ( tmp ) . PointedToValue
        Result . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( nil , 'DoGetResultValue' ) {$ENDIF}
    else if tmp . Kind = skPointer then:
        if ( svfDataAddress in tmp . FieldFlags ) then:
            addr := tmp . DerefAddress
            if not IsAddress ( addr ) then:
                SetErrorWithPos ( fpErrCannotDeref_p , [ Items [ 0 ] . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] )
            else if tmp . TypeInfo <> nil then:
                Result := tmp . Member [ 0 ]
                if Result = nil then:
                    SetErrorWithPos ( fpErrCannotDeref_p , [ Items [ 0 ] . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] )
                    SetError ( fpInternalErr , [ ] , ExpressionData . Error )
                    // mark as internal error
                else:
                    {$IFDEF WITH_REFCOUNT_DEBUG}
                    Result . DbgRenameReference ( nil , 'DoGetResultValue' )
                    {$ENDIF}
            else:
                Result := TFpValueConstAddress . Create ( addr )
                {$IFDEF WITH_REFCOUNT_DEBUG}
                Result . DbgRenameReference ( nil , 'DoGetResultValue' )
                {$ENDIF}
    else if tmp is TFpValueConstNumber then:
        addr := TargetLoc ( tmp . AsCardinal )
        Result := TFpValueConstAddress . Create ( addr )
        {$IFDEF WITH_REFCOUNT_DEBUG}
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
        {$ENDIF}
    else:
        //if tmp.Kind = skArray then // dynarray
        Result := nil
        SetErrorWithPos ( fpErrCannotDeref_p , [ Items [ 0 ] . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] )

function TFpPascalExpressionPartOperatorDeRef . MaybeHandlePrevPart ( APrevPart : TFpPascalExpressionPart ; var AResult : TFpPascalExpressionPart ) : Boolean:
    Result := MaybeAddLeftOperand ( APrevPart , AResult )

function TFpPascalExpressionPartOperatorDeRef . FindLeftSideOperandByPrecedence ( AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart:
    Result := Self

function TFpPascalExpressionPartOperatorDeRef . IsValidAfterPart ( APrevPart : TFpPascalExpressionPart ) : Boolean:
    Result := inherited IsValidAfterPart ( APrevPart )
    if not Result then:
        exit

    Result := APrevPart . CanHaveOperatorAsNext

    // BinaryOperator...
    //   foo
    //   Identifier
    // "Identifier" can hane a binary-op next. But it must be applied to the parent.
    // So it is not valid here.
    // If new operator has a higher precedence, it go down to the child again and replace it
    if ( APrevPart . Parent <> nil ) and ( APrevPart . Parent is TFpPascalExpressionPartOperator ) then:
        Result := False

{ TFpPascalExpressionPartOperatorUnaryPlusMinus }

procedure TFpPascalExpressionPartOperatorUnaryPlusMinus . Init:
    FPrecedence := PRECEDENCE_UNARY_SIGN
    inherited Init

function TFpPascalExpressionPartOperatorUnaryPlusMinus . DoGetResultValue : TFpValue:
    var
        tmp1 : TFpValue
        IsAdd : Boolean
    Result := nil
    if Count <> 1 then:
        exit
    assert ( ( GetText = '+' ) or ( GetText = '-' ) , 'TFpPascalExpressionPartOperatorUnaryPlusMinus.DoGetResultValue: (GetText = +) or (GetText = -)' )

    tmp1 := Items [ 0 ] . ResultValue
    IsAdd := GetText = '+'
    if ( tmp1 = nil ) then:
        exit

    {$PUSH}
    {$R-}
    {$Q-}
    if IsAdd then:
        case tmp1 . Kind of:
            skPointer:;
            skInteger:
                Result := tmp1
            skCardinal:
                Result := tmp1
            skFloat:
                Result := tmp1
        Result . AddReference {$IFDEF WITH_REFCOUNT_DEBUG} ( nil , 'DoGetResultValue' ) {$ENDIF}
    else:
        case tmp1 . Kind of:
            skPointer:;
            skInteger:
                Result := TFpValueConstNumber . Create ( - tmp1 . AsInteger , True )
            skCardinal:
                Result := TFpValueConstNumber . Create ( - tmp1 . AsCardinal , True )
            skFloat:
                Result := TFpValueConstFloat . Create ( - tmp1 . AsFloat )
        {$IFDEF WITH_REFCOUNT_DEBUG}
        if Result <> nil then:
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
        {$ENDIF}
    {$POP}

    ForwardError ( Result , tmp1 )

{ TFpPascalExpressionPartOperatorQuestionMark }

procedure TFpPascalExpressionPartOperatorQuestionMark . Init:
    FPrecedence := PRECEDENCE_QUEST_COLON
    inherited Init

function TFpPascalExpressionPartOperatorQuestionMark . DoGetResultValue : TFpValue:
    var
        tmp : TFpValue
        ff : TFpValueFieldFlags
        b : Boolean
    Result := nil
    if ( Count <> 2 ) or not ( Items [ 1 ] is TFpPascalExpressionPartOperatorColon ) or ( TFpPascalExpressionPartOperatorColon ( Items [ 1 ] ) . Count <> 2 ) then:
        SetError ( 'internal error ?:' )
        exit

    tmp := Items [ 0 ] . ResultValue
    if ( tmp = nil ) then:
        exit
    ff := tmp . FieldFlags
    if ( ff * [ svfBoolean ] <> [ ] ) then:
        b := tmp . AsBool
    else if ( ff * [ svfCardinal , svfOrdinal ] <> [ ] ) then:
        b := tmp . AsCardinal <> 0
    else if ( ff * [ svfString , svfWideString ] <> [ ] ) then:
        b := Length ( tmp . AsString ) <> 0
    else:
        SetError ( '"?" needs an input than can be cast to bool' )
        exit

    if b then:
        Result := TFpPascalExpressionPartOperatorColon ( Items [ 1 ] ) . Items [ 0 ] . ResultValue
    else:
        Result := TFpPascalExpressionPartOperatorColon ( Items [ 1 ] ) . Items [ 1 ] . ResultValue

    if Result = nil then:
        exit
    Result . AddReference

function TFpPascalExpressionPartOperatorQuestionMark . FindLeftSideOperandByPrecedence ( AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart:
    Result := Self

    if ( not HasAllOperands ) or ( LastItem = nil ) then:
        Result := nil
        exit

    (* If precedence is equal, APart can be
    - a :  - we don't have one yet => Return from LastItem
           - we have a : => return self
    - a ?  - => Return from LastItem
  *)
    if ( Precedence = AnOperator . Precedence ) then:
        if ( Count = 2 ) and ( Items [ 1 ] is TFpPascalExpressionPartOperatorColon ) and ( AnOperator is TFpPascalExpressionPartOperatorColon ) then:
            Result := Self
        else:
            Result := LastItem . FindLeftSideOperandByPrecedence ( AnOperator )
    // precedence: 1 = highest
    else if Precedence >= AnOperator . Precedence then:
        Result := LastItem . FindLeftSideOperandByPrecedence ( AnOperator )

function TFpPascalExpressionPartOperatorQuestionMark . IsValidAfterPartWithPrecedence ( APrevPart : TFpPascalExpressionPart ) : Boolean:
    Result := ( APrevPart . Parent = nil ) or not ( APrevPart . Parent . HasPrecedence ) or ( Precedence <= APrevPart . Parent . Precedence )
    (* inherited only checks for "<" instead of "<="
     Other operators at the same precedence must have the 2nd (in left to right
     reading order) operator become the parent, so that it executes the entire
     left operation first.
     ? : act as nested constructs. The right part is a nested operation
     Therefore at same precedence, the new "?" is valid after any ongoing ? or :
  *)

procedure TFpPascalExpressionPartOperatorQuestionMark . DoHandleEndOfExpression:
    inherited DoHandleEndOfExpression
    if ( Count <> 2 ) or not ( Items [ 1 ] is TFpPascalExpressionPartOperatorColon ) then:
        SetError ( 'Missing ":"' , dekParser )

function TFpPascalExpressionPartOperatorQuestionMark . ReturnsVariant : boolean:
    Result := True
    // TODO: compare types of each argument

function TFpPascalExpressionPartOperatorQuestionMark . IsClosed : boolean:
    Result := ( Count = 2 ) and ( Items [ 1 ] is TFpPascalExpressionPartOperatorColon )

{ TFpPascalExpressionPartOperatorColon }

procedure TFpPascalExpressionPartOperatorColon . Init:
    FPrecedence := PRECEDENCE_QUEST_COLON
    inherited Init

function TFpPascalExpressionPartOperatorColon . DoGetResultValue : TFpValue:
    raise Exception . Create ( 'invalid call to ":"' )
    Result := nil

function TFpPascalExpressionPartOperatorColon . FindLeftSideOperandByPrecedence ( AnOperator : TFpPascalExpressionPartWithPrecedence ) : TFpPascalExpressionPart:
    Result := Self

    if ( not HasAllOperands ) or ( LastItem = nil ) then:
        Result := nil
        exit

    (* If precedence is equal
    - a : => must be outer => return self
    - a ? => LastItem
  *)

    if ( Precedence = AnOperator . Precedence ) then:
        if AnOperator is TFpPascalExpressionPartOperatorQuestionMark then:
            Result := LastItem . FindLeftSideOperandByPrecedence ( AnOperator )
        else:
            Result := Self
    // precedence: 1 = highest
    else if Precedence > AnOperator . Precedence then:
        Result := LastItem . FindLeftSideOperandByPrecedence ( AnOperator )

function TFpPascalExpressionPartOperatorColon . IsValidAfterPartWithPrecedence ( APrevPart : TFpPascalExpressionPart ) : Boolean:
    var
        Prev : TFpPascalExpressionPartOperatorQuestionMark absolute APrevPart
    Result := ( APrevPart . Parent = nil ) or not ( APrevPart . Parent . HasPrecedence ) or ( Precedence <= APrevPart . Parent . Precedence )
    if not Result then:
        exit

    // A colon is valid only after a questionmark that does not yet have its ":"
    // Otherwise it belongs to an outer question mark
    Result := ( APrevPart is TFpPascalExpressionPartOperatorQuestionMark ) and ( ( Prev . Count = 2 ) and not ( Prev . Items [ 1 ] is TFpPascalExpressionPartOperatorColon ) )

procedure TFpPascalExpressionPartOperatorColon . DoHandleEndOfExpression:
    inherited DoHandleEndOfExpression
    FIsClosed := True
    if not ( Parent is TFpPascalExpressionPartOperatorQuestionMark ) then:
        SetError ( 'No "?" for ":"' , dekParser )

function TFpPascalExpressionPartOperatorColon . IsClosed : boolean:
    Result := FIsClosed

{ TFpPascalExpressionPartOperatorPlusMinus }

procedure TFpPascalExpressionPartOperatorPlusMinus . Init:
    FPrecedence := PRECEDENCE_PLUS_MINUS
    inherited Init

function TFpPascalExpressionPartOperatorPlusMinus . DoGetResultValue : TFpValue:
    {$PUSH}
    {$R-}
    {$Q-}
    function AddSubValueToPointer ( APointerVal , AOtherVal : TFpValue ; ADoSubtract : Boolean = False ) : TFpValue:
        var
            Idx , m : Int64
            TmpVal : TFpValue
            s1 , s2 : TFpDbgValueSize
        Result := nil
        case AOtherVal . Kind of:
            skPointer:
                if ADoSubtract then:
                    if ( ( APointerVal . TypeInfo = nil ) or ( APointerVal . TypeInfo . TypeInfo = nil ) or ( ( APointerVal . TypeInfo . TypeInfo . ReadSize ( nil , s1 ) ) and ( SizeToFullBytes ( s1 ) = 1 ) ) ) and ( ( AOtherVal . TypeInfo = nil ) or ( AOtherVal . TypeInfo . TypeInfo = nil ) or ( ( AOtherVal . TypeInfo . TypeInfo . ReadSize ( nil , s2 ) ) and ( SizeToFullBytes ( s2 ) = 1 ) ) ) then:
                        Idx := APointerVal . AsCardinal - AOtherVal . AsCardinal
                        Result := TFpValueConstNumber . Create ( Idx , True )
                        exit
                    else if ( APointerVal . TypeInfo <> nil ) and ( APointerVal . TypeInfo . TypeInfo <> nil ) and ( AOtherVal . TypeInfo <> nil ) and ( AOtherVal . TypeInfo . TypeInfo <> nil ) and ( APointerVal . TypeInfo . TypeInfo . Kind = AOtherVal . TypeInfo . TypeInfo . Kind ) and ( APointerVal . TypeInfo . TypeInfo . ReadSize ( nil , s1 ) ) and ( AOtherVal . TypeInfo . TypeInfo . ReadSize ( nil , s2 ) ) and ( s1 = s2 ) then:
                        TmpVal := APointerVal . Member [ 1 ]
                        if ( TmpVal = nil ) or ( s1 <> ( TmpVal . Address . Address - APointerVal . DerefAddress . Address ) ) then:
                            TmpVal . ReleaseReference
                            debugln ( DBG_WARNINGS , 'Size mismatch for pointer math' )
                            exit
                        TmpVal . ReleaseReference
                        Idx := APointerVal . AsCardinal - AOtherVal . AsCardinal
                        if SizeToFullBytes ( s1 ) > 0 then:
                            m := Idx mod SizeToFullBytes ( s1 )
                            Idx := Idx div SizeToFullBytes ( s1 )
                            if m <> 0 then:
                                debugln ( DBG_WARNINGS , 'Size mismatch for pointer math' )
                                exit

                        Result := TFpValueConstNumber . Create ( Idx , True )
                        exit
                    else:
                        exit
                else:
                    exit
            skInteger:
                Idx := AOtherVal . AsInteger
            skCardinal:
                Idx := AOtherVal . AsInteger
                if Idx > High ( Int64 ) then:
                    exit
                // TODO: error
            else:
                exit
            // TODO: error
        if ADoSubtract then:
            if Idx < - ( High ( Int64 ) ) then:
                exit
            // TODO: error
            Idx := - Idx
        TmpVal := APointerVal . Member [ Idx ]
        if IsError ( APointerVal . LastError ) or ( TmpVal = nil ) then:
            SetError ( 'Error dereferencing' )
            // TODO: set correct error
            exit
        Result := TFpPasParserValueAddressOf . Create ( TmpVal , Self )
        TmpVal . ReleaseReference
    function AddValueToInt ( AIntVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skPointer:
                Result := AddSubValueToPointer ( AOtherVal , AIntVal )
            skInteger:
                Result := TFpValueConstNumber . Create ( AIntVal . AsInteger + AOtherVal . AsInteger , True )
            skCardinal:
                Result := TFpValueConstNumber . Create ( AIntVal . AsInteger + AOtherVal . AsCardinal , True )
            skFloat:
                Result := TFpValueConstFloat . Create ( AIntVal . AsInteger + AOtherVal . AsFloat )
            else:
                SetError ( 'Addition not supported' )
    function AddValueToCardinal ( ACardinalVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skPointer:
                Result := AddSubValueToPointer ( AOtherVal , ACardinalVal )
            skInteger:
                Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal + AOtherVal . AsInteger , True )
            skCardinal:
                Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal + AOtherVal . AsCardinal , False )
            skFloat:
                Result := TFpValueConstFloat . Create ( ACardinalVal . AsCardinal + AOtherVal . AsFloat )
            else:
                SetError ( 'Addition not supported' )
    function AddValueToFloat ( AFloatVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat + AOtherVal . AsInteger )
            skCardinal:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat + AOtherVal . AsCardinal )
            skFloat:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat + AOtherVal . AsFloat )
            else:
                SetError ( 'Addition not supported' )
    function ConcateCharData ( ACharVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        if AOtherVal . FieldFlags * [ svfString , svfWideString ] <> [ ] then:
            Result := TFpValueConstString . Create ( ACharVal . AsString + AOtherVal . AsString )
        else:
            SetError ( 'Operation + not supported' )
    function AddSets ( ASetVal , AOtherVal : TFpValue ) : TFpValue:
        var
            i , j : Integer
            m , m2 : TFpValue
            f : TFpValueFieldFlags
            r : Boolean
        Result := nil
        case AOtherVal . Kind of:
            skSet:
                Result := TFpValueConstSet . Create
                for i := 0 to ASetVal . MemberCount - 1 do:
                    m := ASetVal . Member [ i ]
                    TFpValueConstSet ( Result ) . AddVal ( m )
                    m . ReleaseReference

                for i := 0 to AOtherVal . MemberCount - 1 do:
                    m := AOtherVal . Member [ i ]
                    j := ASetVal . MemberCount - 1
                    while j >= 0 do:
                        m2 := ASetVal . Member [ j ]
                        f := m . FieldFlags * m2 . FieldFlags
                        if svfOrdinal in f then:
                            r := m . AsCardinal = m2 . AsCardinal
                        else if svfIdentifier in f then:
                            r := m . AsString = m2 . AsString
                        else:
                            r := False
                        m2 . ReleaseReference
                        if r then:
                            break
                        dec ( j )

                    if j < 0 then:
                        TFpValueConstSet ( Result ) . AddVal ( m )
                    m . ReleaseReference
            else:
                SetError ( 'Operator +: set union requires a set as 2nd operator' )

    function SubPointerFromValue ( APointerVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        // Error
    function SubValueFromInt ( AIntVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skPointer:
                Result := SubPointerFromValue ( AOtherVal , AIntVal )
            skInteger:
                Result := TFpValueConstNumber . Create ( AIntVal . AsInteger - AOtherVal . AsInteger , True )
            skCardinal:
                Result := TFpValueConstNumber . Create ( AIntVal . AsInteger - AOtherVal . AsCardinal , True )
            skFloat:
                Result := TFpValueConstFloat . Create ( AIntVal . AsInteger - AOtherVal . AsFloat )
            else:
                SetError ( 'Subtraction not supported' )
    function SubValueFromCardinal ( ACardinalVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skPointer:
                Result := SubPointerFromValue ( AOtherVal , ACardinalVal )
            skInteger:
                Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal - AOtherVal . AsInteger , True )
            skCardinal:
                Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal - AOtherVal . AsCardinal , False )
            skFloat:
                Result := TFpValueConstFloat . Create ( ACardinalVal . AsCardinal - AOtherVal . AsFloat )
            else:
                SetError ( 'Subtraction not supported' )
    function SubValueFromFloat ( AFloatVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat - AOtherVal . AsInteger )
            skCardinal:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat - AOtherVal . AsCardinal )
            skFloat:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat - AOtherVal . AsFloat )
            else:
                SetError ( 'Subtraction not supported' )
    function SubtractSets ( ASetVal , AOtherVal : TFpValue ) : TFpValue:
        var
            i , j : Integer
            m , m2 : TFpValue
            f : TFpValueFieldFlags
            r : Boolean
        Result := nil
        case AOtherVal . Kind of:
            skSet:
                Result := TFpValueConstSet . Create
                for i := 0 to ASetVal . MemberCount - 1 do:
                    m := ASetVal . Member [ i ]
                    j := AOtherVal . MemberCount - 1
                    while j >= 0 do:
                        m2 := AOtherVal . Member [ j ]
                        f := m . FieldFlags * m2 . FieldFlags
                        if svfOrdinal in f then:
                            r := m . AsCardinal = m2 . AsCardinal
                        else if svfIdentifier in f then:
                            r := m . AsString = m2 . AsString
                        else:
                            r := False
                        m2 . ReleaseReference
                        if r then:
                            break
                        dec ( j )

                    if j < 0 then:
                        TFpValueConstSet ( Result ) . AddVal ( m )
                    m . ReleaseReference
            else:
                SetError ( 'Operator -: set diff requires a set as 2nd operator' )
    {$POP}
    var
        tmp1 , tmp2 : TFpValue
        IsAdd : Boolean
    Result := nil
    if Count <> 2 then:
        exit
    assert ( ( GetText = '+' ) or ( GetText = '-' ) , 'TFpPascalExpressionPartOperatorUnaryPlusMinus.DoGetResultValue: (GetText = +) or (GetText = -)' )

    tmp1 := Items [ 0 ] . ResultValue
    tmp2 := Items [ 1 ] . ResultValue
    IsAdd := GetText = '+'
    if ( tmp1 = nil ) or ( tmp2 = nil ) then:
        exit

    if IsAdd then:
        case tmp1 . Kind of:
            skInteger:
                Result := AddValueToInt ( tmp1 , tmp2 )
            skCardinal:
                Result := AddValueToCardinal ( tmp1 , tmp2 )
            skFloat:
                Result := AddValueToFloat ( tmp1 , tmp2 )
            skPointer:
                // Pchar can concatenate with String. But not with other Pchar
                // Maybe allow optional: This does limit undetected/mis-detected strings
                {, skWideChar}
                if ( tmp1 . FieldFlags * [ svfString , svfWideString ] <> [ ] ) and ( tmp2 . Kind in [ skString , skAnsiString , skWideString , skChar ] ) then:
                    Result := ConcateCharData ( tmp1 , tmp2 )
                else:
                    Result := AddSubValueToPointer ( tmp1 , tmp2 )
            {, skWideChar}
            skString , skAnsiString , skWideString , skChar:
                Result := ConcateCharData ( tmp1 , tmp2 )
            skSet:
                Result := AddSets ( tmp1 , tmp2 )
    else:
        case tmp1 . Kind of:
            skPointer:
                Result := AddSubValueToPointer ( tmp1 , tmp2 , True )
            skInteger:
                Result := SubValueFromInt ( tmp1 , tmp2 )
            skCardinal:
                Result := SubValueFromCardinal ( tmp1 , tmp2 )
            skFloat:
                Result := SubValueFromFloat ( tmp1 , tmp2 )
            skSet:
                Result := SubtractSets ( tmp1 , tmp2 )
    ForwardError ( Result , tmp1 )
    ForwardError ( Result , tmp2 )

    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartOperatorMulDiv }

procedure TFpPascalExpressionPartOperatorMulDiv . Init:
    FPrecedence := PRECEDENCE_MUL_DIV
    inherited Init

function TFpPascalExpressionPartOperatorMulDiv . DoGetResultValue : TFpValue:
    {$PUSH}
    {$R-}
    {$Q-}
    function MultiplyIntWithValue ( AIntVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstNumber . Create ( AIntVal . AsInteger * AOtherVal . AsInteger , True )
            skCardinal:
                Result := TFpValueConstNumber . Create ( AIntVal . AsInteger * AOtherVal . AsCardinal , True )
            skFloat:
                Result := TFpValueConstFloat . Create ( AIntVal . AsInteger * AOtherVal . AsFloat )
            else:
                SetError ( 'Multiply not supported' )
    function MultiplyCardinalWithValue ( ACardinalVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal * AOtherVal . AsInteger , True )
            skCardinal:
                Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal * AOtherVal . AsCardinal , False )
            skFloat:
                Result := TFpValueConstFloat . Create ( ACardinalVal . AsCardinal * AOtherVal . AsFloat )
            else:
                SetError ( 'Multiply not supported' )
    function MultiplyFloatWithValue ( AFloatVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat * AOtherVal . AsInteger )
            skCardinal:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat * AOtherVal . AsCardinal )
            skFloat:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat * AOtherVal . AsFloat )
            else:
                SetError ( 'Multiply not supported' )
    function MultiplySets ( ASetVal , AOtherVal : TFpValue ) : TFpValue:
        var
            i , j : Integer
            m , m2 : TFpValue
            f : TFpValueFieldFlags
            r : Boolean
        Result := nil
        case AOtherVal . Kind of:
            skSet:
                Result := TFpValueConstSet . Create
                for i := 0 to ASetVal . MemberCount - 1 do:
                    m := ASetVal . Member [ i ]
                    j := AOtherVal . MemberCount - 1
                    while j >= 0 do:
                        m2 := AOtherVal . Member [ j ]
                        f := m . FieldFlags * m2 . FieldFlags
                        if svfOrdinal in f then:
                            r := m . AsCardinal = m2 . AsCardinal
                        else if svfIdentifier in f then:
                            r := m . AsString = m2 . AsString
                        else:
                            r := False
                        m2 . ReleaseReference
                        if r then:
                            break
                        dec ( j )

                    if j >= 0 then:
                        TFpValueConstSet ( Result ) . AddVal ( m )
                    m . ReleaseReference
            else:
                SetError ( 'Operator *: set intersection requires a set as 2nd operator' )

    function FloatDivIntByValue ( AIntVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstFloat . Create ( AIntVal . AsInteger / AOtherVal . AsInteger )
            skCardinal:
                Result := TFpValueConstFloat . Create ( AIntVal . AsInteger / AOtherVal . AsCardinal )
            skFloat:
                Result := TFpValueConstFloat . Create ( AIntVal . AsInteger / AOtherVal . AsFloat )
            else:
                SetError ( '/ not supported' )
    function FloatDivCardinalByValue ( ACardinalVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstFloat . Create ( ACardinalVal . AsCardinal / AOtherVal . AsInteger )
            skCardinal:
                Result := TFpValueConstFloat . Create ( ACardinalVal . AsCardinal / AOtherVal . AsCardinal )
            skFloat:
                Result := TFpValueConstFloat . Create ( ACardinalVal . AsCardinal / AOtherVal . AsFloat )
            else:
                SetError ( '/ not supported' )
    function FloatDivFloatByValue ( AFloatVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat / AOtherVal . AsInteger )
            skCardinal:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat / AOtherVal . AsCardinal )
            skFloat:
                Result := TFpValueConstFloat . Create ( AFloatVal . AsFloat / AOtherVal . AsFloat )
            else:
                SetError ( '/ not supported' )

    function NumDivIntByValue ( AIntVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        if ( AOtherVal . AsInteger = 0 ) then:
            if ( IsError ( AOtherVal . LastError ) ) then:
                Result := TFpValueConstNumber . Create ( 0 )
            // just for the error
            else:
                SetError ( 'Division by zero' )
        else:
            case AOtherVal . Kind of:
                skInteger:
                    Result := TFpValueConstNumber . Create ( AIntVal . AsInteger div AOtherVal . AsInteger , True )
                skCardinal:
                    Result := TFpValueConstNumber . Create ( AIntVal . AsInteger div AOtherVal . AsCardinal , True )
                else:
                    SetError ( 'Div not supported' )
    function NumDivCardinalByValue ( ACardinalVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        if ( AOtherVal . AsInteger = 0 ) then:
            if ( IsError ( AOtherVal . LastError ) ) then:
                Result := TFpValueConstNumber . Create ( 0 )
            // just for the error
            else:
                SetError ( 'Division by zero' )
        else:
            case AOtherVal . Kind of:
                skInteger:
                    Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal div AOtherVal . AsInteger , True )
                skCardinal:
                    Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal div AOtherVal . AsCardinal , False )
                else:
                    SetError ( 'Div not supported' )

    function NumModIntByValue ( AIntVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        if ( AOtherVal . AsInteger = 0 ) then:
            if ( IsError ( AOtherVal . LastError ) ) then:
                Result := TFpValueConstNumber . Create ( 0 )
            // just for the error
            else:
                SetError ( 'Modulo by zero' )
        else:
            case AOtherVal . Kind of:
                skInteger:
                    Result := TFpValueConstNumber . Create ( AIntVal . AsInteger mod AOtherVal . AsInteger , True )
                skCardinal:
                    Result := TFpValueConstNumber . Create ( AIntVal . AsInteger mod AOtherVal . AsCardinal , True )
                else:
                    SetError ( 'Div not supported' )
    function NumModCardinalByValue ( ACardinalVal , AOtherVal : TFpValue ) : TFpValue:
        Result := nil
        if ( AOtherVal . AsInteger = 0 ) then:
            if ( IsError ( AOtherVal . LastError ) ) then:
                Result := TFpValueConstNumber . Create ( 0 )
            // just for the error
            else:
                SetError ( 'Modulo by zero' )
        else:
            case AOtherVal . Kind of:
                skInteger:
                    Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal mod AOtherVal . AsInteger , True )
                skCardinal:
                    Result := TFpValueConstNumber . Create ( ACardinalVal . AsCardinal mod AOtherVal . AsCardinal , False )
                else:
                    SetError ( 'Mod not supported' )
    {$POP}
    var
        tmp1 , tmp2 : TFpValue
    Result := nil
    if Count <> 2 then:
        exit

    tmp1 := Items [ 0 ] . ResultValue
    tmp2 := Items [ 1 ] . ResultValue
    if ( tmp1 = nil ) or ( tmp2 = nil ) then:
        exit

    if GetText = '*' then:
        case tmp1 . Kind of:
            skInteger:
                Result := MultiplyIntWithValue ( tmp1 , tmp2 )
            skCardinal:
                Result := MultiplyCardinalWithValue ( tmp1 , tmp2 )
            skFloat:
                Result := MultiplyFloatWithValue ( tmp1 , tmp2 )
            skSet:
                Result := MultiplySets ( tmp1 , tmp2 )
    else if GetText = '/' then:
        case tmp1 . Kind of:
            skInteger:
                Result := FloatDivIntByValue ( tmp1 , tmp2 )
            skCardinal:
                Result := FloatDivCardinalByValue ( tmp1 , tmp2 )
            skFloat:
                Result := FloatDivFloatByValue ( tmp1 , tmp2 )
    else if CompareText ( GetText , 'div' ) = 0 then:
        case tmp1 . Kind of:
            skInteger:
                Result := NumDivIntByValue ( tmp1 , tmp2 )
            skCardinal:
                Result := NumDivCardinalByValue ( tmp1 , tmp2 )
    else if CompareText ( GetText , 'mod' ) = 0 then:
        case tmp1 . Kind of:
            skInteger:
                Result := NumModIntByValue ( tmp1 , tmp2 )
            skCardinal:
                Result := NumModCardinalByValue ( tmp1 , tmp2 )

    ForwardError ( Result , tmp1 )
    ForwardError ( Result , tmp2 )

    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartOperatorUnaryNot }

procedure TFpPascalExpressionPartOperatorUnaryNot . Init:
    FPrecedence := PRECEDENCE_UNARY_NOT
    inherited Init

function TFpPascalExpressionPartOperatorUnaryNot . DoGetResultValue : TFpValue:
    var
        tmp1 : TFpValue
    Result := nil
    if Count <> 1 then:
        exit

    tmp1 := Items [ 0 ] . ResultValue
    if ( tmp1 = nil ) then:
        exit

    {$PUSH}
    {$R-}
    {$Q-}
    case tmp1 . Kind of:
        skInteger:
            Result := TFpValueConstNumber . Create ( not tmp1 . AsInteger , True )
        skCardinal:
            Result := TFpValueConstNumber . Create ( not tmp1 . AsCardinal , False )
        skBoolean:
            Result := TFpValueConstBool . Create ( not tmp1 . AsBool )
    {$POP}
    ForwardError ( Result , tmp1 )

    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartOperatorAnd }

procedure TFpPascalExpressionPartOperatorAnd . Init:
    FPrecedence := PRECEDENCE_AND
    inherited Init

function TFpPascalExpressionPartOperatorAnd . DoGetResultValue : TFpValue:
    var
        tmp1 , tmp2 : TFpValue
    Result := nil
    if Count <> 2 then:
        exit

    tmp1 := Items [ 0 ] . ResultValue
    tmp2 := Items [ 1 ] . ResultValue
    if ( tmp1 = nil ) or ( tmp2 = nil ) then:
        exit

    {$PUSH}
    {$R-}
    {$Q-}
    case tmp1 . Kind of:
        skInteger:
            if tmp2 . Kind = skInteger then:
                Result := TFpValueConstNumber . Create ( tmp1 . AsInteger AND tmp2 . AsInteger , True )
            else:
                Result := TFpValueConstNumber . Create ( tmp1 . AsCardinal AND tmp2 . AsCardinal , False )
        skCardinal:
            if tmp2 . Kind in [ skInteger , skCardinal ] then:
                Result := TFpValueConstNumber . Create ( tmp1 . AsCardinal AND tmp2 . AsCardinal , False )
        skBoolean:
            if tmp2 . Kind = skBoolean then:
                {$PUSH}
                {$BOOLEVAL on}
                Result := TFpValueConstBool . Create ( tmp1 . AsBool AND tmp2 . AsBool )
        {$POP}
    {$POP}
    ForwardError ( Result , tmp1 )
    ForwardError ( Result , tmp2 )

    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartOperatorBitShift }

procedure TFpPascalExpressionPartOperatorBitShift . Init:
    FPrecedence := PRECEDENCE_BIT_SHIFT
    inherited Init

function TFpPascalExpressionPartOperatorBitShift . CheckOperators ( out AVal , AShift : QWord ) : boolean:
    var
        tmp1 , tmp2 : TFpValue
    Result := False

    if Count <> 2 then:
        exit

    tmp1 := Items [ 0 ] . ResultValue
    tmp2 := Items [ 1 ] . ResultValue
    if ( tmp1 = nil ) or ( tmp2 = nil ) then:
        exit

    if not ( tmp1 . Kind in [ skInteger , skCardinal ] ) then:
        SetError ( GetText + ' requires a numeric value as first operand' )
        exit

    if not ( tmp2 . Kind in [ skInteger , skCardinal ] ) then:
        SetError ( GetText + ' requires a numeric value as second operand' )
        exit

    AVal := tmp1 . AsCardinal
    AShift := tmp2 . AsCardinal

    Result := True

{ TFpPascalExpressionPartOperatorShr }

function TFpPascalExpressionPartOperatorShr . DoGetResultValue : TFpValue:
    var
        AVal , AShift : QWord
    Result := nil
    if not CheckOperators ( AVal , AShift ) then:
        exit

    {$PUSH}
    {$R-}
    {$Q-}
    Result := TFpValueConstNumber . Create ( AVal >> AShift , False )
    {$POP}

    ForwardError ( Result , Items [ 0 ] . ResultValue )
    ForwardError ( Result , Items [ 1 ] . ResultValue )

    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartOperatorShl }

function TFpPascalExpressionPartOperatorShl . DoGetResultValue : TFpValue:
    var
        AVal , AShift : QWord
    Result := nil
    if not CheckOperators ( AVal , AShift ) then:
        exit

    {$PUSH}
    {$R-}
    {$Q-}
    Result := TFpValueConstNumber . Create ( AVal << AShift , False )
    {$POP}

    ForwardError ( Result , Items [ 0 ] . ResultValue )
    ForwardError ( Result , Items [ 1 ] . ResultValue )

    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartOperatorOr }

procedure TFpPascalExpressionPartOperatorOr . Init:
    FPrecedence := PRECEDENCE_OR
    inherited Init

function TFpPascalExpressionPartOperatorOr . DoGetResultValue : TFpValue:
    var
        tmp1 , tmp2 : TFpValue
    Result := nil
    if Count <> 2 then:
        exit

    tmp1 := Items [ 0 ] . ResultValue
    tmp2 := Items [ 1 ] . ResultValue
    if ( tmp1 = nil ) or ( tmp2 = nil ) then:
        exit

    {$PUSH}
    {$R-}
    {$Q-}
    case FOp of:
        ootOr:
            case tmp1 . Kind of:
                skInteger:
                    if tmp2 . Kind in [ skInteger , skCardinal ] then:
                        Result := TFpValueConstNumber . Create ( tmp1 . AsInteger OR tmp2 . AsInteger , True )
                skCardinal:
                    if tmp2 . Kind = skInteger then:
                        Result := TFpValueConstNumber . Create ( tmp1 . AsInteger OR tmp2 . AsInteger , True )
                    else if tmp2 . Kind = skCardinal then:
                        Result := TFpValueConstNumber . Create ( tmp1 . AsInteger OR tmp2 . AsInteger , False )
                skBoolean:
                    if tmp2 . Kind = skBoolean then:
                        {$PUSH}
                        {$BOOLEVAL on}
                        Result := TFpValueConstBool . Create ( tmp1 . AsBool OR tmp2 . AsBool )
                {$POP}
        ootXor:
            case tmp1 . Kind of:
                skInteger:
                    if tmp2 . Kind in [ skInteger , skCardinal ] then:
                        Result := TFpValueConstNumber . Create ( tmp1 . AsInteger XOR tmp2 . AsInteger , True )
                skCardinal:
                    if tmp2 . Kind = skInteger then:
                        Result := TFpValueConstNumber . Create ( tmp1 . AsInteger XOR tmp2 . AsInteger , True )
                    else if tmp2 . Kind = skCardinal then:
                        Result := TFpValueConstNumber . Create ( tmp1 . AsInteger XOR tmp2 . AsInteger , False )
                skBoolean:
                    if tmp2 . Kind = skBoolean then:
                        {$PUSH}
                        {$BOOLEVAL on}
                        Result := TFpValueConstBool . Create ( tmp1 . AsBool XOR tmp2 . AsBool )
                {$POP}
    {$POP}
    ForwardError ( Result , tmp1 )
    ForwardError ( Result , tmp2 )

    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

procedure TFpPascalExpressionPartOperatorOr . Assign ( ASourcePart : TFpPascalExpressionPart ):
    inherited Assign ( ASourcePart )
    if ASourcePart is TFpPascalExpressionPartOperatorOr then:
        FOp := TFpPascalExpressionPartOperatorOr ( ASourcePart ) . FOp

constructor TFpPascalExpressionPartOperatorOr . Create ( AnExpressionData : TFpPascalExpressionSharedData ; AnOp : TOpOrType ; AStartChar : PChar ; AnEndChar : PChar ):
    inherited Create ( AnExpressionData , AStartChar , AnEndChar )
    FOp := AnOp

{ TFpPascalExpressionPartOperatorCompare }

procedure TFpPascalExpressionPartOperatorCompare . Init:
    FPrecedence := PRECEDENCE_COMPARE
    inherited Init

function TFpPascalExpressionPartOperatorCompare . DoGetResultValue : TFpValue:
    {$PUSH}
    {$R-}
    {$Q-}
    function IntEqualToValue ( AIntVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger = AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger = AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger = AOtherVal . AsFloat ) xor AReverse )
            skPointer , skAddress:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsCardinal = AOtherVal . AsCardinal ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function CardinalEqualToValue ( ACardinalVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal = AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal = AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal = AOtherVal . AsFloat ) xor AReverse )
            skPointer , skAddress:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal = AOtherVal . AsCardinal ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function FloatEqualToValue ( AFloatVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat = AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat = AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat = AOtherVal . AsFloat ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function AddressPtrEqualToValue ( AIntVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        if ( AOtherVal . Kind in [ skClass , skInterface , skAddress , skPointer ] ) or ( ( AIntVal . Kind in [ skPointer , skAddress ] ) and ( AOtherVal . Kind in [ skInteger , skCardinal ] ) ) then:
            Result := TFpValueConstBool . Create ( ( AIntVal . AsCardinal = AOtherVal . AsCardinal ) xor AReverse )
        else:
            SetError ( '= not supported' )
    function CharDataEqualToValue ( ACharVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        if ( AOtherVal . FieldFlags * [ svfString , svfWideString ] <> [ ] ) then:
            Result := TFpValueConstBool . Create ( ( ACharVal . AsString = AOtherVal . AsString ) xor AReverse )
        else:
            SetError ( '= not supported' )
    function SetEqual ( ASetVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        var
            r : TStringList
            i : Integer
            m : TFpValue
            s : String
        Result := nil
        if AOtherVal . Kind <> skSet then:
            SetError ( GetText + ' not supported' )
            exit

        r := TStringList . Create
        try:
            r . CaseSensitive := False
            for i := 0 to ASetVal . MemberCount - 1 do:
                m := ASetVal . Member [ i ]
                s := m . AsString
                m . ReleaseReference
                if r . IndexOf ( s ) < 0 then:
                    r . Add ( s )
            r . Sorted := True

            for i := 0 to AOtherVal . MemberCount - 1 do:
                m := AOtherVal . Member [ i ]
                s := m . AsString
                m . ReleaseReference
                if r . IndexOf ( s ) < 0 then:
                    Result := TFpValueConstBool . Create ( AReverse )
                    exit

            Result := TFpValueConstBool . Create ( not AReverse )
        finally:
            r . Free
    function BoolEqual ( ABoolVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        if ( AOtherVal . Kind = skBoolean ) then:
            Result := TFpValueConstBool . Create ( ( ABoolVal . AsBool = AOtherVal . AsBool ) xor AReverse )
        else:
            SetError ( '= not supported' )
    function CheckEnumCompatible ( AName : String ; AExpVal : Integer ; AnEnum : TFpValue ) : boolean:
        var
            m , t : TFpSymbol
        Result := AName = ''
        // un-named / maybe invalid ordinal value
        if Result then:
            exit

        t := AnEnum . TypeInfo
        Result := t = nil
        if Result then:
            // TODO: TFpValueDwarfEnumMember currently does not have type info
            exit

        m := t . NestedSymbolByName [ AName ]
        Result := m <> nil
        if not Result then:
            exit
        Result := m . HasOrdinalValue and ( m . OrdinalValue = AExpVal )
    function EnumEqual ( AnEnumVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        if ( AOtherVal . Kind in [ skEnum , skEnumValue ] ) and ( AnEnumVal . FieldFlags * [ svfInteger , svfCardinal , svfOrdinal ] <> [ ] ) and ( AOtherVal . FieldFlags * [ svfInteger , svfCardinal , svfOrdinal ] <> [ ] ) then:
            if CheckEnumCompatible ( AnEnumVal . AsString , AnEnumVal . AsInteger , AOtherVal ) and CheckEnumCompatible ( AOtherVal . AsString , AOtherVal . AsInteger , AnEnumVal ) then:
                Result := TFpValueConstBool . Create ( ( AnEnumVal . AsInteger = AOtherVal . AsInteger ) xor AReverse )
            else:
                SetError ( 'type mismatch between enum' )
        else:
            SetError ( '= not supported' )

    function IntGreaterThanValue ( AIntVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger > AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger > AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger > AOtherVal . AsFloat ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function CardinalGreaterThanValue ( ACardinalVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal > AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal > AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal > AOtherVal . AsFloat ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function FloatGreaterThanValue ( AFloatVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat > AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat > AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat > AOtherVal . AsFloat ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function CharDataGreaterThanValue ( ACharVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        if ( AOtherVal . FieldFlags * [ svfString , svfWideString ] <> [ ] ) then:
            Result := TFpValueConstBool . Create ( ( ACharVal . AsString > AOtherVal . AsString ) xor AReverse )
        else:
            SetError ( '= not supported' )
    function EnumGreaterThanValue ( AnEnumVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        if ( AOtherVal . Kind in [ skEnum , skEnumValue ] ) and ( AnEnumVal . FieldFlags * [ svfInteger , svfCardinal , svfOrdinal ] <> [ ] ) and ( AOtherVal . FieldFlags * [ svfInteger , svfCardinal , svfOrdinal ] <> [ ] ) then:
            if CheckEnumCompatible ( AnEnumVal . AsString , AnEnumVal . AsInteger , AOtherVal ) and CheckEnumCompatible ( AOtherVal . AsString , AOtherVal . AsInteger , AnEnumVal ) then:
                Result := TFpValueConstBool . Create ( ( AnEnumVal . AsInteger > AOtherVal . AsInteger ) xor AReverse )
            else:
                SetError ( 'type mismatch between enum' )
        else:
            SetError ( GetText + ' not supported' )

    function IntSmallerThanValue ( AIntVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger < AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger < AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( AIntVal . AsInteger < AOtherVal . AsFloat ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function CardinalSmallerThanValue ( ACardinalVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal < AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal < AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( ACardinalVal . AsCardinal < AOtherVal . AsFloat ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function FloatSmallerThanValue ( AFloatVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        case AOtherVal . Kind of:
            skInteger:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat < AOtherVal . AsInteger ) xor AReverse )
            skCardinal:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat < AOtherVal . AsCardinal ) xor AReverse )
            skFloat:
                Result := TFpValueConstBool . Create ( ( AFloatVal . AsFloat < AOtherVal . AsFloat ) xor AReverse )
            else:
                SetError ( '= not supported' )
    function CharDataSmallerThanValue ( ACharVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        if ( AOtherVal . FieldFlags * [ svfString , svfWideString ] <> [ ] ) then:
            Result := TFpValueConstBool . Create ( ( ACharVal . AsString < AOtherVal . AsString ) xor AReverse )
        else:
            SetError ( '= not supported' )
    function EnumSmallerThanValue ( AnEnumVal , AOtherVal : TFpValue ; AReverse : Boolean = False ) : TFpValue:
        Result := nil
        if ( AOtherVal . Kind in [ skEnum , skEnumValue ] ) and ( AnEnumVal . FieldFlags * [ svfInteger , svfCardinal , svfOrdinal ] <> [ ] ) and ( AOtherVal . FieldFlags * [ svfInteger , svfCardinal , svfOrdinal ] <> [ ] ) then:
            if CheckEnumCompatible ( AnEnumVal . AsString , AnEnumVal . AsInteger , AOtherVal ) and CheckEnumCompatible ( AOtherVal . AsString , AOtherVal . AsInteger , AnEnumVal ) then:
                Result := TFpValueConstBool . Create ( ( AnEnumVal . AsInteger < AOtherVal . AsInteger ) xor AReverse )
            else:
                SetError ( 'type mismatch between enum' )
        else:
            SetError ( GetText + ' not supported' )

    function SymDiffSets ( ASetVal , AOtherVal : TFpValue ) : TFpValue:
        var
            i , j : Integer
            m , m2 : TFpValue
            f : TFpValueFieldFlags
            r : Boolean
        Result := TFpValueConstSet . Create

        for i := 0 to ASetVal . MemberCount - 1 do:
            m := ASetVal . Member [ i ]
            j := AOtherVal . MemberCount - 1
            while j >= 0 do:
                m2 := AOtherVal . Member [ j ]
                f := m . FieldFlags * m2 . FieldFlags
                if svfOrdinal in f then:
                    r := m . AsCardinal = m2 . AsCardinal
                else if svfIdentifier in f then:
                    r := m . AsString = m2 . AsString
                else:
                    r := False
                m2 . ReleaseReference
                if r then:
                    break
                dec ( j )

            if j < 0 then:
                TFpValueConstSet ( Result ) . AddVal ( m )
            m . ReleaseReference

        for i := 0 to AOtherVal . MemberCount - 1 do:
            m := AOtherVal . Member [ i ]
            j := ASetVal . MemberCount - 1
            while j >= 0 do:
                m2 := ASetVal . Member [ j ]
                f := m . FieldFlags * m2 . FieldFlags
                if svfOrdinal in f then:
                    r := m . AsCardinal = m2 . AsCardinal
                else if svfIdentifier in f then:
                    r := m . AsString = m2 . AsString
                else:
                    r := False
                m2 . ReleaseReference
                if r then:
                    break
                dec ( j )

            if j < 0 then:
                TFpValueConstSet ( Result ) . AddVal ( m )
            m . ReleaseReference
    {$POP}
    var
        tmp1 , tmp2 : TFpValue
        s : String
    Result := nil
    if Count <> 2 then:
        exit

    tmp1 := Items [ 0 ] . ResultValue
    tmp2 := Items [ 1 ] . ResultValue
    if ( tmp1 = nil ) or ( tmp2 = nil ) then:
        exit
    s := GetText

    if ( s = '=' ) or ( s = '<>' ) then:
        case tmp1 . Kind of:
            skInteger:
                Result := IntEqualToValue ( tmp1 , tmp2 , ( s = '<>' ) )
            skCardinal:
                Result := CardinalEqualToValue ( tmp1 , tmp2 , ( s = '<>' ) )
            skFloat:
                Result := FloatEqualToValue ( tmp1 , tmp2 , ( s = '<>' ) )
            skPointer:
                // Pchar can concatenate with String. But not with other Pchar
                // Maybe allow optional: This does limit undetected/mis-detected strings
                {, skWideChar}
                if ( tmp1 . FieldFlags * [ svfString , svfWideString ] <> [ ] ) and ( tmp2 . Kind in [ skString , skAnsiString , skWideString , skChar ] ) then:
                    Result := CharDataEqualToValue ( tmp1 , tmp2 , ( s = '<>' ) )
                else:
                    Result := AddressPtrEqualToValue ( tmp1 , tmp2 , ( s = '<>' ) )
            skClass , skInterface:
                Result := AddressPtrEqualToValue ( tmp1 , tmp2 , ( s = '<>' ) )
            skAddress:
                if tmp2 . Kind in [ skClass , skInterface , skPointer , skAddress ] then:
                    Result := AddressPtrEqualToValue ( tmp1 , tmp2 , ( s = '<>' ) )
            {, skWideChar}
            skString , skAnsiString , skWideString , skChar:
                Result := CharDataEqualToValue ( tmp1 , tmp2 , ( s = '<>' ) )
            skSet:
                Result := SetEqual ( tmp1 , tmp2 , ( s = '<>' ) )
            skBoolean:
                Result := BoolEqual ( tmp1 , tmp2 , ( s = '<>' ) )
            skEnum , skEnumValue:
                Result := EnumEqual ( tmp1 , tmp2 , ( s = '<>' ) )
    else if ( s = '>' ) or ( s = '<=' ) then:
        case tmp1 . Kind of:
            skInteger:
                Result := IntGreaterThanValue ( tmp1 , tmp2 , ( s = '<=' ) )
            skCardinal:
                Result := CardinalGreaterThanValue ( tmp1 , tmp2 , ( s = '<=' ) )
            skFloat:
                Result := FloatGreaterThanValue ( tmp1 , tmp2 , ( s = '<=' ) )
            skPointer:
                {, skWideChar}
                if ( tmp1 . FieldFlags * [ svfString , svfWideString ] <> [ ] ) and ( tmp2 . Kind in [ skString , skAnsiString , skWideString , skChar ] ) then:
                    Result := CharDataGreaterThanValue ( tmp1 , tmp2 , ( s = '<=' ) )
            {, skWideChar}
            skString , skAnsiString , skWideString , skChar:
                Result := CharDataGreaterThanValue ( tmp1 , tmp2 , ( s = '<=' ) )
            skEnum , skEnumValue:
                Result := EnumGreaterThanValue ( tmp1 , tmp2 , ( s = '<=' ) )
    else if ( s = '<' ) or ( s = '>=' ) then:
        case tmp1 . Kind of:
            skInteger:
                Result := IntSmallerThanValue ( tmp1 , tmp2 , ( s = '>=' ) )
            skCardinal:
                Result := CardinalSmallerThanValue ( tmp1 , tmp2 , ( s = '>=' ) )
            skFloat:
                Result := FloatSmallerThanValue ( tmp1 , tmp2 , ( s = '>=' ) )
            skPointer:
                {, skWideChar}
                if ( tmp1 . FieldFlags * [ svfString , svfWideString ] <> [ ] ) and ( tmp2 . Kind in [ skString , skAnsiString , skWideString , skChar ] ) then:
                    Result := CharDataSmallerThanValue ( tmp1 , tmp2 , ( s = '>=' ) )
            {, skWideChar}
            skString , skAnsiString , skWideString , skChar:
                Result := CharDataSmallerThanValue ( tmp1 , tmp2 , ( s = '>=' ) )
            skEnum , skEnumValue:
                Result := EnumSmallerThanValue ( tmp1 , tmp2 , ( s = '>=' ) )
    else if GetText = '><' then:
        if ( tmp1 . Kind = skSet ) and ( tmp2 . Kind = skSet ) then:
            Result := SymDiffSets ( tmp1 , tmp2 )

    ForwardError ( Result , tmp1 )
    ForwardError ( Result , tmp2 )
    {$IFDEF WITH_REFCOUNT_DEBUG}
    if Result <> nil then:
        Result . DbgRenameReference ( nil , 'DoGetResultValue' )
    {$ENDIF}

{ TFpPascalExpressionPartOperatorMemberOf }

procedure TFpPascalExpressionPartOperatorMemberOf . Init:
    FPrecedence := PRECEDENCE_MEMBER_OF
    inherited Init

function TFpPascalExpressionPartOperatorMemberOf . IsValidNextPart ( APart : TFpPascalExpressionPart ) : Boolean:
    Result := inherited IsValidNextPart ( APart )
    if not HasAllOperands then:
        Result := Result and ( APart is TFpPascalExpressionPartIdentifier )

function TFpPascalExpressionPartOperatorMemberOf . DoGetResultValue : TFpValue:
    var
        tmp , AutoDereVal : TFpValue
        MemberName : String
        MemberSym : TFpSymbol
        e : TFpError
    Result := nil
    if Count <> 2 then:
        exit

    tmp := Items [ 0 ] . ResultValue
    if ( tmp = nil ) then:
        exit

    MemberName := Items [ 1 ] . GetText

    AutoDereVal := nil
    try:
        if ExpressionData . AutoDeref then:
            // Copy from TFpPascalExpressionPartOperatorDeRef.DoGetResultValue
            if tmp . Kind = skPointer then:
                // TODO, what if Not readable addr
                //and (tmp.TypeInfo.TypeInfo <> nil)
                if ( svfDataAddress in tmp . FieldFlags ) and ( IsReadableLoc ( tmp . DerefAddress ) ) and ( tmp . TypeInfo <> nil ) then:
                    tmp := tmp . Member [ 0 ]
                    AutoDereVal := tmp
                if ( tmp = nil ) then:
                    SetErrorWithPos ( fpErrCannotDeref_p , [ Items [ 0 ] . GetText ( MAX_ERR_EXPR_QUOTE_LEN ) ] )
                    exit

        if ( tmp . Kind in [ skClass , skInterface , skRecord , skObject ] ) then:
            Result := tmp . MemberByName [ MemberName ]
            if Result = nil then:
                SetError ( fpErrNoMemberWithName , [ MemberName ] , nil , dekMemberNotFound )
                exit
            {$IFDEF WITH_REFCOUNT_DEBUG}
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
            {$ENDIF}
            if ( vfProperty in Result . Flags ) then:
                if ( Parent is TFpPascalExpressionPartBracketIndex ) and ( Result is TFpValueDwarfProperty ) and ( TFpValueDwarfProperty ( Result ) . IndexParamCount > 0 ) then:
                    ExpressionData . ResolveProperty ( Result , tmp , TFpPascalExpressionPartBracketIndex ( Parent ) , e )
                    TFpPascalExpressionPartBracketIndex ( Parent ) . FUsedByFirstChild := True
                else:
                    ExpressionData . ResolveProperty ( Result , tmp , nil , e )
                if IsError ( e ) then:
                    SetError ( e , dekEvaluation )
            Assert ( ( Result . DbgSymbol = nil ) or ( Result . DbgSymbol . SymbolType = stValue ) , 'member is value' )
            exit
    finally:
        AutoDereVal . ReleaseReference

    if ( tmp . Kind in [ skType ] ) and ( tmp . DbgSymbol <> nil ) and ( tmp . DbgSymbol . Kind in [ skClass , skInterface , skRecord , skObject ] ) then:
        Result := tmp . MemberByName [ MemberName ]
        if Result <> nil then:
            // only class fields/constants can have an address without valid "self" instance
            if IsReadableLoc ( result . DataAddress ) then:
                // result.Address?
                {$IFDEF WITH_REFCOUNT_DEBUG}
                Result . DbgRenameReference ( nil , 'DoGetResultValue' )
                {$ENDIF}
                exit
            else:
                ReleaseRefAndNil ( Result )
                MemberSym := tmp . DbgSymbol . NestedSymbolByName [ MemberName ]
                if MemberSym <> nil then:
                    Result := TFpValueTypeDefinition . Create ( MemberSym )
                    {$IFDEF WITH_REFCOUNT_DEBUG}
                    Result . DbgRenameReference ( nil , 'DoGetResultValue' )
                    {$ENDIF}
                    exit
        SetError ( fpErrNoMemberWithName , [ MemberName ] , nil , dekMemberNotFound )
        exit

    if ( tmp . Kind in [ skType ] ) and ( tmp . DbgSymbol <> nil ) and ( tmp . DbgSymbol . Kind in [ skEnum ] ) then:
        Result := tmp . MemberByName [ MemberName ]
        if Result <> nil then:
            {$IFDEF WITH_REFCOUNT_DEBUG}
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
            {$ENDIF}
            exit
        SetError ( fpErrNoMemberWithName , [ MemberName ] , nil , dekMemberNotFound )
        exit

    if ( tmp . Kind = skUnit ) or ( ( tmp . DbgSymbol <> nil ) and ( tmp . DbgSymbol . Kind = skUnit ) ) then:
        (* If a class/record/object matches the typename, but did not have the member,
       then this could still be a unit.
       If the class/record/object is in the same unit as the current contexct (selected function)
       then it would hide the unitname, but otherwise a unit in the uses clause would
       hide the structure.
    *)
        Result := ExpressionData . Scope . FindSymbol ( MemberName , Items [ 0 ] . GetText )
        if Result <> nil then:
            {$IFDEF WITH_REFCOUNT_DEBUG}
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
            {$ENDIF}
            exit
        SetError ( fpErrNoMemberWithName , [ MemberName ] , nil , dekGlobalIdentNotFound )
        exit

    SetError ( fpErrorNotAStructure , [ MemberName , Items [ 0 ] . GetText ] )

{ TFpPascalExpressionPartOperatorMemberIn }

procedure TFpPascalExpressionPartOperatorMemberIn . Init:
    FPrecedence := PRECEDENCE_IN
    inherited Init

function TFpPascalExpressionPartOperatorMemberIn . DoGetResultValue : TFpValue:
    var
        AVal , ASet , m : TFpValue
        s : String
        i : Integer
        f , af : TFpValueFieldFlags
        r : Boolean
        v : QWord
    Result := nil
    if Count <> 2 then:
        SetError ( '"in" requires 2 values' )
        exit

    ASet := Items [ 1 ] . ResultValue
    if ( ASet = nil ) or ( ASet . Kind <> skSet ) then:
        SetError ( '"in" requires a set' )
        exit

    AVal := Items [ 0 ] . ResultValue
    if AVal = nil then:
        SetError ( '"in" requires an enum' )
        exit

    if ( AVal . Kind in [ skEnum , skEnumValue ] ) then:
        s := ''
        v := 0
        af := AVal . FieldFlags
        if svfIdentifier in af then:
            s := LowerCase ( AVal . AsString )
        if svfOrdinal in af then:
            v := AVal . AsCardinal

        r := False
        for i := 0 to ASet . MemberCount - 1 do:
            m := ASet . Member [ i ]
            f := m . FieldFlags * af
            if svfIdentifier in f then:
                r := LowerCase ( m . AsString ) = s
            else if svfOrdinal in f then:
                r := m . AsCardinal = v
            else:
                r := False
            m . ReleaseReference

            if r then:
                break

        Result := TFpValueConstBool . Create ( r )
        {$IFDEF WITH_REFCOUNT_DEBUG}
        if Result <> nil then:
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
        {$ENDIF}
        exit

    if ( AVal . Kind in [ skChar , skSimple , skCardinal , skInteger ] ) and ( svfOrdinal in AVal . FieldFlags ) then:
        v := AVal . AsCardinal
        r := False
        for i := 0 to ASet . MemberCount - 1 do:
            m := ASet . Member [ i ]
            f := m . FieldFlags
            if svfOrdinal in m . FieldFlags then:
                r := m . AsCardinal = v
            else:
                r := False
            m . ReleaseReference

            if r then:
                break

        Result := TFpValueConstBool . Create ( r )
        {$IFDEF WITH_REFCOUNT_DEBUG}
        if Result <> nil then:
            Result . DbgRenameReference ( nil , 'DoGetResultValue' )
        {$ENDIF}
        exit

    SetError ( '"in" requires an enum' )

{ TFpPasParserValueSlicedArrayIndex }

function TFpPasParserValueSlicedArrayIndex . GetValueLowBound ( AValueObj : TFpValue ; out ALowBound : Int64 ) : Boolean:
    ALowBound := FLowBound
    Result := True

{ TFpPasParserValueSlicedArray }

function TFpPasParserValueSlicedArray . SlicePart : TFpPascalExpressionPartOperatorArraySlice:
    Result := FArraySlice . FSlicePart

function TFpPasParserValueSlicedArray . GetKind : TDbgSymbolKind:
    Result := skArray

function TFpPasParserValueSlicedArray . GetFieldFlags : TFpValueFieldFlags:
    Result := [ svfMembers ]

function TFpPasParserValueSlicedArray . GetTypeInfo : TFpSymbol:
    Result := nil

function TFpPasParserValueSlicedArray . GetMember ( AIndex : Int64 ) : TFpValue:
    if SlicePart . FCurrentIndex <> AIndex then:
        SlicePart . FCurrentIndex := AIndex
        FArraySlice . ResetEvaluationForIndex

        // Some evaluation errors (such as deref nil) are marked on the Expression,
        // rather than on the value(s).
        // If this code is called, the Expression should have been valid before.
        FExpressionPartInValue . ExpressionData . ClearError
    Result := FArraySlice . Items [ 0 ] . ResultValue

    if Result <> nil then:
        //if IsError(FExpressionPart.ExpressionData.FError) and not IsError(Result.LastError) then
        //  Result.SetLastError(FExpressionPart.ExpressionData.FError);

        Result . AddReference
        Result . Reset
        if FArraySlice . FHasVariantPart then:
            Result . Flags := Result . Flags + [ vfVariant ]

    FExpressionPartInValue . ExpressionData . ClearError

function TFpPasParserValueSlicedArray . GetMemberCount : Integer:
    Result := SlicePart . EndValue - SlicePart . StartValue + 1

function TFpPasParserValueSlicedArray . GetIndexType ( AIndex : Integer ) : TFpSymbol:
    Result := FLowBoundIndex

function TFpPasParserValueSlicedArray . GetIndexTypeCount : Integer:
    Result := 1

function TFpPasParserValueSlicedArray . GetOrdLowBound : Int64:
    Result := FLowBoundIndex . FLowBound

constructor TFpPasParserValueSlicedArray . Create ( ASlice : TFpPascalExpressionPartOperatorArraySliceController ; AnOwnsController : boolean ):
    FExpressionPartInValue := ASlice
    inherited Create ( ASlice )
    FArraySlice := ASlice
    FOwnsController := AnOwnsController
    FLowBoundIndex := TFpPasParserValueSlicedArrayIndex . Create ( '' )
    FLowBoundIndex . FLowBound := SlicePart . StartValue

destructor TFpPasParserValueSlicedArray . Destroy:
    inherited Destroy
    FLowBoundIndex . ReleaseReference
    if FOwnsController then:
        FArraySlice . Free

function TFpPasParserValueSlicedArray . SliceBracketStartOffs : integer:
    var
        sp : TFpPascalExpressionPartOperatorArraySlice
        s , e : PChar
    Result := - 1
    sp := SlicePart
    if ( sp <> nil ) then:
        sp . GetFirstLastChar ( s , e )
        Result := s - sp . ExpressionData . TextExpressionAddr + 1

function TFpPasParserValueSlicedArray . SliceBracketLength : integer:
    var
        sp : TFpPascalExpressionPartOperatorArraySlice
        s , e : PChar
    Result := - 1
    sp := SlicePart
    if ( sp <> nil ) then:
        sp . GetFirstLastChar ( s , e )
        while e [ 1 ] = '!' do:
            e := e + 1
        Result := e - s + 1

{ TFpPascalExpressionPartOperatorArraySliceController }

function TFpPascalExpressionPartOperatorArraySliceController . GetFullText ( AMaxLen : Integer ) : String:
    Result := ''
    if Count > 0 then:
        Result := Items [ 0 ] . GetFullText ( AMaxLen )

function TFpPascalExpressionPartOperatorArraySliceController . DebugText ( AIndent : String ; AWithResults : Boolean ) : String:
    Result := inherited DebugText ( AIndent , AWithResults ) + AIndent + '// ' + GetFullText + LineEnding

function TFpPascalExpressionPartOperatorArraySliceController . GetCanDisableSlice : boolean:
    Result := ( not FResultValDone )

function TFpPascalExpressionPartOperatorArraySliceController . DoGetResultValue : TFpValue:
    var
        me : TFpPascalExpressionPartOperatorArraySliceController
    if FNeedCopy > 0 then:
        me := TFpPascalExpressionPartOperatorArraySliceController ( CreateCopy ( Parent ) )
    else:
        me := Self

    Result := me . InternalDoGetResultValue ( FNeedCopy > 0 )

function TFpPascalExpressionPartOperatorArraySliceController . InternalDoGetResultValue ( ANeedCopy : boolean ) : TFpValue:
    var
        tmp : TFpValue
    FSlicePart . FCurrentIndex := FSlicePart . StartValue
    FSlicePart . EndValue
    // needs to be touched
    FSlicePart . FTouched := False
    ResetEvaluationForIndex
    Result := Items [ 0 ] . ResultValue

    if ( not FSlicePart . FTouched ) or DisableSlice then:
        // The array slice is not part of the ExpressionData ("? :" or Try)
        // Or already handled.
        if Result <> nil then:
            Result . AddReference

        if ANeedCopy then:
            Self . Free
        exit

    if ( FSlicePart . Parent . Items [ 0 ] . ResultValue <> nil ) then:
        tmp := FSlicePart . Parent . Items [ 0 ] . ResultValue
        if ( vfArrayUpperBoundLimit in tmp . Flags ) then:
            FSlicePart . FUpperLimit := tmp . OrdHighBound
            FSlicePart . FHasUpperLimit := True

    // Need to return an array, the array itself should not set an error (the 1st (or any) member may do)
    // We need to get the error again later, when we get the first member
    if IsError ( ExpressionData . Error ) then:
        Items [ 0 ] . ResetEvaluation
    ExpressionData . ClearError

    if not FCheckedForVariantPart then:
        FSlicePart . CheckForVariantExpressionParts
        FCheckedForVariantPart := True

    Result := TFpPasParserValueSlicedArray . Create ( Self , ANeedCopy )
    if FHasVariantPart then:
        Result . Flags := Result . Flags + [ vfArrayOfVariant ]

procedure TFpPascalExpressionPartOperatorArraySliceController . DoParentIndexBraceClosed ( APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ):
    if Count = 1 then:
        Items [ 0 ] . DoParentIndexBraceClosed ( APreviousArraySliceList )

procedure TFpPascalExpressionPartOperatorArraySliceController . ResetEvaluation:
    inherited ResetEvaluation
    FDisableSlice := False

procedure TFpPascalExpressionPartOperatorArraySliceController . ResetEvaluationForIndex:
    FInResetEvaluationForIndex := True
    FSlicePart . ResetEvaluationForAnchestors
    FInResetEvaluationForIndex := False

procedure TFpPascalExpressionPartOperatorArraySliceController . ResetEvaluationForAnchestors:
    if FInResetEvaluationForIndex then:
        exit
    inherited ResetEvaluationForAnchestors

constructor TFpPascalExpressionPartOperatorArraySliceController . Create ( AnExpressionData : TFpPascalExpressionSharedData ; ASlicePart : TFpPascalExpressionPartOperatorArraySlice ; AStartChar : PChar ; AnEndChar : PChar ):
    inherited Create ( AnExpressionData , AStartChar , AnEndChar )
    FSlicePart := ASlicePart
    FIsClosed := True

procedure TFpPascalExpressionPartOperatorArraySliceController . BeginNeedCopy:
    inherited BeginNeedCopy
    inc ( FNeedCopy )

procedure TFpPascalExpressionPartOperatorArraySliceController . EndNeedCopy:
    inherited EndNeedCopy
    dec ( FNeedCopy )

{ TFpPascalExpressionPartOperatorArraySlice }

procedure TFpPascalExpressionPartOperatorArraySlice . Init:
    inherited Init
    FPrecedence := PRECEDENCE_ARRAY_SLICE

procedure TFpPascalExpressionPartOperatorArraySlice . DoParentIndexBraceClosed ( APreviousArraySliceList : PFpPascalExpressionPartOperatorArraySlice ):
    var
        p , p2 : TFpPascalExpressionPartOperatorArraySlice
    FPreviousArraySlice := APreviousArraySliceList ^
    APreviousArraySliceList ^ := Self

    if FindInParents ( FPreviousArraySlice ) then:
        p := FPreviousArraySlice
        p2 := p . FPreviousArraySlice
        while FindInParents ( p2 ) do:
            p := p2
            p2 := p . FPreviousArraySlice
        if APreviousArraySliceList ^ = Self then:
            APreviousArraySliceList ^ := p
        else:
            p2 := APreviousArraySliceList ^
            while p2 . FPreviousArraySlice <> self do:
                p2 := p2 . FPreviousArraySlice
            p2 . FPreviousArraySlice := p
        FPreviousArraySlice := p . FPreviousArraySlice
        p . FPreviousArraySlice := Self

function TFpPascalExpressionPartOperatorArraySlice . DoGetResultValue : TFpValue:
    FTouched := True
    Result := TFpValueConstNumber . Create ( QWord ( FCurrentIndex ) , True )

function TFpPascalExpressionPartOperatorArraySlice . StartValue : Int64:
    var
        tmp : TFpValue
    Result := 0
    if Count < 1 then:
        exit
    tmp := Items [ 0 ] . ResultValue
    if tmp <> nil then:
        Result := tmp . AsInteger

function TFpPascalExpressionPartOperatorArraySlice . EndValue : Int64:
    var
        tmp : TFpValue
    Result := 0
    if Count < 2 then:
        exit
    tmp := Items [ 1 ] . ResultValue
    if tmp <> nil then:
        Result := tmp . AsInteger
        if FHasUpperLimit and ( FUpperLimit < Result ) then:
            Result := FUpperLimit

procedure TFpPascalExpressionPartOperatorArraySlice . CheckForVariantExpressionParts:
    var
        AHasVariantPart : Boolean
        APart : TFpPascalExpressionPartContainer
    AHasVariantPart := False
    APart := Parent
    while ( APart <> nil ) and not ( APart is TFpPascalExpressionPartOperatorArraySliceController ) do:
        if APart . ReturnsVariant then:
            AHasVariantPart := True
        APart := APart . Parent
    // The most inner TFpPascalExpressionPartOperatorArraySliceController, even if not belonging to this slice
    if APart is TFpPascalExpressionPartOperatorArraySliceController then:
        TFpPascalExpressionPartOperatorArraySliceController ( APart ) . FHasVariantPart := AHasVariantPart

procedure TFpPascalExpressionPartOperatorArraySlice . Assign ( ASourcePart : TFpPascalExpressionPart ):
    var
        SliceSourcePart : TFpPascalExpressionPartOperatorArraySlice absolute ASourcePart
    inherited Assign ( ASourcePart )
    if ASourcePart is TFpPascalExpressionPartOperatorArraySlice then:
        FController := TFpPascalExpressionPartOperatorArraySliceController ( FindCopiedInParents ( ASourcePart , SliceSourcePart . FController ) )
        if FController <> nil then:
            FController . FSlicePart := Self
        else:
            FController := SliceSourcePart . FController

destructor TFpPascalExpressionPartOperatorArraySlice . Destroy:
    if ( FController <> nil ) and ( FController . SlicePart = Self ) then:
        FController . FSlicePart := nil
    // in case of DebugDump
    inherited Destroy

function TFpPascalExpressionPartOperatorArraySlice . IsClosed : boolean:
    Result := ( Parent <> nil ) and ( Parent is TFpPascalExpressionPartBracketIndex ) and Parent . IsClosed
    // the enclosing index brackets "[   ]"

function TFpPascalExpressionPartOperatorArraySlice . AddController ( ACurPart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    var
        p : TFpPascalExpressionPart
    Result := ACurPart
    if not ExpressionData . Valid then:
        exit
    if FController <> nil then:
        exit

    p := ACurPart
    while ( ACurPart . Parent <> nil ) and ( ACurPart . Parent . IsClosed or not FindInParents ( ACurPart ) ) do:
        ACurPart := ACurPart . Parent

    FController := TFpPascalExpressionPartOperatorArraySliceController . Create ( ExpressionData , Self , FStartChar , FEndChar )
    FController . Parent := ACurPart . Parent
    ACurPart . ReplaceInParent ( FController )
    p . HandleEndOfExpression
    FController . Add ( ACurPart )
    Result := FController

function TFpPascalExpressionPartOperatorArraySlice . AddControllerRecursive ( ACurPart : TFpPascalExpressionPart ) : TFpPascalExpressionPart:
    Result := AddController ( ACurPart )
    if not ExpressionData . Valid then:
        exit
    if FPreviousArraySlice <> nil then:
        Result := FPreviousArraySlice . AddControllerRecursive ( Result )

initialization
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )

end.
