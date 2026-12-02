{ $Id$ }
{                        ----------------------------------------------
                            GDBTypeInfo.pp  -  Debugger helper class 
                         ----------------------------------------------

 @created(Wed Mar 29th WET 2003)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.net>)

 This unit contains a helper class for decoding PType output.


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
unit GDBTypeInfo
{$mode objfpc}
{$H+}
interface

// LazUtils
// DebuggerIntf
// LazDebuggerGdbmi
uses Classes , SysUtils , math , {$ifdef FORCE_LAZLOGGER_DUMMY} LazLoggerDummy {$else} LazLoggerBase {$endif} , LazStringUtils , DbgIntfBaseTypes , DbgIntfDebuggerBase , DebugUtils , GDBMIMiscClasses , LazDebuggerIntf

(*
  ptype = {
     family = "class" | "record" | "enum" | "set" | "procedure" | "function" | "simple" | "pointer"
    [ ancestor = "...", ]
    [ private = "[" ( "{" name = "...", type = ptype "}" )* "}," ]
    [ protected = "[" ( "{" name = "...", type = ptype "}" )* "}," ]
    [ public = "[" ( "{" name = "...", type = ptype "}" )* "},"]
    [ published = "[" ( "{" name = "...", type = ptype "}" )* "}," ]
    [ members = "[" ( "..." )* "]," | "[" ( "{" name = "...", type = "..." "}" )* "]," ]
    [ args = "[" ( "..." )* "]," ]
    [ result = "..." ]
    [ name = "..." ]
    [ type = "..." ]


  For example results, comparision between similar types, different GDB versions
  or stabs vs dwarf, see the folder "test/gdb responses/"

*)
type

    // for Class or Record: no full class declaration, type ends after class keyword; DWARF "whatis TFoo"
    // includes "record {...}"
    // no bounds for array found
    // e.g ^(array ...) / "&^()" is/are not included in BaseDeclaration
    TGDBPTypeResultFlag = ( ptprfParamByRef , ptprfPointer , ptprfNoStructure , ptprfDynArray , ptprfNoBounds , ptprfEmpty , ptprfDeclarationInBrackets , ptprfShortString )
    TGDBPTypeResultFlags = set of TGDBPTypeResultFlag
    TGDBPTypeResultKind = ( ptprkNotEvaluated , ptprkError , ptprkSimple , ptprkClass , ptprkRecord , ptprkEnum , ptprkSet , ptprkArray , ptprkProcedure , ptprkFunction )

    TGDBPTypeResult = record:
        GdbDescription : string
        Flags : TGDBPTypeResultFlags
        Kind : TGDBPTypeResultKind
        Name , BaseName : TPCharWithLen
        // BaseName is without ^&
        BoundLow , BoundHigh : TPCharWithLen
        Declaration , BaseDeclaration : TPCharWithLen
        // BaseDeclaration only for Array and Set types, see note on ptprfDeclarationInBrackets
        PointerCount : Integer
        // type of array entry, or set-enum
        SubName , BaseSubName : TPCharWithLen
        SubFlags : TGDBPTypeResultFlags
        SubKind : TGDBPTypeResultKind
        // multi-dim array
        NestArrayCount : Integer
        // reverse order, last entry is first nest level
        NestArray : array of record Flags : TGDBPTypeResultFlags ; BoundLow , BoundHigh : TPCharWithLen ; PointerCount : Integer ; end

    TGDBCommandRequestType = ( gcrtPType , gcrtEvalExpr )

    PGDBPTypeRequest = ^ TGDBPTypeRequest
    TGDBPTypeRequest = record:
        Request : string
        ReqType : TGDBCommandRequestType
        Result : TGDBPTypeResult
        Error : string
        Next : PGDBPTypeRequest

    (* List:      "ACount", "+", "1"
     Array:     "Item[1][2]"
     Cast/Call: "Foo(Bar)"
  *)

    // Adjust index for string (1 based)
    // Replace array index with low bound (for ptype)
    TGDBExprTextOption = ( toWithStringFix , toSkipArrayIdx )
    TGDBExprTextOptions = set of TGDBExprTextOption

    { TGDBExpressionPart }

    TGDBExpressionPart = class:
        protected
        FText : TPCharWithLen
        function GetParts ( {%H-} Index : Integer ) : TGDBExpressionPart; virtual;
        function GetTextFixed ( {%H-} AOpts : TGDBExprTextOptions = [ ] ) : String; virtual;
        function GetText : String
        function GetTextStrFixed : String
        function ParseExpression ( AText : PChar ; ATextLen : Integer ) : TGDBExpressionPart
        procedure Init; virtual;
        procedure InitReq ( var AReqPtr : PGDBPTypeRequest ; var AReqVar : TGDBPTypeRequest ; AReqText : String ; AType : TGDBCommandRequestType = gcrtPType )
        public
        function NeedValidation ( var AReqPtr : PGDBPTypeRequest ) : Boolean; virtual;
        function MayNeedStringFix : Boolean; virtual;
        function MayNeedTypeCastFix : Boolean; virtual;
        public
        constructor Create
        function IsNamedOperator : Boolean
        function PartCount : Integer; virtual;
        property Parts [ Index : Integer ] : TGDBExpressionPart read GetParts
        property Text : String read GetText
        property TextStrFixed : String read GetTextStrFixed
        property TextEx [ AOpts : TGDBExprTextOptions ] : String read GetTextFixed

    { TGDBExpression }

    TGDBExpression = class ( TGDBExpressionPart ):
        private
        FTextStr : String
        protected
        FExpressionPart : TGDBExpressionPart
        function GetTextFixed ( AOpts : TGDBExprTextOptions = [ ] ) : String; override;
        function GetParts ( Index : Integer ) : TGDBExpressionPart; override;
        public
        constructor CreateSimple ( AText : PChar ; ATextLen : Integer )
        constructor Create ( AText : PChar ; ATextLen : Integer ); virtual; overload;
        constructor Create ( ATextStr : String ); overload;
        destructor Destroy; override;
        function PartCount : Integer; override;
        function IsCommaSeparated : Boolean

    { TGDBExpressionPartNumber }

    TGDBExpressionPartNumber = class ( TGDBExpression ):
        protected
        function GetTextFixed ( AOpts : TGDBExprTextOptions = [ ] ) : String; override;
        public
        constructor Create ( AText : PChar ; ATextLen : Integer ); override; overload;

    { TGDBExpressionPartBracketed }

    TGDBExpressionPartBracketed = class ( TGDBExpression ):
        protected
        function GetTextFixed ( AOpts : TGDBExprTextOptions = [ ] ) : String; override;
        function GetPlainText ( AOpts : TGDBExprTextOptions = [ ] ) : String
        public
        constructor Create ( AText : PChar ; ATextLen : Integer ); override; overload;

    { TGDBExpressionPartListBase }

    TGDBExpressionPartListBase = class ( TGDBExpressionPart ):
        private
        FList : TFPList
        protected
        function GetParts ( Index : Integer ) : TGDBExpressionPart; override;
        function GetTextFixed ( AOpts : TGDBExprTextOptions = [ ] ) : String; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure ClearShared
        function Add ( APart : TGDBExpressionPart ) : Integer
        procedure Insert ( AIndex : Integer ; APart : TGDBExpressionPart )
        procedure Delete ( AIndex : Integer )
        function PartCount : Integer; override;

    TGDBExpressionPartList = class ( TGDBExpressionPartListBase ):
        public
        function AddList ( APartList : TGDBExpressionPartList ) : Integer

    { TGDBExpressionPartCommaList }

    TGDBExpressionPartCommaList = class ( TGDBExpressionPartList ):
        protected
        function GetTextFixed ( AOpts : TGDBExprTextOptions = [ ] ) : String; override;

    { TGDBExpressionPartArrayIdx }

    TGDBExpressionPartArrayIdx = class ( TGDBExpressionPartBracketed ):
        private
        FArrayPTypeNestIdx : integer
        FArrayPTypePointerIdx : integer
        FPTypeIndexReq : TGDBPTypeRequest
        FVarParam : Boolean
        FPTypeReq : TGDBPTypeRequest
        FPTypeDeRefReq : TGDBPTypeRequest
        function GetArrayPTypeIsDeRef : boolean
        function GetArrayPTypeIsPointer : boolean
        function GetArrayPTypeResult : TGDBPTypeResult
        protected
        procedure Init; override;
        procedure InitReq ( var AReqPtr : PGDBPTypeRequest ; AReqText : String ); overload;
        procedure InitDeRefReq ( var AReqPtr : PGDBPTypeRequest ; AReqText : String )
        procedure InitIndexReq ( var AReqPtr : PGDBPTypeRequest )
        function GetTextFixed ( AOpts : TGDBExprTextOptions = [ ] ) : String; override;
        property VarParam : Boolean read FVarParam write FVarParam
        property PTypeReq : TGDBPTypeRequest read FPTypeReq write FPTypeReq
        property PTypeDeRefReq : TGDBPTypeRequest read FPTypeDeRefReq write FPTypeDeRefReq
        property PTypeIndexReq : TGDBPTypeRequest read FPTypeIndexReq write FPTypeIndexReq
        property ArrayPTypeResult : TGDBPTypeResult read GetArrayPTypeResult
        property ArrayPTypeIsDeRef : boolean read GetArrayPTypeIsDeRef
        property ArrayPTypeIsPointer : boolean read GetArrayPTypeIsPointer
        property ArrayPTypeNestIdx : integer read FArrayPTypeNestIdx write FArrayPTypeNestIdx
        property ArrayPTypePointerIdx : integer read FArrayPTypePointerIdx write FArrayPTypePointerIdx
        // for comma separated
        function CreateExpressionForSubIndex ( AIndex : Integer ) : TGDBExpressionPartArrayIdx

    { TGDBExpressionPartArray }

    TGDBExpressionPartArray = class ( TGDBExpressionPartListBase ):
        private
        FNeedTypeCast : Boolean
        FMaybeString : Boolean
        function GetIndexParts ( Index : Integer ) : TGDBExpressionPartArrayIdx
        protected
        function GetTextFixed ( AOpts : TGDBExprTextOptions = [ ] ) : String; override;
        function GetTextToIdx ( AIdx : Integer ; AOpts : TGDBExprTextOptions = [ ] ) : String
        function IndexCount : Integer
        property IndexPart [ Index : Integer ] : TGDBExpressionPartArrayIdx read GetIndexParts
        public
        constructor Create ( ALeadExpresion : TGDBExpressionPart )
        function AddIndex ( APart : TGDBExpressionPartArrayIdx ) : Integer
        function NeedValidation ( var AReqPtr : PGDBPTypeRequest ) : Boolean; override;
        function MayNeedStringFix : Boolean; override;
        property NeedTypeCast : Boolean read FNeedTypeCast write FNeedTypeCast

    { TGDBExpressionPartCastCall }
    TTypeCastFixFlag = ( tcfUnknown , tcfEvalNeeded , tcfNoFixNeeded , tcfFixNeeded )

    TGDBExpressionPartCastCall = class ( TGDBExpressionPartListBase ):
        private
        FIsFunction : Boolean
        FIsTypeCast : Boolean
        FPTypeReq : TGDBPTypeRequest
        FTypeCastFixFlag : TTypeCastFixFlag
        protected
        procedure Init; override;
        function GetTextFixed ( AOpts : TGDBExprTextOptions = [ ] ) : String; override;
        property PTypeReq : TGDBPTypeRequest read FPTypeReq write FPTypeReq
        public
        constructor Create ( ALeadExpresion : TGDBExpressionPart )
        function AddBrackets ( APart : TGDBExpressionPart ) : Integer
        function NeedValidation ( var AReqPtr : PGDBPTypeRequest ) : Boolean; override;
        function MayNeedTypeCastFix : Boolean; override;
        property IsFunction : Boolean read FIsFunction
        property IsTypeCast : Boolean read FIsTypeCast

    { TGDBPTypeRequestCacheEntry }

    TGDBPTypeRequestCacheEntry = class:
        protected
        FRequest : TGDBPTypeRequest
        FStackFrame : Integer
        FThreadId : Integer
        public
        property ThreadId : Integer read FThreadId
        property StackFrame : Integer read FStackFrame
        property Request : TGDBPTypeRequest read FRequest

const
    TGDBPTypeReqCacheListCount = 64
    // minimum 8
type
    TGDBPTypeRequestCache = class:
        private
        FLists : Array [ 0 .. TGDBPTypeReqCacheListCount - 1 ] of TFPList
        function GetRequest ( Index : Integer ) : TGDBPTypeRequest
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        function IndexOf ( AThreadId , AStackFrame : Integer ; ARequest : TGDBPTypeRequest ) : Integer; virtual;
        procedure Add ( AThreadId , AStackFrame : Integer ; ARequest : TGDBPTypeRequest )
        property Request [ Index : Integer ] : TGDBPTypeRequest read GetRequest

    { TGDBTypes }

    TGDBTypes = class ( TDBGTypes ):
        public
        constructor CreateFromCSV ( AValues : String )

    { TGDBType }

    // Evaluate with string fix, if needed; only if gtcfExprEvaluate is set
    // Find real class of instance, and use, instead of declared class of variable
    // Used by RepeatCount, in case of "SomePointer[i]"
    TGDBTypeCreationFlag = ( gtcfClassIsPointer , gtcfFullTypeInfo , gtcfSkipTypeName , gtcfExprIsType , gtcfExprEvaluate , gtcfExprEvalStrFixed , gtcfAutoCastClass , gtcfForceArrayEval )
    TGDBTypeCreationFlags = set of TGDBTypeCreationFlag

    TGDBTypeProcessState = ( gtpsInitial , gtpsInitialSimple , gtpsSimplePointer , gtpsClass , gtpsClassAutoCast , gtpsClassPointer , gtpsFinishProcessClass , gtpsClassAncestor , gtpsArray , gtpsEvalExpr , gtpsEvalExprRepeated , gtpsEvalExprArray , gtpsEvalExprDynArray , gtpsEvalExprDynArrayGetData , gtpsFinished )

    // "Foo^", "Foo^^"  for Foo=Object, or &Object
    // used by MaybeString
    TGDBTypeProcessRequest = ( gptrPTypeExpr , gptrWhatisExpr , gptrPTypeOfWhatis , gptrPTypeExprDeRef , gptrPTypeExprDeDeRef , gptrEvalExpr , gptrEvalExprDeRef , gptrEvalExprCast , gptrEvalExpr2 , gptrEvalExprDeRef2 , gptrEvalExprCast2 , gptrPtypeCustomAutoCast , gptrPtypeCustomAutoCast2 , gptrInstanceClassName , gptrEvalCustomEval )
    TGDBTypeProcessRequests = set of TGDBTypeProcessRequest

    TGDBType = class ( TDBGType ):
        private
        FInternalTypeName : string
        private
        FEvalStarted : Boolean
        FExpression , FPTypeExpression , FOrigExpression : string
        FHasStringExprEvaluatedAsText : Boolean
        FCreationFlags : TGDBTypeCreationFlags
        FMaybeShortString : Boolean

        // Value-Eval
        FExprEvaluatedAsText : String
        FHasExprEvaluatedAsText : Boolean
        FRepeatCount : Integer

        // Sub-Types (FNext is managed by creator / linked list)
        FFirstProcessingSubType , FNextProcessingSubType : TGDBType
        FRepeatFirstIndex : Integer
        FStringExprEvaluatedAsText : String
        FTypeInfoAncestor : TGDBType

        FArrayIndexValues : Array of TGDBType
        FArrayIndexValueLimit : Integer
        FRepeatCountEval : TGDBType

        // Gdb-Requests
        FEvalError : boolean
        FEvalRequest , FLastEvalRequest : PGDBPTypeRequest

        FProcessState : TGDBTypeProcessState
        FProccesReuestsMade : TGDBTypeProcessRequests
        FReqResults : Array [ TGDBTypeProcessRequest ] of TGDBPTypeRequest

        FParsedExpression : TGDBExpression

        FHasAutoTypeCastFix : Boolean
        FAutoTypeCastName : String

        procedure AddTypeReq ( var AReq : TGDBPTypeRequest ; const ACmd : string = '' )
        procedure AddSubType ( ASubType : TGDBType )
        function GetIsFinished : Boolean
        function RequireRequests ( ARequired : TGDBTypeProcessRequests ; ACustomData : String = '' ) : Boolean
        function IsReqError ( AReqType : TGDBTypeProcessRequest ; CheckResKind : Boolean = True ) : Boolean
        protected
        procedure Init; override;
        function DebugString : String
        property RepeatFirstIndex : Integer read FRepeatFirstIndex write FRepeatFirstIndex
        public
        constructor CreateForExpression ( const AnExpression : string ; const AFlags : TGDBTypeCreationFlags ; ARepeatCount : Integer = 0 )
        destructor Destroy; override;
        function ProcessExpression : Boolean
        property EvalRequest : PGDBPTypeRequest read FEvalRequest
        property EvalError : boolean read FEvalError
        property IsFinished : Boolean read GetIsFinished

        property HasExprEvaluatedAsText : Boolean read FHasExprEvaluatedAsText
        property ExprEvaluatedAsText : String read FExprEvaluatedAsText

        // Expression with index fixed by -1 for string access
        property HasStringExprEvaluatedAsText : Boolean read FHasStringExprEvaluatedAsText
        property StringExprEvaluatedAsText : String read FStringExprEvaluatedAsText
        public
        // InternalTypeName: include ^ for TObject, if needed
        property InternalTypeName : string read FInternalTypeName

function ParseTypeFromGdb ( ATypeText : string ) : TGDBPTypeResult
function GDBMIMaybeApplyBracketsToExpr ( e : string ) : string

function dbgs ( AFlag : TGDBPTypeResultFlag ) : string; overload;
function dbgs ( AFlags : TGDBPTypeResultFlags ) : string; overload;
function dbgs ( AFlag : TGDBTypeCreationFlag ) : string; overload;
function dbgs ( AFlags : TGDBTypeCreationFlags ) : string; overload;
function dbgs ( AState : TGDBTypeProcessState ) : string; overload;
function dbgs ( AKind : TGDBPTypeResultKind ) : string; overload;
function dbgs ( AReqType : TGDBCommandRequestType ) : string; overload;
function dbgs ( AReq : TGDBPTypeRequest ) : string; overload;
function dbgs ( AReqType : TGDBTypeProcessRequest ) : string; overload;
function dbgs ( AReqTypes : TGDBTypeProcessRequests ) : string; overload;
implementation

const
    GdbCmdPType = 'ptype '
    GdbCmdWhatIs = 'whatis '
    GdbCmdEvaluate = '-data-evaluate-expression '
var
    DBGMI_TYPE_INFO , DBG_WARNINGS : PLazLoggerLogGroup

function GDBMIMaybeApplyBracketsToExpr ( e : string ) : string:
    var
        i : Integer
        f : Boolean
    Result := e
    if ( e = '' ) or ( ( e [ 1 ] = '(' ) and ( e [ length ( e ) ] = ')' ) ) then:
        exit
    f := False
    i := length ( e )
    while ( i > 0 ) and ( not f ) do:
        f := f or not ( e [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] )
        dec ( i )
    if f then:
        Result := '(' + Result + ')'

function ParseTypeFromGdb ( const ATypeText : PChar ; const ATypeTextLen : Integer ) : TGDBPTypeResult:
    var
        i : Integer
        CurPtr , LineEndPtr , EndPtr , BaseDeclPtr , DeclPtr , DeclEndPtr : PChar
        HelpPtr , HelpPtr2 : PChar
        SubRes : TGDBPTypeResult

    procedure SkipSpaces ( var p : PChar ); inline:
        while ( p ^ = ' ' ) do:
            inc ( p )

    function CheckKeyword : TGDBPTypeResultKind:
        Result := ptprkSimple
        // Might be: "set of ", "class", "record =", "array [", '<invalid unnamed"...,
        case CurPtr ^ of:
            's' , 'S':
                if ( LineEndPtr - CurPtr >= 6 ) and ( StrLIComp ( 'SET OF ' , CurPtr , 7 ) = 0 ) then:
                    Result := ptprkSet
            'r' , 'R':
                if ( LineEndPtr - CurPtr >= 5 ) and ( StrLIComp ( 'RECORD' , CurPtr , 6 ) = 0 ) and ( ( CurPtr + 6 ) ^ in [ ' ' , ')' , #13 , #0 ] ) then:
                    Result := ptprkRecord
            'c' , 'C':
                if ( LineEndPtr - CurPtr >= 4 ) and ( StrLIComp ( 'CLASS' , CurPtr , 5 ) = 0 ) and ( ( CurPtr + 5 ) ^ in [ ' ' , ')' , #13 , #0 ] ) then:
                    Result := ptprkClass
            'a' , 'A':
                if ( LineEndPtr - CurPtr >= 5 ) and ( StrLIComp ( 'ARRAY ' , CurPtr , 6 ) = 0 ) then:
                    Result := ptprkArray
            '<':
                if ( LineEndPtr - CurPtr >= 35 ) and ( StrLComp ( '<invalid unnamed pascal type code 8>' , CurPtr , 36 ) = 0 ) then:
                    Result := ptprkSet
            'p' , 'P':
                if ( LineEndPtr - CurPtr >= 8 ) and ( StrLIComp ( 'PROCEDURE' , CurPtr , 9 ) = 0 ) and ( ( CurPtr + 9 ) ^ in [ ' ' , '(' , ')' , #13 , #0 ] ) then:
                    Result := ptprkProcedure
            'f' , 'F':
                if ( LineEndPtr - CurPtr >= 7 ) and ( StrLIComp ( 'FUNCTION' , CurPtr , 8 ) = 0 ) and ( ( CurPtr + 8 ) ^ in [ ' ' , '(' , ')' , #13 , #0 ] ) then:
                    Result := ptprkFunction

    function CheckIsEnum : Integer:
        var
            p : PChar
        Result := - 1
        if CurPtr ^ <> '(' then:
            exit

        p := CurPtr
        while not ( p ^ in [ ')' , #0 ] ) do:
            inc ( p )
        if ( p <= LineEndPtr ) and ( p ^ = ')' ) then:
            Result := p - CurPtr + 1

    function CheckMaybeShortString : Boolean:
        const
            FIELD_L = 'length : BYTE;'
            FIELD_S = 'st : array ['
        var
            p : PChar
        Result := False
        p := DeclPtr

        while ( p <= EndPtr - length ( FIELD_L ) ) and not ( ( p ^ in [ 'L' , 'l' ] ) and ( StrLIComp ( pchar ( FIELD_L ) , p , length ( FIELD_L ) ) = 0 ) ) do:
            inc ( p )
        if p > EndPtr - length ( FIELD_L ) then:
            exit

        while ( p <= EndPtr - length ( FIELD_S ) ) and not ( ( p ^ in [ 'S' , 's' ] ) and ( StrLIComp ( pchar ( FIELD_S ) , p , length ( FIELD_S ) ) = 0 ) ) do:
            inc ( p )
        if p > EndPtr - length ( FIELD_S ) then:
            exit

        Result := True

    procedure SetPCharLen ( var ATarget : TPCharWithLen ; AStartPtr , AEndPtr : PChar ):
        ATarget . Ptr := AStartPtr
        ATarget . Len := AEndPtr - AStartPtr + 1

    try:
        Result . Flags := [ ]
        Result . Kind := ptprkError
        Result . Name . Ptr := nil
        Result . Name . Len := 0
        Result . BaseName . Ptr := nil
        Result . BaseName . Len := 0
        Result . Declaration . Ptr := nil
        Result . Declaration . Len := 0
        Result . BaseDeclaration . Ptr := nil
        Result . BaseDeclaration . Len := 0
        Result . PointerCount := 0
        Result . BoundLow . Ptr := nil
        Result . BoundLow . Len := 0
        Result . BoundHigh . Ptr := nil
        Result . BoundHigh . Len := 0
        Result . SubName . Ptr := nil
        Result . SubName . Len := 0
        Result . BaseSubName . Ptr := nil
        Result . BaseSubName . Len := 0
        Result . SubFlags := [ ]
        Result . SubKind := ptprkError
        Result . NestArrayCount := 0
        If ( ATypeText = nil ) or ( ATypeTextLen = 0 ) then:
            exit

        (* type = [&^][name]
     type = [&^][name] = class|record : public
     type = [&^][name] = (a,b,c)
     type = [&^]array ...
     type = [&^]set of [name] = (a,b)
     type = [&^](.....)
  *)

        CurPtr := ATypeText
        EndPtr := ATypeText + ATypeTextLen - 1

        while ( EndPtr > CurPtr ) and ( EndPtr ^ in [ #10 , #13 , ' ' ] ) do:
            dec ( EndPtr )

        LineEndPtr := EndPtr
        //limit LineEndPtr to first \n
        HelpPtr := CurPtr
        while ( true ) do:
            if HelpPtr > LineEndPtr - 1 then:
                break
            if ( HelpPtr [ 0 ] in [ #10 , #13 ] ) then:
                LineEndPtr := HelpPtr - 1
                while ( LineEndPtr > CurPtr ) and ( LineEndPtr ^ in [ #10 , #13 , ' ' ] ) do:
                    dec ( LineEndPtr )
                break
            inc ( HelpPtr )

        BaseDeclPtr := CurPtr
        DeclPtr := BaseDeclPtr
        DeclEndPtr := LineEndPtr

        // Leading ^&
        while True do:
            case CurPtr ^ of:
                '^':
                    include ( Result . Flags , ptprfPointer )
                    inc ( Result . PointerCount )
                '&':
                    include ( Result . Flags , ptprfParamByRef )
                else:
                    break
            inc ( CurPtr )
        SkipSpaces ( CurPtr )
        // shouldn'tever happen
        BaseDeclPtr := CurPtr

        if CurPtr > LineEndPtr then:
            include ( Result . Flags , ptprfEmpty )
            exit

        // entite type in brackest (), eg ^(array...)
        if CurPtr ^ = '(' then:
            Include ( Result . Flags , ptprfDeclarationInBrackets )
            inc ( CurPtr )
            SkipSpaces ( CurPtr )
            // shouldn'tever happen
            BaseDeclPtr := CurPtr
            DeclPtr := CurPtr
            // not possible to capture with one line, as closing bracket may be on other line
            if DeclEndPtr ^ = ')' then:
                dec ( DeclEndPtr )
            if LineEndPtr ^ = ')' then:
                dec ( LineEndPtr )
            if EndPtr ^ = ')' then:
                dec ( EndPtr )

        SetPCharLen ( Result . BaseDeclaration , BaseDeclPtr , DeclEndPtr )
        SetPCharLen ( Result . Declaration , DeclPtr , DeclEndPtr )

        if CurPtr ^ = '=' then:
            // skip ' = '
            inc ( CurPtr )
            SkipSpaces ( CurPtr )
        else:
            // process part before ' = '
            Result . Kind := CheckKeyword
            if Result . Kind = ptprkSimple then:
                // we may have   type = NAME = ....
                HelpPtr := CurPtr
                while ( HelpPtr <= LineEndPtr ) and not ( HelpPtr ^ in [ #0 .. #31 , ' ' ] ) do:
                    inc ( HelpPtr )
                HelpPtr2 := HelpPtr
                // HelpPtr2 = after [name]
                SkipSpaces ( HelpPtr2 )

                // TYPE WITH = (EQUAL)
                if ( HelpPtr2 ^ = '=' ) or ( ( HelpPtr ^ in [ #0 , #10 , #13 ] ) or ( HelpPtr > LineEndPtr ) ) then:
                    // Type without space, use as name
                    SetPCharLen ( Result . Name , DeclPtr , HelpPtr - 1 )
                    SetPCharLen ( Result . BaseName , BaseDeclPtr , HelpPtr - 1 )

                    if ( HelpPtr ^ in [ #0 , #10 , #13 ] ) or ( HelpPtr > LineEndPtr ) then:
                        exit

                    CurPtr := HelpPtr2 + 1
                    // after ' = '
                    SkipSpaces ( CurPtr )
                    BaseDeclPtr := CurPtr
                    // Declaration after ' = '
                    DeclPtr := CurPtr
                else:
                    // Type is a declaration with spaces
                    // (base)declaration is already set
                    exit

        // after ' = '

        i := CheckIsEnum
        if i > 0 then:
            Result . Kind := ptprkEnum
            SetPCharLen ( Result . BaseDeclaration , CurPtr , CurPtr + i - 1 )
            SetPCharLen ( Result . Declaration , CurPtr , CurPtr + i - 1 )
            exit

        Result . Kind := CheckKeyword
        if Result . Kind = ptprkSimple then:
            Result . Kind := ptprkError
            debugln ( DBG_WARNINGS , '** WARNING: ptype info format error: ' + ATypeText )
            exit

        // now we should be AT a keyword, we may have a name set already // Enum are handled already too
        while LineEndPtr ^ = ' ' do:
            dec ( LineEndPtr )
        case Result . Kind of:
            ptprkClass:
                HelpPtr := CurPtr + 5
                SkipSpaces ( HelpPtr )
                if HelpPtr ^ in [ #10 , #13 ] then:
                    include ( Result . Flags , ptprfNoStructure )
                SetPCharLen ( Result . Declaration , DeclPtr , LineEndPtr )
            ptprkRecord:
                HelpPtr := CurPtr + 6
                SkipSpaces ( HelpPtr )
                if HelpPtr ^ in [ '{' ] then:
                    include ( Result . Flags , ptprfNoStructure )
                    SetPCharLen ( Result . Declaration , DeclPtr , CurPtr + 5 )
                else:
                    SetPCharLen ( Result . Declaration , DeclPtr , LineEndPtr )
                    if ( Result . Name . Len = 11 ) and ( strlicomp ( Result . Name . Ptr , 'shortstring' , 11 ) = 0 ) and CheckMaybeShortString then:
                        include ( Result . Flags , ptprfShortString )
            ptprkSet:
                if CurPtr ^ <> '<' then:
                    SetPCharLen ( Result . Declaration , DeclPtr , LineEndPtr )
                    //CurPtr := Result.BaseDeclaration.Ptr + 3;
                    CurPtr := CurPtr + 6
                    SkipSpaces ( CurPtr )
                    if ( CurPtr ^ = '=' ) then:
                        // has enum, no name,
                        CurPtr := CurPtr + 1
                        SkipSpaces ( CurPtr )
                    SetPCharLen ( Result . SubName , CurPtr , LineEndPtr )
                    while ( CurPtr ^ in [ '^' , '&' ] ) and ( CurPtr < LineEndPtr ) do:
                        inc ( CurPtr )
                    // should not happen
                    SetPCharLen ( Result . BaseSubName , CurPtr , LineEndPtr )
                    Result . SubKind := ptprkSimple
                else:
                    Result . Declaration . Ptr := nil
                    Result . Declaration . Len := 0
                    Result . BaseDeclaration . Ptr := nil
                    Result . BaseDeclaration . Len := 0
            ptprkArray:
                SetPCharLen ( Result . Declaration , DeclPtr , LineEndPtr )
                SetPCharLen ( Result . BaseDeclaration , BaseDeclPtr , LineEndPtr )
                CurPtr := CurPtr + 5
                SkipSpaces ( CurPtr )
                include ( Result . Flags , ptprfNoBounds )
                include ( Result . Flags , ptprfDynArray )
                if CurPtr ^ = '[' then:
                    inc ( CurPtr )
                    HelpPtr := CurPtr
                    while ( HelpPtr ^ in [ '-' , '0' .. '9' ] ) and ( HelpPtr < LineEndPtr - 3 ) do:
                        inc ( HelpPtr )
                    if ( HelpPtr > CurPtr ) and ( HelpPtr ^ = '.' ) and ( ( HelpPtr + 1 ) ^ = '.' ) then:
                        HelpPtr2 := HelpPtr + 2
                        while ( HelpPtr2 ^ in [ '-' , '0' .. '9' ] ) and ( HelpPtr2 < LineEndPtr - 1 ) do:
                            inc ( HelpPtr2 )
                        if ( HelpPtr2 > HelpPtr ) and ( HelpPtr2 ^ = ']' ) then:
                            exclude ( Result . Flags , ptprfNoBounds )
                            Result . BoundLow . Ptr := CurPtr
                            Result . BoundLow . Len := HelpPtr - CurPtr
                            Result . BoundHigh . Ptr := HelpPtr + 2
                            Result . BoundHigh . Len := HelpPtr2 - ( HelpPtr + 2 )
                            if ( HelpPtr2 - CurPtr <> 5 ) or ( strlcomp ( Result . BoundLow . Ptr , PChar ( '0..-1' ) , 5 ) <> 0 ) then:
                                exclude ( Result . Flags , ptprfDynArray )
                            CurPtr := HelpPtr2 + 1

                SkipSpaces ( CurPtr )
                if ( CurPtr ^ in [ 'o' , 'O' ] ) and ( ( CurPtr + 1 ) ^ in [ 'f' , 'F' ] ) then:
                    CurPtr := CurPtr + 2
                    SkipSpaces ( CurPtr )

                    SubRes := ParseTypeFromGdb ( CurPtr , EndPtr - CurPtr + 1 )
                    if SubRes . Kind = ptprkArray then:
                        Result . SubName := SubRes . SubName
                        Result . BaseSubName := SubRes . BaseSubName
                        Result . SubFlags := SubRes . SubFlags
                        Result . SubKind := SubRes . SubKind
                        Result . NestArrayCount := SubRes . NestArrayCount + 1
                        Result . NestArray := SubRes . NestArray
                        if length ( Result . NestArray ) < Result . NestArrayCount then:
                            SetLength ( Result . NestArray , Result . NestArrayCount + 3 )
                        Result . NestArray [ SubRes . NestArrayCount ] . Flags := SubRes . Flags
                        Result . NestArray [ SubRes . NestArrayCount ] . PointerCount := SubRes . PointerCount
                        Result . NestArray [ SubRes . NestArrayCount ] . BoundLow := SubRes . BoundLow
                        Result . NestArray [ SubRes . NestArrayCount ] . BoundHigh := SubRes . BoundHigh
                    else:
                        Result . SubName := SubRes . Name
                        Result . BaseSubName := SubRes . BaseName
                        Result . SubFlags := SubRes . Flags
                        Result . SubKind := SubRes . Kind

                    //SetPCharLen(Result.SubName, CurPtr, LineEndPtr);
                    //while (CurPtr^ in ['^', '&']) and (CurPtr < LineEndPtr) do inc(CurPtr);
                    //SetPCharLen(Result.BaseSubName, CurPtr, LineEndPtr);
            ptprkProcedure , ptprkFunction:
                SetPCharLen ( Result . Declaration , DeclPtr , LineEndPtr )
    finally:
        DebugLn ( DBGMI_TYPE_INFO , [ 'ParseTypeFromGdb: Flags=' , dbgs ( Result . Flags ) , ' Kind=' , dbgs ( Result . Kind ) , ' Name="' , PCLenToString ( Result . Name ) , '"' ] )

function ParseTypeFromGdb ( ATypeText : string ) : TGDBPTypeResult:
    var
        i , j : SizeInt
    i := pos ( 'type = ' , ATypeText )
    if i = 1 then:
        // deal with https://sourceware.org/bugzilla/show_bug.cgi?id=16016
        i := i + 7
        if ATypeText [ i ] = '^' then:
            inc ( i )
        if CompareText ( copy ( ATypeText , i , 9 ) , 'TOBJECT =' ) <> 0 then:
            while ( i < Length ( ATypeText ) ) and not ( ATypeText [ i ] in [ #0 .. #32 , '=' , ':' ] ) do:
                inc ( i )
            if ( CompareText ( copy ( ATypeText , i , 9 ) , ' = CLASS ' ) = 0 ) and ( Length ( ATypeText ) > i + 9 ) and ( ATypeText [ i + 9 ] in [ #10 , #13 ] ) then:
                j := i + 10
                if ( ATypeText [ j ] in [ #10 , #13 ] ) then:
                    inc ( j )
                if ( CompareText ( copy ( ATypeText , j , 8 ) , ' PUBLIC' ) = 0 ) and ( Length ( ATypeText ) > j + 8 ) and ( ATypeText [ j + 8 ] in [ #10 , #13 ] ) then:
                    j := j + 8
                else:
                    j := i + 9
                ATypeText := copy ( ATypeText , 1 , i + 2 ) + 'record ' + copy ( ATypeText , j , Length ( ATypeText ) )
                // TODO remove the "public \n" line
        i := 1

    if i < 1 then:
        Result := ParseTypeFromGdb ( PChar ( ATypeText ) , length ( ATypeText ) )
    else:
        Result := ParseTypeFromGdb ( ( @ ATypeText [ i ] ) + 7 , length ( ATypeText ) - 6 - i )
    Result . GdbDescription := ATypeText

function dbgs ( AFlag : TGDBPTypeResultFlag ) : string:
    writestr ( Result , AFlag )

function dbgs ( AFlags : TGDBPTypeResultFlags ) : string:
    var
        i : TGDBPTypeResultFlag
    Result := ''
    for i := low ( TGDBPTypeResultFlags ) to high ( TGDBPTypeResultFlags ) do:
        if i in AFlags then:
            if Result <> '' then:
                Result := Result + ', '
            Result := Result + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

function dbgs ( AFlag : TGDBTypeCreationFlag ) : string:
    writestr ( Result , AFlag )

function dbgs ( AFlags : TGDBTypeCreationFlags ) : string:
    var
        i : TGDBTypeCreationFlag
    Result := ''
    for i := low ( TGDBTypeCreationFlags ) to high ( TGDBTypeCreationFlags ) do:
        if i in AFlags then:
            if Result <> '' then:
                Result := Result + ', '
            Result := Result + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

function dbgs ( AState : TGDBTypeProcessState ) : string:
    writestr ( Result , AState )

function dbgs ( AKind : TGDBPTypeResultKind ) : string:
    writestr ( Result , AKind )

function dbgs ( AReqType : TGDBCommandRequestType ) : string:
    WriteStr ( Result , AReqType )

function dbgs ( AReq : TGDBPTypeRequest ) : string:
    Result := 'Req="' + AReq . Request + '" type=' + dbgs ( AReq . ReqType ) + ' HasNext=' + dbgs ( AReq . Next <> nil )

function dbgs ( AReqType : TGDBTypeProcessRequest ) : string:
    WriteStr ( Result , AReqType )

function dbgs ( AReqTypes : TGDBTypeProcessRequests ) : string:
    var
        i : TGDBTypeProcessRequest
    Result := ''
    for i := low ( TGDBTypeProcessRequests ) to high ( TGDBTypeProcessRequests ) do:
        if i in AReqTypes then:
            if Result <> '' then:
                Result := Result + ', '
            Result := Result + dbgs ( i )
    if Result <> '' then:
        Result := '[' + Result + ']'

//TGDBTypeProcessRequests

{ TGDBExpressionPartCommaList }

function TGDBExpressionPartCommaList . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    var
        i : Integer
    Result := ''
    if PartCount = 0 then:
        exit
    Result := Parts [ 0 ] . GetTextFixed ( AOpts )
    for i := 1 to PartCount - 1 do:
        Result := Result + ',' + Parts [ i ] . GetTextFixed ( AOpts )

{ TGDBExpressionPartArrayIdx }

function TGDBExpressionPartArrayIdx . GetArrayPTypeIsDeRef : boolean:
    Result := ( FPTypeReq . Result . Kind <> ptprkArray )

function TGDBExpressionPartArrayIdx . GetArrayPTypeIsPointer : boolean:
    if FArrayPTypeNestIdx < 0 then:
        if ArrayPTypeIsDeRef then:
            Result := True
        else:
            Result := ptprfPointer in FPTypeReq . Result . Flags
    else:
        Result := ptprfPointer in ArrayPTypeResult . NestArray [ FArrayPTypeNestIdx ] . Flags

function TGDBExpressionPartArrayIdx . GetArrayPTypeResult : TGDBPTypeResult:
    Result := FPTypeReq . Result
    if ( Result . Kind <> ptprkArray ) then:
        Result := FPTypeDeRefReq . Result

procedure TGDBExpressionPartArrayIdx . Init:
    inherited Init
    FPTypeReq . Result . Kind := ptprkNotEvaluated
    FPTypeDeRefReq . Result . Kind := ptprkNotEvaluated
    FPTypeIndexReq . Result . Kind := ptprkNotEvaluated
    FVarParam := False
    FArrayPTypeNestidx := - 1
    FArrayPTypePointerIdx := 0

procedure TGDBExpressionPartArrayIdx . InitReq ( var AReqPtr : PGDBPTypeRequest ; AReqText : String ):
    InitReq ( AReqPtr , FPTypeReq , AReqText , gcrtPType )

procedure TGDBExpressionPartArrayIdx . InitDeRefReq ( var AReqPtr : PGDBPTypeRequest ; AReqText : String ):
    InitReq ( AReqPtr , FPTypeDeRefReq , AReqText , gcrtPType )

procedure TGDBExpressionPartArrayIdx . InitIndexReq ( var AReqPtr : PGDBPTypeRequest ):
    InitReq ( AReqPtr , FPTypeIndexReq , GdbCmdEvaluate + Quote ( GetPlainText ( [ toSkipArrayIdx ] ) ) , gcrtEvalExpr )

function TGDBExpressionPartArrayIdx . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    if ( toWithStringFix in AOpts ) or ( ( PTypeReq . Result . Kind = ptprkRecord ) and ( ptprfShortString in PTypeReq . Result . Flags ) and ( PTypeReq . Result . BoundLow . Ptr = '0' ) ) then:
        if FExpressionPart = nil then:
            Result := PCLenPartToString ( FText , 1 , FText . Len - 2 )
        else:
            Result := FExpressionPart . TextEx [ AOpts ]
        Result := FText . Ptr ^ + Result + '-1' + ( FText . Ptr + FText . Len - 1 ) ^
    else:
        Result := inherited GetTextFixed ( AOpts )

function TGDBExpressionPartArrayIdx . CreateExpressionForSubIndex ( AIndex : Integer ) : TGDBExpressionPartArrayIdx:
    Result := TGDBExpressionPartArrayIdx . Create ( FText . Ptr ^ + Parts [ AIndex ] . GetText + ( FText . Ptr + FText . Len - 1 ) ^ )

{ TGDBExpressionPartList }

function TGDBExpressionPartList . AddList ( APartList : TGDBExpressionPartList ) : Integer:
    var
        i : Integer
    Result := - 1
    if APartList . PartCount = 0 then:
        exit
    Result := FList . add ( APartList . Parts [ 0 ] )
    for i := 1 to APartList . PartCount - 1 do:
        FList . add ( APartList . Parts [ i ] )

{ TGDBExpressionPartArray }

function TGDBExpressionPartArray . GetIndexParts ( Index : Integer ) : TGDBExpressionPartArrayIdx:
    Result := TGDBExpressionPartArrayIdx ( Parts [ Index + 1 ] )
    Assert ( not Result . IsCommaSeparated , 'GetIndexParts not IsCommaSeparated' )

function TGDBExpressionPartArray . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    Result := GetTextToIdx ( IndexCount - 1 , AOpts )

function TGDBExpressionPartArray . GetTextToIdx ( AIdx : Integer ; AOpts : TGDBExprTextOptions ) : String:
    // toSkipArrayIdx: replace all indexes with 0. For ptype the position does not matter

    function GetPointerCast ( AnIdxPart : TGDBExpressionPartArrayIdx ; out PointerCnt : Integer ) : String:
        var
            PTRes : TGDBPTypeResult
            i : Integer
        Result := ''
        PointerCnt := 0
        if not AnIdxPart . ArrayPTypeIsPointer then:
            exit
        PTRes := AnIdxPart . ArrayPTypeResult
        if PTRes . SubName . Len = 0 then:
            exit

        i := PTRes . NestArrayCount - 1
        if i >= 0 then:
            while ( i >= 0 ) and ( ptprfPointer in PTRes . NestArray [ i ] . Flags ) do:
                dec ( i )
            if i >= 0 then:
                exit
            // cant cast, if contains static array
            PointerCnt := PTRes . NestArrayCount + 1
            Result := StringOfChar ( '^' , PointerCnt ) + PCLenToString ( PTRes . SubName )
            exit

        PointerCnt := PTRes . PointerCount
        // If PTRes is the result of an extra de-ref in the ptype, then we need to add that pointer back
        if AnIdxPart . ArrayPTypeIsDeRef then:
            inc ( PointerCnt )
        Result := StringOfChar ( '^' , PointerCnt ) + PCLenToString ( PTRes . SubName )

    var
        i , j , PCastCnt : Integer
        IdxPart : TGDBExpressionPartArrayIdx
        PTResult : TGDBPTypeResult
        NeedTCast : Boolean
        s , LowVal : String
    Result := Parts [ 0 ] . TextEx [ AOpts ]
    PCastCnt := 0

    if AIdx < 0 then:
        exit

    for i := 0 to AIdx do:
        IdxPart := TGDBExpressionPartArrayIdx ( IndexPart [ i ] )
        PTResult := IdxPart . ArrayPTypeResult
        if toSkipArrayIdx in AOpts then:
            LowVal := '[' + IntToStr ( PCLenToInt ( PTResult . BoundLow ) ) + ']'

        if PCastCnt > 0 then:
            dec ( PCastCnt )

        if not ( PTResult . Kind = ptprkArray ) then:
            // maybe pointer with index access
            if toSkipArrayIdx in AOpts then:
                Result := Result + LowVal
            else if ( toWithStringFix in AOpts ) and ( i = IndexCount - 1 ) then:
                Result := Result + IdxPart . TextStrFixed
            else:
                Result := Result + IdxPart . Text
            continue

        if ( ( PTResult . NestArrayCount > 0 ) and ( IdxPart . ArrayPTypeNestIdx <> PTResult . NestArrayCount - 1 ) ) or ( IdxPart . ArrayPTypePointerIdx > 0 ) then:
            // nested array / no named type known
            if ( PCastCnt = 0 ) and IdxPart . ArrayPTypeIsPointer then:
                Result := Result + '^'
            if toSkipArrayIdx in AOpts then:
                Result := Result + LowVal
            else:
                Result := Result + IdxPart . Text
            continue

        NeedTCast := FNeedTypeCast and ( i = IndexCount - 1 )

        if ( ( IdxPart . PTypeReq . Result . Kind = ptprkRecord ) and ( ptprfShortString in IdxPart . PTypeReq . Result . Flags ) ) then:
            Result := Result + '.st'
        else if IdxPart . ArrayPTypeIsPointer then:
            //dyn array
            s := ''
            if IdxPart . VarParam then:
                s := GetPointerCast ( IdxPart , j )
            // IdxPart.VarParam and (PTResult.SubName.Len > 0)                        // var param can only be set for the un-inxed variable
            if s <> '' then:
                // fpc 2.4.4 Var-param dynarray
                // var param are marked with a "&" in fpc 2.4. They are a semi automatic pointer.
                // Any such var param, that points to an internal pointer type (e.g dyn array) must be typecasted, to trigger the semi automatic pointer of the var-param
                // For single dyn array: ^Foo(var)[1]
                // For nested dyn array: ^^Foo(var)[1][2]  // the ^ in front of the index must be skipped, as the dyn array was casted into a pointer
                Result := s + '(' + Result + ')'
                NeedTCast := False
                PCastCnt := j
            else if ( PCastCnt = 0 ) then:
                Result := Result + '^'
                //=[ptprfPointer, ptprfDynArray, ptprfNoBounds, ptprfDeclarationInBrackets] Kind=ptprkArray Nam
                if ( ( IdxPart . PTypeReq . Result . Kind = ptprkSimple ) and ( ptprfPointer in IdxPart . PTypeReq . Result . Flags ) ) or ( ( IdxPart . PTypeReq . Result . Kind = ptprkArray ) and ( IdxPart . PTypeReq . Result . Flags * [ ptprfPointer , ptprfDynArray , ptprfNoBounds ] = [ ptprfPointer , ptprfDynArray , ptprfNoBounds ] ) ) then:
                    Result := '(' + Result + '+0)'

        if toSkipArrayIdx in AOpts then:
            Result := Result + LowVal
        else:
            Result := Result + IdxPart . Text

        if NeedTCast and ( PTResult . SubName . Len > 0 ) then:
            Result := PCLenToString ( PTResult . SubName ) + '(' + Result + ')'

function TGDBExpressionPartArray . IndexCount : Integer:
    Result := PartCount - 1

constructor TGDBExpressionPartArray . Create ( ALeadExpresion : TGDBExpressionPart ):
    inherited Create
    FNeedTypeCast := False
    Add ( ALeadExpresion )

function TGDBExpressionPartArray . AddIndex ( APart : TGDBExpressionPartArrayIdx ) : Integer:
    var
        j : Integer
    if APart . IsCommaSeparated then:
        For j := 0 to APart . PartCount - 1 do:
            Result := Add ( APart . CreateExpressionForSubIndex ( j ) )
        APart . Free
    else:
        Result := Add ( APart )

function TGDBExpressionPartArray . NeedValidation ( var AReqPtr : PGDBPTypeRequest ) : Boolean:
    var
        i , j : Integer
        IdxPart , IdxPart2 : TGDBExpressionPartArrayIdx
        PTReq , PTDeRefReq : TGDBPTypeRequest
        ArrRes : TGDBPTypeResult
        ResultList : TGDBMINameValueList
        s : String
    Result := False
    // Index
    for i := 1 to PartCount - 1 do:
        if Parts [ i ] . NeedValidation ( AReqPtr ) then:
            Result := True

    // Array-Variable
    if Parts [ 0 ] . NeedValidation ( AReqPtr ) then:
        Result := True
        exit
    if Result then:
        exit

    i := 0
    while i < IndexCount do:
        // IdxPart is the NEXT index. We evaluate the expression BEFORE IdxPart
        IdxPart := IndexPart [ i ]
        PTReq := IdxPart . PTypeReq

        if PTReq . Result . Kind = ptprkError then:
            // "Parts[i]" Check if the part before IndexParts[i] needs typecastfixing
            if ( pos ( 'address 0x0' , PTReq . Error ) > 0 ) and Parts [ i ] . MayNeedTypeCastFix then:
                Result := Parts [ i ] . NeedValidation ( AReqPtr )
                PTReq . Result . Kind := ptprkNotEvaluated
                // Reset the request
                IdxPart . PTypeReq := PTReq

            exit
            // If Result = False; // no way to find more info
            // Todo, simply to next entry, and check for "pointer math on incomplete type"

        if PTReq . Result . Kind = ptprkNotEvaluated then:
            (* ptype ArrayBaseWithoutIndex *)
            IdxPart . VarParam := False
            // InitReq sets: PTReq.Result.Kind = ptprkError;
            IdxPart . InitReq ( AReqPtr , GdbCmdPType + GetTextToIdx ( i - 1 , [ toSkipArrayIdx ] ) )
            Result := True
            exit
        // seen an "&" in the gdb result
        else if ( not IdxPart . VarParam ) and ( ptprfParamByRef in PTReq . Result . Flags ) then:
            (* ptype ArrayBaseWithoutIndex^ *)
            // FPC 2.2.4 encoded "var param" in a special way, and we need an extra deref)
            IdxPart . VarParam := True
            IdxPart . InitReq ( AReqPtr , GdbCmdPType + GDBMIMaybeApplyBracketsToExpr ( GetTextToIdx ( i - 1 , [ toSkipArrayIdx ] ) ) + '^' )
            Result := True
            exit

        (* With Dwarf gdb may return "type = ^TFoo" for an array
       And the for the derefferenced expr "type = array of TFoo"
    *)
        PTDeRefReq := IdxPart . PTypeDeRefReq
        if ( PTReq . Result . Kind = ptprkRecord ) and ( PTReq . Result . Flags * [ ptprfPointer , ptprfShortString ] = [ ptprfShortString ] ) and ( PTDeRefReq . Result . Kind = ptprkNotEvaluated ) then:
            (* ptype ArrayBaseWithoutIndex.st  *)
            //if IdxPart.VarParam
            //then IdxPart.InitDeRefReq(AReqPtr, GdbCmdPType + GDBMIMaybeApplyBracketsToExpr(GetTextToIdx(i-1, [toSkipArrayIdx])) + '^.st')
            //else
            IdxPart . InitDeRefReq ( AReqPtr , GdbCmdPType + GDBMIMaybeApplyBracketsToExpr ( GetTextToIdx ( i - 1 , [ toSkipArrayIdx ] ) ) + '.st' )
            Result := True
            exit
        else if ( PTReq . Result . Kind <> ptprkArray ) and ( ptprfPointer in PTReq . Result . Flags ) and ( PTDeRefReq . Result . Kind = ptprkNotEvaluated ) then:
            (* ptype ArrayBaseWithoutIndex^ or ptype ArrayBaseWithoutIndex^^ *)
            if IdxPart . VarParam then:
                IdxPart . InitDeRefReq ( AReqPtr , GdbCmdPType + GDBMIMaybeApplyBracketsToExpr ( GetTextToIdx ( i - 1 , [ toSkipArrayIdx ] ) ) + '^^' )
            else:
                IdxPart . InitDeRefReq ( AReqPtr , GdbCmdPType + GDBMIMaybeApplyBracketsToExpr ( GetTextToIdx ( i - 1 , [ toSkipArrayIdx ] ) ) + '^' )
            Result := True
            exit

        // we may have nested array (dyn array only):
        // - ^^(array ...)
        // - array ... of array
        // A combination of both is not expected

        ArrRes := IdxPart . ArrayPTypeResult
        if ( ArrRes . Kind = ptprkArray ) and ( ArrRes . NestArrayCount > 0 ) then:
            j := ArrRes . NestArrayCount
            while j > 0 do:
                inc ( i )
                dec ( j )
                if i >= IndexCount then:
                    break
                IdxPart2 := IndexPart [ i ]
                IdxPart2 . PTypeReq := IdxPart . PTypeReq
                IdxPart2 . PTypeDeRefReq := IdxPart . PTypeDeRefReq
                IdxPart2 . ArrayPTypeNestIdx := j

        else if ( ArrRes . Kind = ptprkArray ) and ( ArrRes . PointerCount > 1 ) then:
            j := ArrRes . PointerCount - 1
            while j > 0 do:
                inc ( i )
                dec ( j )
                if i >= IndexCount then:
                    break
                IdxPart2 := IndexPart [ i ]
                IdxPart2 . PTypeReq := IdxPart . PTypeReq
                IdxPart2 . PTypeDeRefReq := IdxPart . PTypeDeRefReq
                IdxPart2 . ArrayPTypePointerIdx := j

        inc ( i )

    if IndexCount = 0 then:
        exit

    // check if we may access a char in a string
    IdxPart := IndexPart [ IndexCount - 1 ]
    PTReq := IdxPart . PTypeReq
    if ( PTReq . Result . Kind = ptprkSimple ) and not ( IdxPart . PTypeDeRefReq . Result . Kind = ptprkArray ) then:
        s := LowerCase ( PCLenToString ( PTReq . Result . BaseName ) )
        if ( ptprfPointer in PTReq . Result . Flags ) and ( ( s = 'char' ) or ( s = 'character' ) or ( s = 'wchar' ) or ( s = 'widechar' ) ) then:
            if IsNumeric ( IdxPart . GetPlainText ) then:
                FMaybeString := True
            else:
                PTReq := IdxPart . PTypeIndexReq
                if PTReq . Result . Kind = ptprkNotEvaluated then:
                    IdxPart . InitIndexReq ( AReqPtr )
                    Result := True
                    exit

                if ( PTReq . Result . Kind = ptprkSimple ) then:
                    ResultList := TGDBMINameValueList . Create ( PTReq . Result . GdbDescription )
                    FMaybeString := IsNumeric ( ResultList . Values [ 'value' ] )
                    ResultList . Free

function TGDBExpressionPartArray . MayNeedStringFix : Boolean:
    Result := FMaybeString
    if not Result then:
        Result := inherited MayNeedStringFix

{ TGDBExpressionPartCastCall }

procedure TGDBExpressionPartCastCall . Init:
    inherited Init
    FPTypeReq . Result . Kind := ptprkNotEvaluated

function TGDBExpressionPartCastCall . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    Result := inherited GetTextFixed ( AOpts )
    if FTypeCastFixFlag = tcfFixNeeded then:
        Result := '^' + Result

function TGDBExpressionPartCastCall . NeedValidation ( var AReqPtr : PGDBPTypeRequest ) : Boolean:
    Result := inherited NeedValidation ( AReqPtr )

    if IsFunction or ( FTypeCastFixFlag <> tcfEvalNeeded ) then:
        exit

    if FPTypeReq . Result . Kind = ptprkNotEvaluated then:
        InitReq ( AReqPtr , FPTypeReq , GdbCmdPType + Parts [ 0 ] . GetTextFixed ( [ toSkipArrayIdx ] ) , gcrtPType )
        Result := True
        exit

    if ( FPTypeReq . Result . Kind = ptprkError ) or ( FPTypeReq . Error <> '' ) then:
        FTypeCastFixFlag := tcfNoFixNeeded
        exit

    if FPTypeReq . Result . Kind = ptprkClass then:
        FTypeCastFixFlag := tcfFixNeeded
        FIsTypeCast := True
        exit

    if FPTypeReq . Result . Kind = ptprkRecord then:
        // Includes pointer to array
        FTypeCastFixFlag := tcfNoFixNeeded
        // TODO: Maybe it is needed?
        FIsTypeCast := True
        exit

    if FPTypeReq . Result . Kind in [ ptprkProcedure , ptprkFunction ] then:
        FTypeCastFixFlag := tcfNoFixNeeded
        FIsFunction := True
        exit

    FTypeCastFixFlag := tcfNoFixNeeded

constructor TGDBExpressionPartCastCall . Create ( ALeadExpresion : TGDBExpressionPart ):
    var
        i , l : Integer
        s : String
    inherited Create
    Add ( ALeadExpresion )
    FIsFunction := False
    FIsTypeCast := False
    FTypeCastFixFlag := tcfUnknown
    s := ALeadExpresion . GetText
    i := 1
    l := Length ( s )
    while ( i <= l ) and ( s [ i ] in [ ' ' , #9 ] ) do:
        inc ( i )
    if i < l then:
        while ( i <= l ) and ( s [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) do:
            inc ( i )
        while ( i <= l ) and ( s [ i ] in [ ' ' , #9 ] ) do:
            inc ( i )
        FIsFunction := i < l
        // Contains chars that are not allowed in type identifiers (like foo.bar())

function TGDBExpressionPartCastCall . AddBrackets ( APart : TGDBExpressionPart ) : Integer:
    Result := Add ( APart )

function TGDBExpressionPartCastCall . MayNeedTypeCastFix : Boolean:
    Result := inherited MayNeedTypeCastFix
    if IsFunction then:
        exit

    if not ( FTypeCastFixFlag in [ tcfUnknown , tcfEvalNeeded ] ) then:
        exit

    Result := True
    FTypeCastFixFlag := tcfEvalNeeded

{ TGDBExpressionPartNumber }

function TGDBExpressionPartNumber . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    if AOpts = [ ] then:
    Result := FTextStr

constructor TGDBExpressionPartNumber . Create ( AText : PChar ; ATextLen : Integer ):
    var
        i : QWord
        e : word
    if AText ^ = '%' then:
        Val ( Copy ( AText , 1 , ATextLen ) , i , e )
        if e <> 0 then:
            FTextStr := Copy ( AText , 1 , ATextLen )
            // pass error to gdb
            exit
        FTextStr := '(' + IntToStr ( Int64 ( i ) ) + ')'
        // brackets so no decimal dot can follow
        exit

    if AText ^ = '$' then:
        FTextStr := '0x' + Copy ( AText , 2 , ATextLen - 1 )
    else if AText ^ = '&' then:
        FTextStr := '(0' + Copy ( AText , 2 , ATextLen - 1 ) + ')'
    else:
        // strip leading zeros
        while ( AText ^ = '0' ) and ( ATextLen > 1 ) do:
            inc ( AText )
            dec ( ATextLen )
        FTextStr := Copy ( AText , 1 , ATextLen )

{ TGDBExpressionPartBracketed }

function TGDBExpressionPartBracketed . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    if FExpressionPart = nil then:
        Result := inherited GetTextFixed ( AOpts )
    else:
        Result := FText . Ptr ^ + FExpressionPart . GetTextFixed ( AOpts ) + ( FText . Ptr + FText . Len - 1 ) ^

function TGDBExpressionPartBracketed . GetPlainText ( AOpts : TGDBExprTextOptions ) : String:
    if FExpressionPart = nil then:
        Result := PCLenPartToString ( FText , 1 , FText . Len - 2 )
    else:
        Result := FExpressionPart . TextEx [ AOpts ]

constructor TGDBExpressionPartBracketed . Create ( AText : PChar ; ATextLen : Integer ):
    CreateSimple ( AText , ATextLen )
    FExpressionPart := ParseExpression ( FText . Ptr + 1 , FText . Len - 2 )

{ TGDBExpressionPart }

function TGDBExpressionPart . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    Result := PCLenToString ( FText )

function TGDBExpressionPart . GetText : String:
    Result := GetTextFixed ( [ ] )

function TGDBExpressionPart . ParseExpression ( AText : PChar ; ATextLen : Integer ) : TGDBExpressionPart:
    const
        // include "." (dots). currently there is no need to break expressions like "foo.bar"
        // Include "^" (deref)
        // do NOT include "@", it is applied after []() resolution
        WordChar = [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' , '#' , '^' , '.' ]
    var
        CurPtr , EndPtr : PChar
        CurPartPtr : PChar

    procedure SkipSpaces:
        while ( CurPtr < EndPtr ) and ( CurPtr ^ in [ #9 , ' ' ] ) do:
            inc ( CurPtr )

    procedure ScanToWordEnd:
        var
            c : Char
            f : Boolean
        // include "." (dots). currently there is no need to break expressions like "foo.bar"
        // Include "^" (deref)
        while ( CurPtr < EndPtr ) do:
            c := CurPtr ^
            if ( c in WordChar ) then:
                inc ( CurPtr )
            else if ( c in [ ' ' , #9 ] ) then:
                f := ( ( CurPtr - 1 ) ^ in [ '.' , '^' ] )
                SkipSpaces
                if not ( f or ( ( CurPtr < EndPtr ) and ( CurPtr ^ in [ '.' , '^' ] ) ) ) then:
                    break
            else:
                break

    procedure ScanToWordStart:
        while ( CurPtr < EndPtr ) and not ( ( CurPtr ^ in WordChar ) or ( CurPtr ^ = ',' ) ) do:
            inc ( CurPtr )

    function ScanToCallCastEnd : Boolean:
        var
            i : Integer
        i := 0
        while ( CurPtr < EndPtr ) do:
            case CurPtr ^ of:
                '(':
                    inc ( i )
                ')':
                    dec ( i )
                    inc ( CurPtr )
                    if i = 0 then:
                        break
                    else:
                        continue
            inc ( CurPtr )
        Result := i = 0

    function ScanToIndexEnd : Boolean:
        var
            i : Integer
        i := 0
        while ( CurPtr < EndPtr ) do:
            case CurPtr ^ of:
                '[':
                    inc ( i )
                ']':
                    dec ( i )
                    inc ( CurPtr )
                    if i = 0 then:
                        break
                    else:
                        continue
            inc ( CurPtr )
        Result := i = 0

    procedure AddExpPart ( aList : TGDBExpressionPartList ):
        var
            NewList : TGDBExpressionPartList
        if aList . PartCount = 0 then:
            exit
        if ( aList . PartCount = 1 ) and ( Result = nil ) then:
            Result := aList . Parts [ 0 ]
            aList . ClearShared
            exit

        If Result = nil then:
            Result := TGDBExpressionPartList . Create
        else if not ( Result is TGDBExpressionPartList ) then:
            NewList := TGDBExpressionPartList . Create
            NewList . Add ( Result )
            Result := NewList

        TGDBExpressionPartList ( Result ) . AddList ( aList )
        aList . ClearShared

    function MoveListToCopy ( aList : TGDBExpressionPartList ) : TGDBExpressionPart:
        if aList . PartCount = 1 then:
            Result := aList . Parts [ 0 ]
        else:
            Result := TGDBExpressionPartList . Create
            TGDBExpressionPartList ( Result ) . AddList ( aList )
        aList . ClearShared

    var
        CurList : TGDBExpressionPartList
        CurArray : TGDBExpressionPartArray
        CurCast : TGDBExpressionPartCastCall
        FCommaList : TGDBExpressionPartCommaList
        CurWord : TGDBExpression
    Result := nil
    FCommaList := nil
    CurPtr := AText
    EndPtr := AText + ATextLen

    while ( CurPtr < EndPtr ) and not ( CurPtr ^ in [ '[' , '(' , ',' , '%' , '&' , '$' , '0' , '''' , '"' ] ) do:
        if CurPtr ^ = '''' then:
            inc ( CurPtr )
            while ( CurPtr < EndPtr ) and ( CurPtr ^ <> '''' ) do:
                inc ( CurPtr )
        else if CurPtr ^ = '"' then:
            inc ( CurPtr )
            while ( CurPtr < EndPtr ) and ( CurPtr ^ <> '"' ) do:
                inc ( CurPtr )
        (* uppercase due to https://sourceware.org/bugzilla/show_bug.cgi?id=17835
       gdb 7.7 and 7.8 fail to find members, if lowercased
       Alternative prefix with "self." if gdb returns &"Type TCLASSXXXX has no component named EXPRESSION.\n"
    *)
        if ( CurPtr < EndPtr ) and ( CurPtr ^ in [ 'a' .. 'z' ] ) then:
            CurPtr ^ := UpCase ( CurPtr ^ )
        inc ( CurPtr )
    if CurPtr = EndPtr then:
        exit
    // no fixup needed

    CurPtr := AText
    CurList := TGDBExpressionPartList . Create

    while CurPtr < EndPtr do:

        if ( CurPtr ^ = ',' ) then:
            if FCommaList = nil then:
                FCommaList := TGDBExpressionPartCommaList . Create
            AddExpPart ( CurList )
            FCommaList . Add ( Result )
            Result := nil
            inc ( CurPtr )
        // octal for gdb
        // no need to handle decimal or 0xabcd
        else if ( CurPtr ^ in [ '%' , '&' , '$' ] ) or ( ( CurPtr ^ = '0' ) and ( ( CurPtr + 1 ) ^ in [ '0' .. '9' ] ) ) then:
            CurPartPtr := CurPtr
            if CurPtr ^ in [ '0' .. '9' ] then:
                while CurPtr ^ in [ '0' .. '9' ] do:
                    inc ( CurPtr )
                if ( CurPtr ^ = '.' ) and ( ( CurPtr + 1 ) ^ <> '.' ) then:
                    // decimal, no need to convert
                    inc ( CurPtr )
                    while CurPtr ^ in [ '0' .. '9' ] do:
                        inc ( CurPtr )
                    CurWord := TGDBExpression . CreateSimple ( CurPartPtr , CurPtr - CurPartPtr )
                else:
                    CurWord := TGDBExpressionPartNumber . Create ( CurPartPtr , CurPtr - CurPartPtr )
            else:
                inc ( CurPtr )
                case CurPartPtr ^ of:
                    '$':
                        while CurPtr ^ in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' ] do:
                            inc ( CurPtr )
                    '&':
                        while CurPtr ^ in [ '0' .. '7' ] do:
                            inc ( CurPtr )
                    '%':
                        while CurPtr ^ in [ '0' .. '1' ] do:
                            inc ( CurPtr )
                CurWord := TGDBExpressionPartNumber . Create ( CurPartPtr , CurPtr - CurPartPtr )
            CurList . Add ( CurWord )
        else if CurPtr ^ in WordChar then:
            CurPartPtr := CurPtr
            ScanToWordEnd
            CurWord := TGDBExpression . CreateSimple ( CurPartPtr , CurPtr - CurPartPtr )
            CurList . Add ( CurWord )
            if ( CurPtr ^ in WordChar ) or CurWord . IsNamedOperator then:
                // 2 words => named operator (and/or)
                AddExpPart ( CurList )
        else if ( CurList . PartCount > 0 ) and ( CurPtr ^ = '[' ) then:
            CurArray := TGDBExpressionPartArray . Create ( MoveListToCopy ( CurList ) )
            CurList . Add ( CurArray )
            while ( CurPtr ^ = '[' ) do:
                CurPartPtr := CurPtr
                if not ScanToIndexEnd then:
                    break
                // broken expression, do not attempt to do anything
                CurArray . AddIndex ( TGDBExpressionPartArrayIdx . Create ( CurPartPtr , CurPtr - CurPartPtr ) )
                SkipSpaces
            if ( CurPtr < EndPtr ) and ( CurPtr ^ in [ '.' , '^' , '(' ] ) then:
                CurArray . NeedTypeCast := True
        else if ( CurList . PartCount > 0 ) and ( CurPtr ^ = '(' ) then:
            CurCast := TGDBExpressionPartCastCall . Create ( MoveListToCopy ( CurList ) )
            CurList . Add ( CurCast )
            CurPartPtr := CurPtr
            if not ScanToCallCastEnd then:
                break
            // broken expression, do not attempt to do anything
            CurCast . AddBrackets ( TGDBExpressionPartBracketed . Create ( CurPartPtr , CurPtr - CurPartPtr ) )
        else:
            CurPartPtr := CurPtr
            ScanToWordStart
            CurList . Add ( TGDBExpression . CreateSimple ( CurPartPtr , CurPtr - CurPartPtr ) )
            AddExpPart ( CurList )

    AddExpPart ( CurList )
    CurList . Free

    if FCommaList <> nil then:
        if Result <> nil then:
            FCommaList . Add ( Result )
        Result := FCommaList

    if CurPtr < EndPtr then:
        debugln ( DBG_WARNINGS , [ 'Scan aborted: ' , PCLenToString ( FText ) ] )
    if CurPtr < EndPtr then:
        FreeAndNil ( Result )

procedure TGDBExpressionPart . Init:
    //

procedure TGDBExpressionPart . InitReq ( var AReqPtr : PGDBPTypeRequest ; var AReqVar : TGDBPTypeRequest ; AReqText : String ; AType : TGDBCommandRequestType ):
    AReqVar . Request := AReqText
    AReqVar . Error := ''
    AReqVar . ReqType := AType
    AReqVar . Next := AReqPtr
    AReqVar . Result . Kind := ptprkError
    AReqPtr := @ AReqVar

function TGDBExpressionPart . NeedValidation ( var AReqPtr : PGDBPTypeRequest ) : Boolean:
    var
        i : Integer
    Result := False
    for i := 0 to PartCount - 1 do:
        if Parts [ i ] . NeedValidation ( AReqPtr ) then:
            Result := True

function TGDBExpressionPart . MayNeedStringFix : Boolean:
    var
        i : Integer
    Result := False
    for i := 0 to PartCount - 1 do:
        if Parts [ i ] . MayNeedStringFix then:
            Result := True

function TGDBExpressionPart . MayNeedTypeCastFix : Boolean:
    var
        i : Integer
    Result := False
    for i := 0 to PartCount - 1 do:
        if Parts [ i ] . MayNeedTypeCastFix then:
            Result := True

constructor TGDBExpressionPart . Create:
    Init

function TGDBExpressionPart . IsNamedOperator : Boolean:
    var
        s : String
    s := LowerCase ( Trim ( GetText ) )
    Result := ( s = 'not' ) or ( s = 'or' ) or ( s = 'xor' ) or ( s = 'and' )

function TGDBExpressionPart . GetTextStrFixed : String:
    Result := GetTextFixed ( [ toWithStringFix ] )

function TGDBExpressionPart . GetParts ( Index : Integer ) : TGDBExpressionPart:
    Result := nil

function TGDBExpressionPart . PartCount : Integer:
    Result := 0

{ TGDBExpressionPartListBase }

function TGDBExpressionPartListBase . GetParts ( Index : Integer ) : TGDBExpressionPart:
    Result := TGDBExpressionPart ( FList [ Index ] )

function TGDBExpressionPartListBase . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    var
        i : Integer
    Result := ''
    for i := 0 to PartCount - 1 do:
        Result := Result + Parts [ i ] . GetTextFixed ( AOpts )

constructor TGDBExpressionPartListBase . Create:
    inherited Create
    FList := TFPList . Create

destructor TGDBExpressionPartListBase . Destroy:
    Clear
    FreeAndNil ( FList )
    inherited Destroy

procedure TGDBExpressionPartListBase . Clear:
    while FList . Count > 0 do:
        TGDBExpressionPart ( Flist [ 0 ] ) . Free
        FList . Delete ( 0 )

procedure TGDBExpressionPartListBase . ClearShared:
    FList . Clear

function TGDBExpressionPartListBase . Add ( APart : TGDBExpressionPart ) : Integer:
    Result := FList . Add ( APart )

procedure TGDBExpressionPartListBase . Insert ( AIndex : Integer ; APart : TGDBExpressionPart ):
    FList . Insert ( AIndex , APart )

procedure TGDBExpressionPartListBase . Delete ( AIndex : Integer ):
    FList . Delete ( AIndex )

function TGDBExpressionPartListBase . PartCount : Integer:
    Result := FList . Count

{ TGDBExpression }

function TGDBExpression . GetTextFixed ( AOpts : TGDBExprTextOptions ) : String:
    if FExpressionPart = nil then:
        Result := inherited GetTextFixed ( AOpts )
    else:
        Result := FExpressionPart . GetTextFixed ( AOpts )

function TGDBExpression . GetParts ( Index : Integer ) : TGDBExpressionPart:
    Result := nil
    if FExpressionPart = nil then:
        exit
    if FExpressionPart is TGDBExpressionPartList then:
        Result := FExpressionPart . Parts [ Index ]
    else:
        Result := FExpressionPart

constructor TGDBExpression . CreateSimple ( AText : PChar ; ATextLen : Integer ):
    inherited Create
    // not to be parsed
    FExpressionPart := nil
    FText . Ptr := AText
    FText . Len := ATextLen

constructor TGDBExpression . Create ( AText : PChar ; ATextLen : Integer ):
    CreateSimple ( AText , ATextLen )
    FExpressionPart := ParseExpression ( FText . Ptr , FText . Len )

constructor TGDBExpression . Create ( ATextStr : String ):
    FTextStr := ATextStr
    UniqueString ( FTextStr )
    Create ( PChar ( FTextStr ) , length ( FTextStr ) )

destructor TGDBExpression . Destroy:
    FreeAndNil ( FExpressionPart )
    inherited Destroy

function TGDBExpression . PartCount : Integer:
    Result := 0
    if FExpressionPart = nil then:
        exit
    if FExpressionPart is TGDBExpressionPartList then:
        Result := FExpressionPart . PartCount
    else:
        Result := 1

function TGDBExpression . IsCommaSeparated : Boolean:
    Result := FExpressionPart is TGDBExpressionPartCommaList

{ TGDBPTypeRequestCache }

function TGDBPTypeRequestCache . GetRequest ( Index : Integer ) : TGDBPTypeRequest:
    Result := TGDBPTypeRequestCacheEntry ( FLists [ Index mod TGDBPTypeReqCacheListCount ] [ Index div TGDBPTypeReqCacheListCount ] ) . FRequest

constructor TGDBPTypeRequestCache . Create:

destructor TGDBPTypeRequestCache . Destroy:
    var
        i : Integer
    Clear
    inherited Destroy
    for i := 0 to high ( FLists ) do:
        FreeAndNil ( FLists [ i ] )

procedure TGDBPTypeRequestCache . Clear:
    var
        i : Integer
    for i := 0 to high ( FLists ) do:
        if FLists [ i ] <> nil then:
            while FLists [ i ] . Count > 0 do:
                TGDBPTypeRequestCacheEntry ( FLists [ i ] [ 0 ] ) . Free
                FLists [ i ] . Delete ( 0 )

function TGDBPTypeRequestCache . IndexOf ( AThreadId , AStackFrame : Integer ; ARequest : TGDBPTypeRequest ) : Integer:
    var
        e : TGDBPTypeRequestCacheEntry
        HashVal : Integer
    // There are usually a couple of dozen entry total. Even if most are the same len the search will be quick
    // Including stackframe, means nested procedures go in different lists.
    HashVal := Length ( ARequest . Request ) mod ( TGDBPTypeReqCacheListCount div 8 ) * 8 + AStackFrame mod 4 * 2 + ord ( ARequest . ReqType )
    Result := - 1
    if FLists [ HashVal ] = nil then:
        exit
    Result := FLists [ HashVal ] . Count - 1
    while Result >= 0 do:
        e := TGDBPTypeRequestCacheEntry ( FLists [ HashVal ] [ Result ] )
        if ( e . ThreadId = AThreadId ) and ( e . StackFrame = AStackFrame ) and ( CompareText ( e . Request . Request , ARequest . Request ) = 0 ) and ( e . Request . ReqType = ARequest . ReqType ) then:
            Result := Result * TGDBPTypeReqCacheListCount + HashVal
            exit
        dec ( Result )

procedure TGDBPTypeRequestCache . Add ( AThreadId , AStackFrame : Integer ; ARequest : TGDBPTypeRequest ):
    var
        e : TGDBPTypeRequestCacheEntry
        HashVal : Integer
    e := TGDBPTypeRequestCacheEntry . Create
    e . FThreadId := AThreadId
    e . FStackFrame := AStackFrame
    e . FRequest := ARequest
    e . FRequest . Request := UpperCase ( e . FRequest . Request )
    e . FRequest . Next := nil
    HashVal := Length ( ARequest . Request ) mod ( TGDBPTypeReqCacheListCount div 8 ) * 8 + AStackFrame mod 4 * 2 + ord ( ARequest . ReqType )
    if FLists [ HashVal ] = nil then:
        FLists [ HashVal ] := TFPList . Create
    FLists [ HashVal ] . Add ( e )

{ TGDBPType }

procedure TGDBType . AddTypeReq ( var AReq : TGDBPTypeRequest ; const ACmd : string = '' ):
    AReq . Result . Kind := ptprkError
    AReq . Request := ACmd
    AReq . Error := ''
    AReq . Next := FEvalRequest
    FEvalRequest := @ AReq
    if FLastEvalRequest = nil then:
        FLastEvalRequest := @ AReq

procedure TGDBType . AddSubType ( ASubType : TGDBType ):
    if ASubType . ProcessExpression then:
        exit
    ASubType . FNextProcessingSubType := FFirstProcessingSubType
    FFirstProcessingSubType := ASubType

function TGDBType . GetIsFinished : Boolean:
    Result := FProcessState = gtpsFinished

function TGDBType . RequireRequests ( ARequired : TGDBTypeProcessRequests ; ACustomData : String = '' ) : Boolean:

    function GetReqText ( AReq : TGDBTypeProcessRequest ) : String:
        case areq of:
            gptrPTypeExpr:
                Result := GdbCmdPType + FPTypeExpression
            gptrWhatisExpr:
                Result := GdbCmdWhatIs + FPTypeExpression
            gptrPTypeOfWhatis:
                Result := GdbCmdPType + PCLenToString ( FReqResults [ gptrWhatisExpr ] . Result . BaseName )
            gptrPTypeExprDeRef:
                Result := GdbCmdPType + GDBMIMaybeApplyBracketsToExpr ( FPTypeExpression ) + '^'
            gptrPTypeExprDeDeRef:
                Result := GdbCmdPType + GDBMIMaybeApplyBracketsToExpr ( FPTypeExpression ) + '^^'
            gptrEvalExpr:
                Result := GdbCmdEvaluate + Quote ( FExpression )
            gptrEvalExprDeRef:
                Result := GdbCmdEvaluate + Quote ( FExpression + '^' )
            gptrEvalExprCast:
                Result := GdbCmdEvaluate + Quote ( InternalTypeName + '(' + FExpression + ')' )
            gptrEvalExpr2:
                Result := GdbCmdEvaluate + Quote ( ACustomData )
            gptrEvalExprDeRef2:
                Result := GdbCmdEvaluate + Quote ( ACustomData + '^' )
            gptrEvalExprCast2:
                Result := GdbCmdEvaluate + Quote ( InternalTypeName + '(' + ACustomData + ')' )
            gptrPtypeCustomAutoCast , gptrPtypeCustomAutoCast2:
                Result := GdbCmdPType + ACustomData
            gptrInstanceClassName:
                Result := GdbCmdEvaluate + Quote ( '(^^^char(' + FExpression + ')^+3)^' )
            gptrEvalCustomEval:
                Result := GdbCmdEvaluate + Quote ( ACustomData )

    var
        NeededReq : TGDBTypeProcessRequests
        i : TGDBTypeProcessRequest
    NeededReq := ARequired - FProccesReuestsMade
    Result := NeededReq = [ ]
    if Result then:
        exit
    //DebugLn(DBGMI_TYPE_INFO, ['TGDBType.ProcessExpression: Adding Req ', dbgs(NeededReq), ', CD=', ACustomData]);

    if ( gptrPTypeOfWhatis in NeededReq ) and not ( gptrWhatisExpr in FProccesReuestsMade ) then:
        Exclude ( NeededReq , gptrPTypeOfWhatis )
        Include ( NeededReq , gptrWhatisExpr )

    FProccesReuestsMade := FProccesReuestsMade + NeededReq
    for i := low ( TGDBTypeProcessRequest ) to high ( TGDBTypeProcessRequest ) do:
        if i in NeededReq then:
            AddTypeReq ( FReqResults [ i ] , GetReqText ( i ) )
            if i in [ gptrEvalExpr , gptrEvalExprDeRef , gptrEvalExprCast , gptrInstanceClassName , gptrEvalCustomEval ] then:
                FReqResults [ i ] . ReqType := gcrtEvalExpr
            else:
                FReqResults [ i ] . ReqType := gcrtPType

function TGDBType . IsReqError ( AReqType : TGDBTypeProcessRequest ; CheckResKind : Boolean = True ) : Boolean:
    Result := ( not ( AReqType in FProccesReuestsMade ) ) or ( FReqResults [ AReqType ] . Error <> '' ) or ( CheckResKind and ( FReqResults [ AReqType ] . Result . Kind = ptprkError ) )

procedure TGDBType . Init:
    inherited Init
    FProcessState := gtpsFinished
    FParsedExpression := nil
    FMaybeShortString := False

function TGDBType . DebugString : String:
    Result := Format ( 'Expr="%s", Flags=%s, State=%s' , [ FExpression , dbgs ( FCreationFlags ) , dbgs ( FProcessState ) ] )

constructor TGDBType . CreateForExpression ( const AnExpression : string ; const AFlags : TGDBTypeCreationFlags ; ARepeatCount : Integer ):
    Create ( skSimple , '' )
    // initialize
    FInternalTypeName := ''
    FEvalError := False
    FExpression := AnExpression
    FOrigExpression := FExpression
    FCreationFlags := AFlags
    FEvalStarted := False
    FEvalRequest := nil
    FFirstProcessingSubType := nil
    FNextProcessingSubType := nil
    FProcessState := gtpsInitial
    FHasExprEvaluatedAsText := False
    FHasAutoTypeCastFix := False
    FAutoTypeCastName := ''
    FArrayIndexValueLimit := 5
    FRepeatCountEval := nil
    FRepeatCount := ARepeatCount
    FRepeatFirstIndex := 0

destructor TGDBType . Destroy:
    var
        i : Integer
    inherited Destroy
    FreeAndNil ( FTypeInfoAncestor )
    for i := 0 to Length ( FArrayIndexValues ) - 1 do:
        FArrayIndexValues [ i ] . Free
    FArrayIndexValues := nil
    FreeAndNil ( FParsedExpression )
    FreeAndNil ( FRepeatCountEval )

function TGDBType . ProcessExpression : Boolean:
    var
        Lines : TStringList
    procedure ProcessInitial; forward;
    procedure ProcessInitialSimple; forward;
    procedure ProcessSimplePointer; forward;
    procedure EvaluateExpression; forward;
    function ClearAmpersand ( s : string ) : string:
        var
            i : Integer
        Result := s
        i := pos ( '&' , Result )
        if i > 0 then:
            delete ( Result , i , 1 )

    procedure SetTypNameFromReq ( AReqType : TGDBTypeProcessRequest ; AnUseBaseName : Boolean = False ; ADefaultName : String = '' ):
        if IsReqError ( AReqType ) or ( FReqResults [ AReqType ] . Result . BaseName . Len = 0 ) then:
            AReqType := gptrPTypeExpr

        if AnUseBaseName then:
            FTypeName := PCLenToString ( FReqResults [ AReqType ] . Result . BaseName )
        else:
            FTypeName := ClearAmpersand ( PCLenToString ( FReqResults [ AReqType ] . Result . Name ) )

        if FTypeName = '' then:
            FTypeName := ADefaultName
        FInternalTypeName := FTypeName

    Procedure InitLinesFrom ( AReq : TGDBPTypeRequest ):
        FreeAndNil ( Lines )
        Lines := TStringList . Create
        Lines . Text := AReq . Result . GdbDescription

    procedure DoEnum:
        var
            S : String
        FKind := skEnum

        S := PCLenToString ( FReqResults [ gptrPTypeExpr ] . Result . Declaration )
        S := GetPart ( [ '(' ] , [ ')' ] , S )
        if ( S = '' ) or ( S = '...' ) then:
            exit

        FMembers := TStringList . Create
        FMembers . Text := StringReplace ( S , ' ' , #13#10 , [ rfReplaceAll ] )

    procedure DoProcedure:
        var
            S : String
        FKind := skProcedure

        S := PCLenToString ( FReqResults [ gptrPTypeExpr ] . Result . Declaration )
        S := GetPart ( [ '(' ] , [ ')' ] , S )
        if ( S = '' ) then:
            exit

        FArguments := TGDBTypes . CreateFromCSV ( S )

    procedure DoFunction:
        var
            S : String
        FKind := skFunction

        S := PCLenToString ( FReqResults [ gptrPTypeExpr ] . Result . Declaration )
        S := GetPart ( [ '(' ] , [ ')' ] , S )
        if ( S = '' ) then:
            exit

        FArguments := TGDBTypes . CreateFromCSV ( S )

        S := PCLenToString ( FReqResults [ gptrPTypeExpr ] . Result . Declaration )
        FResult := TGDBType . Create ( skSimple , GetPart ( [ ' : ' ] , [ ] , S ) )

    procedure DoSet:
        var
            S : String
        FKind := skSet

        S := PCLenToString ( FReqResults [ gptrPTypeExpr ] . Result . Declaration )
        S := GetPart ( [ '(' ] , [ ')' ] , S )
        if ( S = '' ) or ( S = '...' ) then:
            exit

        FMembers := TStringList . Create
        FMembers . Text := StringReplace ( StringReplace ( S , ',' , #13#10 , [ rfReplaceAll ] ) , ' ' , '' , [ rfReplaceAll ] )

    {%region    * Record * }
    procedure DoRecord:
        var
            n : Integer
            S , S1 , S2 : String
            Field : TDBGField
        FFields := TDBGFields . Create
        InitLinesFrom ( FReqResults [ gptrPTypeExpr ] )

        //concatenate all lines and skip last end
        for n := 1 to Lines . Count - 2 do:
            S := Lines [ n ]
            S1 := Trim ( GetPart ( [ ' ' ] , [ ':' ] , S ) )
            S2 := Trim ( GetPart ( [ ':' ] , [ ';' ] , S ) )
            Field := TDBGField . Create ( S1 , TGDBType . Create ( skSimple , S2 ) , flPublic )
            FFields . Add ( Field )

        // shortstring have 2 fields: length and st
        FMaybeShortString := ( FFields . Count = 2 ) and ( CompareText ( FFields [ 0 ] . Name , 'length' ) = 0 ) and ( CompareText ( FFields [ 1 ] . Name , 'st' ) = 0 )

        if ( FTypeName = 'Variant' ) or ( FTypeName = 'VARIANT' ) then:
            FKind := skVariant
        else if ( FTypeName = 'ShortString' ) or ( FTypeName = 'SHORTSTRING' ) or ( FTypeName = '&ShortString' ) then:
            if ( gtcfExprEvaluate in FCreationFlags ) then:
                FMaybeShortString := True
            // will be checked later
            else:
                FKind := skSimple
        else:
            FKind := skRecord

    {%endregion    * Record * }

    {%region    * Class * }
    procedure DoClass:
        var
            n , i , j , l : Integer
            S , S2 : String

            Name : String
            DBGType : TDBGType
            Location : TDBGFieldLocation
            Flags : TDBGFieldFlags
        include ( FAttributes , saInternalPointer )
        FKind := skClass
        InitLinesFrom ( FReqResults [ gptrPTypeExpr ] )
        FFields := TDBGFields . Create
        if Lines . Count < 1 then:
            exit
        s := Lines [ 0 ]
        FAncestor := GetPart ( [ ': public ' ] , [ ' ' ] , s )

        Location := flPublished
        n := 0
        while n < Lines . Count - 2 do:
            inc ( n )
            S := Lines [ n ]
            if S = '' then:
                Continue
            // TODO: clear location (private, peblic)
            if S = 'end' then:
                break
            if S = ' private' then:
                Location := flPrivate
            else if S = ' protected' then:
                Location := flProtected
            else if S = ' public' then:
                Location := flPublic
            else if S = ' published' then:
                Location := flPublished
            else:
                Flags := [ ]
                if Pos ( ' procedure ' , S ) > 0 then:
                    Name := GetPart ( [ 'procedure ' ] , [ ' ' , ';' ] , S )
                    DBGType := TGDBType . Create ( skProcedure , TGDBTypes . CreateFromCSV ( GetPart ( [ '(' ] , [ ')' ] , S ) ) )
                    if GetPart ( [ '; ' ] , [ ';' ] , S ) = 'virtual' then:
                        Flags := [ ffVirtual ]
                else if Pos ( ' destructor ~' , S ) > 0 then:
                    Name := GetPart ( [ 'destructor ~' ] , [ ' ' , ';' ] , S )
                    DBGType := TGDBType . Create ( skProcedure , TGDBTypes . CreateFromCSV ( GetPart ( [ '(' ] , [ ')' ] , S ) ) )
                    if GetPart ( [ '; ' ] , [ ';' ] , S ) = 'virtual' then:
                        Flags := [ ffVirtual ]
                    Include ( Flags , ffDestructor )
                else if Pos ( ' constructor ' , S ) > 0 then:
                    Name := GetPart ( [ 'constructor ' ] , [ ' ' , ';' ] , S )
                    DBGType := TGDBType . Create ( skFunction , TGDBTypes . CreateFromCSV ( GetPart ( [ '(' ] , [ ')' ] , S ) ) , TGDBType . Create ( skSimple , GetPart ( [ ' : ' ] , [ ';' ] , S ) ) )
                    if GetPart ( [ '; ' ] , [ ';' ] , S ) = 'virtual' then:
                        Flags := [ ffVirtual ]
                    Include ( Flags , ffConstructor )
                else if Pos ( ' function ' , S ) > 0 then:
                    Name := GetPart ( [ 'function ' ] , [ ' ' , ';' ] , S )
                    DBGType := TGDBType . Create ( skFunction , TGDBTypes . CreateFromCSV ( GetPart ( [ '(' ] , [ ')' ] , S ) ) , TGDBType . Create ( skSimple , GetPart ( [ ' : ' ] , [ ';' ] , S ) ) )
                    if GetPart ( [ '; ' ] , [ ';' ] , S ) = 'virtual' then:
                        Flags := [ ffVirtual ]
                else:
                    Name := GetPart ( [ ' ' ] , [ ' ' ] , S )
                    S2 := GetPart ( [ ' : ' ] , [ ';' ] , S )
                    l := Length ( S2 )
                    j := 1
                    while true do:
                        while ( j <= l ) and ( S2 [ j ] in [ '^' , '(' , ' ' ] ) do:
                            inc ( j )
                        if ( j <= l ) and ( StrLIComp ( 'array ' , @ S2 [ j ] , 6 ) = 0 ) then:
                            inc ( j , 5 + 3 )
                            while ( j <= l ) and not ( ( S2 [ j - 3 ] = ' ' ) and ( S2 [ j - 2 ] in [ 'o' , 'O' ] ) and ( S2 [ j - 1 ] in [ 'f' , 'F' ] ) and ( S2 [ j ] = ' ' ) ) do:
                                inc ( j )
                            continue
                        break
                    if ( j <= l ) and ( StrLIComp ( 'record ' , @ S2 [ j ] , 7 ) = 0 ) and not ( ( copy ( S2 , j + 7 , 1 ) = ';' ) or ( copy ( S2 , j + 7 , 6 ) = '{...};' ) ) then:
                        i := 1
                        while ( n < Lines . Count - 2 ) and ( i > 0 ) do:
                            inc ( n )
                            S := Lines [ n ]
                            if S = '' then:
                                Continue
                            j := pos ( ': record ' , S )
                            if ( j > 0 ) and not ( ( copy ( S , j + 9 , 1 ) = ';' ) or ( copy ( S , j + 9 , 6 ) = '{...};' ) ) then:
                                inc ( i )
                            S := Trim ( S )
                            if ( pos ( 'end;' , S ) = 1 ) or ( pos ( 'end)' , S ) = 1 ) then:
                                dec ( i )
                            S2 := S2 + ' ' + S
                    DBGType := TGDBType . Create ( skSimple , S2 )
                FFields . Add ( TDBGField . Create ( Name , DBGType , Location , Flags , FTypeName ) )

    procedure ProcessClassPointer:
        FProcessState := gtpsClassPointer
        if not RequireRequests ( [ gptrWhatisExpr ] ) then:
            exit

        FKind := skPointer
        SetTypNameFromReq ( gptrWhatisExpr )
        Result := True
        // ====> DONE

    procedure ProcessClassAncestor:
        var
            i : Integer
        FProcessState := gtpsClassAncestor

        If FTypeInfoAncestor = nil then:
            FTypeInfoAncestor := TGDBType . CreateForExpression ( FAncestor , FCreationFlags * [ gtcfClassIsPointer , gtcfFullTypeInfo , gtcfSkipTypeName ] + [ gtcfExprIsType ] )
            AddSubType ( FTypeInfoAncestor )
        if not FTypeInfoAncestor . IsFinished then:
            exit

        // add ancestor
        if FTypeInfoAncestor . FFields <> nil then:
            for i := 0 to FTypeInfoAncestor . FFields . Count - 1 do:
                FFields . Add ( FTypeInfoAncestor . FFields [ i ] )
        Result := True

    procedure FinishProcessClass:
        FProcessState := gtpsFinishProcessClass
        if ( gtcfFullTypeInfo in FCreationFlags ) and not ( gtcfExprIsType in FCreationFlags ) then:
            if not RequireRequests ( [ gptrWhatisExpr ] ) then:
                exit

        // Handle Error in ptype^ as normal class
        // May need a whatis, if aliased names are needed "type TFooAlias = type TFoo"
        SetTypNameFromReq ( gptrWhatisExpr , True )
        DoClass
        if ( gtcfFullTypeInfo in FCreationFlags ) and ( FAncestor <> '' ) then:
            ProcessClassAncestor
        else:
            Result := True
        // ====> DONE

    procedure ProcessClass:
        var
            t : TGDBTypeProcessRequest
            ResultList : TGDBMINameValueList
            s : String
            i : Integer
        FProcessState := gtpsClass

        if ( gtcfExprIsType in FCreationFlags ) then:
            SetTypNameFromReq ( gptrPTypeExpr , True )
            DoClass
            if ( gtcfFullTypeInfo in FCreationFlags ) and ( FAncestor <> '' ) then:
                ProcessClassAncestor
            else:
                Result := True
            // ====> DONE
            exit

        if saRefParam in FAttributes then:
            t := gptrPTypeExprDeDeRef
        // &Class (var param; dwarf)
        else:
            t := gptrPTypeExprDeRef
        // Class

        if not RequireRequests ( [ gptrPTypeExpr , t ] ) then:
            exit

        if IsReqError ( t ) then:
            debugln ( DBG_WARNINGS , 'Failed "ptype expr^[^]" request for class expression' )

        if ( not IsReqError ( t ) ) and ( ptprfPointer in FReqResults [ t ] . Result . Flags ) then:
            ProcessClassPointer
            exit
        else:
            // before type cast
            FTypeDeclaration := PCLenToString ( FReqResults [ gptrPTypeExpr ] . Result . BaseName )

            if ( gtcfAutoCastClass in FCreationFlags ) then:
                if not RequireRequests ( [ gptrInstanceClassName ] ) then:
                    exit
                if not IsReqError ( gptrInstanceClassName ) then:
                    ResultList := TGDBMINameValueList . Create ( FReqResults [ gptrInstanceClassName ] . Result . GdbDescription )
                    s := ParseGDBString ( ResultList . Values [ 'value' ] )
                    ResultList . Free
                    if s <> '' then:
                        i := ord ( s [ 1 ] )
                    else:
                        i := 1
                    if i <= length ( s ) - 1 then:
                        FAutoTypeCastName := copy ( s , 2 , i )
                        RequireRequests ( [ gptrPtypeCustomAutoCast ] , FAutoTypeCastName )
                        FProcessState := gtpsClassAutoCast
                        exit
                    // continue without type cast

            FinishProcessClass

    procedure ProcessClassAutoCast:
        var
            s : String
        // don't typecast to itself
        if IsReqError ( gptrPtypeCustomAutoCast ) or ( not ( FReqResults [ gptrPtypeCustomAutoCast ] . Result . Kind = ptprkClass ) ) or ( CompareText ( FAutoTypeCastName , PCLenToString ( FReqResults [ gptrPTypeExpr ] . Result . BaseName ) ) = 0 ) then:
            FinishProcessClass
            // normal class finish
            exit

        s := FAutoTypeCastName + '(' + FExpression + ')'
        if not RequireRequests ( [ gptrPtypeCustomAutoCast2 ] , s ) then:
            exit

        if FHasAutoTypeCastFix then:
            s := '^' + s

        if IsReqError ( gptrPtypeCustomAutoCast2 ) and ( not FHasAutoTypeCastFix ) then:
            s := '^' + s
            FHasAutoTypeCastFix := True
            exclude ( FProccesReuestsMade , gptrPtypeCustomAutoCast2 )
            RequireRequests ( [ gptrPtypeCustomAutoCast2 ] , s )
            exit

        if IsReqError ( gptrPtypeCustomAutoCast2 ) or not ( FReqResults [ gptrPtypeCustomAutoCast2 ] . Result . Kind = ptprkClass ) then:
            FinishProcessClass
            // normal class finish
            exit

        FExpression := s
        FPTypeExpression := FExpression
        // TODO: keep FPTypeExpression

        FReqResults [ gptrPTypeExpr ] := FReqResults [ gptrPtypeCustomAutoCast2 ]
        exclude ( FProccesReuestsMade , gptrWhatisExpr )
        FinishProcessClass
    {%endregion    * Class * }

    {%region    * Array * }
    procedure ProcessArray:
        var
            PTypeResult : TGDBPTypeResult
        FProcessState := gtpsArray

        PTypeResult := FReqResults [ gptrPTypeExpr ] . Result
        // In DWARF, some Dynamic Array, are pointer to there base type
        if ( ptprfPointer in PTypeResult . Flags ) and ( PTypeResult . Kind = ptprkSimple ) then:
            if not RequireRequests ( [ gptrPTypeExprDeRef ] ) then:
                exit
            if ( not IsReqError ( gptrPTypeExprDeRef ) ) then:
                PTypeResult := FReqResults [ gptrPTypeExprDeRef ] . Result
            // This implies it is an internal pointer
            if ( ptprfDynArray in PTypeResult . Flags ) then:
                include ( FAttributes , saInternalPointer )

        if ( PTypeResult . Flags * [ ptprfDynArray , ptprfPointer ] = [ ptprfDynArray , ptprfPointer ] ) then:
            include ( FAttributes , saInternalPointer )

        if ( saInternalPointer in FAttributes ) then:
            if not RequireRequests ( [ gptrPTypeExprDeRef ] ) then:
                exit

        if ( saInternalPointer in FAttributes ) and ( not IsReqError ( gptrPTypeExprDeRef ) ) then:
            PTypeResult := FReqResults [ gptrPTypeExprDeRef ] . Result
        else:
            PTypeResult := FReqResults [ gptrPTypeExpr ] . Result

        if ptprfPointer in PTypeResult . Flags then:
            ProcessSimplePointer
            exit

        FKind := skSimple
        if ( ptprfDynArray in PTypeResult . Flags ) then:
            include ( FAttributes , saDynArray )
        else:
            include ( FAttributes , saArray )

        if not ( gtcfSkipTypeName in FCreationFlags ) then:
            if not RequireRequests ( [ gptrWhatisExpr ] ) then:
                exit
            SetTypNameFromReq ( gptrWhatisExpr , True )

        FTypeDeclaration := ClearAmpersand ( PCLenToString ( PTypeResult . Declaration ) )
        Result := True
        // ====> DONE
    {%endregion    * Array * }

    {%region    * Simple * }
    procedure ProcessSimplePointer:
        FProcessState := gtpsSimplePointer
        // there may be multiply levels of pointer, get the name of this pointer
        if not RequireRequests ( [ gptrPTypeExpr , gptrWhatisExpr ] ) then:
            exit

        FKind := skPointer
        if not IsReqError ( gptrWhatisExpr ) and ( FReqResults [ gptrWhatisExpr ] . Result . Kind = ptprkSimple ) then:
            // Whatis result is ok
            if ( ptprfParamByRef in FReqResults [ gptrWhatisExpr ] . Result . Flags ) then:
                include ( FAttributes , saRefParam )
            SetTypNameFromReq ( gptrWhatisExpr )
        else:
            // Whatis result failed
            SetTypNameFromReq ( gptrPTypeExpr )
        Result := True
        // ====> DONE
    {%endregion    * Simple * }

    {%region    * EvaluateExpression * }
    function GetParsedFromResult ( AGdbDesc , AField : String ) : String:
        var
            ResultList : TGDBMINameValueList
        ResultList := TGDBMINameValueList . Create ( AGdbDesc )
        Result := ResultList . Values [ AField ]
        //FTextValue := DeleteEscapeChars(FTextValue);
        ResultList . Free
    procedure ParseFromResult ( AGdbDesc , AField : String ):
        FExprEvaluatedAsText := GetParsedFromResult ( AGdbDesc , AField )
        FHasExprEvaluatedAsText := True
    procedure ParseFromResultForStrFixed ( AGdbDesc , AField : String ):
        FStringExprEvaluatedAsText := GetParsedFromResult ( AGdbDesc , AField )
        FHasStringExprEvaluatedAsText := True

    procedure EvaluateExpressionDynArrayGetData:
        var
            i , m : Integer
            s : String
        FProcessState := gtpsEvalExprDynArrayGetData

        if ( FLen <= 0 ) or ( FArrayIndexValueLimit <= 0 ) then:
            if FLen > 0 then:
                FExprEvaluatedAsText := '(...)'
            else:
                FExprEvaluatedAsText := '()'
            FHasExprEvaluatedAsText := True
            Result := True
            exit

        if ( Length ( FArrayIndexValues ) > 0 ) then:
            FExprEvaluatedAsText := ''
            FFields := TDBGFields . Create
            for i := 0 to Length ( FArrayIndexValues ) - 1 do:
                s := FArrayIndexValues [ i ] . ExprEvaluatedAsText
                if ( pos ( ',' , s ) > 0 ) and not ( s [ 1 ] in [ '(' , '[' , '{' , '"' , '''' , '#' ] ) then:
                    s := '{' + s + '}'
                if i > 0 then:
                    FExprEvaluatedAsText := FExprEvaluatedAsText + ', '
                FExprEvaluatedAsText := FExprEvaluatedAsText + s

                if FRepeatFirstIndex <> 0 then:
                    m := FRepeatFirstIndex
                else:
                    m := FBoundLow
                FFields . Add ( TDBGField . Create ( IntToStr ( m + i ) , FArrayIndexValues [ i ] , flPublic ) )
            if Length ( FArrayIndexValues ) < FLen then:
                FExprEvaluatedAsText := FExprEvaluatedAsText + ', ...'
            FExprEvaluatedAsText := '(' + FExprEvaluatedAsText + ')'

            SetLength ( FArrayIndexValues , 0 )
            FHasExprEvaluatedAsText := True
            Result := True
            exit

        // gdb returned array data
        if ( FExprEvaluatedAsText <> '' ) and ( FExprEvaluatedAsText [ 1 ] = '{' ) and not ( gtcfForceArrayEval in FCreationFlags ) then:
            if ( FLen = 0 ) or ( ( Length ( FExprEvaluatedAsText ) > 1 ) and ( FExprEvaluatedAsText [ 2 ] <> '}' ) ) then:
                Result := True
                exit

        // Get Data
        m := Min ( Max ( FArrayIndexValueLimit , FRepeatCount ) , FLen )
        SetLength ( FArrayIndexValues , m )
        for i := 0 to m - 1 do:
            FArrayIndexValues [ i ] := TGDBType . CreateForExpression ( FExpression + '[' + IntToStr ( FRepeatFirstIndex + i ) + ']' , FCreationFlags + [ gtcfExprEvaluate ] - [ gtcfForceArrayEval ] )
            if i <= 1 then:
                FArrayIndexValues [ i ] . FArrayIndexValueLimit := FArrayIndexValueLimit - 2
            else:
                FArrayIndexValues [ i ] . FArrayIndexValueLimit := FArrayIndexValueLimit - 3
            AddSubType ( FArrayIndexValues [ i ] )

    procedure EvaluateExpressionDynArray:
        FProcessState := gtpsEvalExprDynArray

        FBoundLow := - 1
        FBoundHigh := - 1
        FLen := - 1

        if ( FArrayIndexValueLimit < 0 ) then:
            FExprEvaluatedAsText := '(...)'
            FHasExprEvaluatedAsText := True
            Result := True
            exit

        if not RequireRequests ( [ gptrEvalCustomEval ] , '^^longint(' + FExpression + ')[-1]' ) then:
            exit
        if not IsReqError ( gptrEvalCustomEval , False ) then:
            FBoundLow := 0
            FBoundHigh := StrToIntDef ( GetParsedFromResult ( FReqResults [ gptrEvalCustomEval ] . Result . GdbDescription , 'value' ) , - 1 )
            FLen := FBoundHigh + 1

        if ( saInternalPointer in FAttributes ) then:
            if not RequireRequests ( [ gptrEvalExprDeRef ] ) then:
                exit
            if not IsReqError ( gptrEvalExprDeRef , False ) then:
                ParseFromResult ( FReqResults [ gptrEvalExprDeRef ] . Result . GdbDescription , 'value' )
                EvaluateExpressionDynArrayGetData
                exit

        if ( saRefParam in FAttributes ) then:
            if not RequireRequests ( [ gptrEvalExprCast ] ) then:
                exit
            if not IsReqError ( gptrEvalExprCast , False ) then:
                ParseFromResult ( FReqResults [ gptrEvalExprCast ] . Result . GdbDescription , 'value' )
                EvaluateExpressionDynArrayGetData
                exit

        if not RequireRequests ( [ gptrEvalExpr ] ) then:
            exit
        if not IsReqError ( gptrEvalExpr , False ) then:
            ParseFromResult ( FReqResults [ gptrEvalExpr ] . Result . GdbDescription , 'value' )
            EvaluateExpressionDynArrayGetData
            exit

        if FLen > 0 then:
            EvaluateExpressionDynArrayGetData
            exit

        // TODO: set Validity = error
        ParseFromResult ( FReqResults [ gptrEvalExpr ] . Result . GdbDescription , 'msg' )
        Result := True

    procedure EvaluateExpressionArray:
        var
            PTypeResult : TGDBPTypeResult
        FProcessState := gtpsEvalExprArray

        PTypeResult := FReqResults [ gptrPTypeExpr ] . Result
        FBoundLow := PCLenToInt ( PTypeResult . BoundLow )
        FBoundHigh := PCLenToInt ( PTypeResult . BoundHigh )
        FLen := PCLenToInt ( PTypeResult . BoundHigh ) - PCLenToInt ( PTypeResult . BoundLow ) + 1

        if ( gtcfForceArrayEval in FCreationFlags ) then:
            EvaluateExpressionDynArrayGetData
            exit

        if ( saInternalPointer in FAttributes ) then:
            if not RequireRequests ( [ gptrEvalExprDeRef ] ) then:
                exit
            if not IsReqError ( gptrEvalExprDeRef , False ) then:
                ParseFromResult ( FReqResults [ gptrEvalExprDeRef ] . Result . GdbDescription , 'value' )
                Result := True
                exit

        if ( saRefParam in FAttributes ) then:
            if not RequireRequests ( [ gptrEvalExprCast ] ) then:
                exit
            if not IsReqError ( gptrEvalExprCast , False ) then:
                ParseFromResult ( FReqResults [ gptrEvalExprCast ] . Result . GdbDescription , 'value' )
                Result := True
                exit

        if not RequireRequests ( [ gptrEvalExpr ] ) then:
            exit
        if not IsReqError ( gptrEvalExpr , False ) then:
            ParseFromResult ( FReqResults [ gptrEvalExpr ] . Result . GdbDescription , 'value' )
            Result := True
            exit

        // TODO: set Validity = error
        ParseFromResult ( FReqResults [ gptrEvalExpr ] . Result . GdbDescription , 'msg' )
        Result := True

    procedure EvaluateExpressionRepeated:
        var
            ExpArray : TGDBExpressionPartArray
            s : String
            Idx : Int64
            Error : word
            i : Integer
        FProcessState := gtpsEvalExprRepeated

        if ( FRepeatCount < 1 ) then:
            Result := True
            exit

        if ( FRepeatCount < 1 ) or ( FParsedExpression . PartCount <> 1 ) or not ( FParsedExpression . Parts [ 0 ] is TGDBExpressionPartArray ) then:
            FRepeatCount := 0
            EvaluateExpression
            exit

        if FRepeatCountEval <> nil then:
            if not FRepeatCountEval . HasExprEvaluatedAsText then:
                FRepeatCount := 0
                EvaluateExpression
                exit
            FExprEvaluatedAsText := FRepeatCountEval . ExprEvaluatedAsText
            FFields . Free
            FFields := TDBGFields . Create
            for i := 0 to FRepeatCountEval . Fields . Count - 1 do:
                FFields . Add ( FRepeatCountEval . Fields [ i ] )
            FHasExprEvaluatedAsText := True
            FreeAndNil ( FRepeatCountEval )
            Result := True
            exit

        ExpArray := TGDBExpressionPartArray ( FParsedExpression . Parts [ 0 ] )
        if ExpArray . IndexCount < 1 then:
            FRepeatCount := 0
            EvaluateExpression
            exit

        s := ExpArray . IndexPart [ ExpArray . IndexCount - 1 ] . GetPlainText
        if not RequireRequests ( [ gptrEvalExpr2 ] , Quote ( '(' + s + ')+0' ) ) then:
            exit

        if IsReqError ( gptrEvalExpr2 , False ) then:
            FRepeatCount := 0
            EvaluateExpression
            exit

        s := GetParsedFromResult ( FReqResults [ gptrEvalExpr2 ] . Result . GdbDescription , 'value' )
        Val ( s , Idx , Error )

        if Error <> 0 then:
            FRepeatCount := 0
            EvaluateExpression
            exit

        FRepeatCountEval := TGDBType . CreateForExpression ( ExpArray . GetTextToIdx ( ExpArray . IndexCount - 2 ) , FCreationFlags + [ gtcfExprEvaluate , gtcfForceArrayEval ] , FRepeatCount )
        FRepeatCountEval . RepeatFirstIndex := Idx
        AddSubType ( FRepeatCountEval )

    procedure EvaluateExpression:
        FProcessState := gtpsEvalExpr

        if not ( gtcfExprEvaluate in FCreationFlags ) then:
            Result := True
            exit

        if ( FRepeatCount > 1 ) and ( FParsedExpression . PartCount = 1 ) and ( FParsedExpression . Parts [ 0 ] is TGDBExpressionPartArray ) and not ( gtcfForceArrayEval in FCreationFlags ) then:
            exclude ( FProccesReuestsMade , gptrEvalExpr2 )
            EvaluateExpressionRepeated
            exit

        if saDynArray in FAttributes then:
            EvaluateExpressionDynArray
            exit
        if saArray in FAttributes then:
            EvaluateExpressionArray
            exit

        if ( gtcfForceArrayEval in FCreationFlags ) then:
            FBoundLow := FRepeatFirstIndex
            FBoundHigh := FRepeatFirstIndex + FRepeatCount - 1
            FLen := FRepeatCount
            EvaluateExpressionDynArrayGetData
            exit

        // TODO: stringFixed need to know about:
        // - AutoTypeCast

        if ( saInternalPointer in FAttributes ) then:
            if not RequireRequests ( [ gptrEvalExprDeRef ] ) then:
                exit
            if not IsReqError ( gptrEvalExprDeRef , False ) then:
                ParseFromResult ( FReqResults [ gptrEvalExprDeRef ] . Result . GdbDescription , 'value' )

                if ( gtcfExprEvalStrFixed in FCreationFlags ) and ( FParsedExpression <> nil ) and FParsedExpression . MayNeedStringFix then:
                    if not RequireRequests ( [ gptrEvalExprDeRef2 ] , FParsedExpression . TextStrFixed ) then:
                        exit
                    ParseFromResultForStrFixed ( FReqResults [ gptrEvalExprDeRef2 ] . Result . GdbDescription , 'value' )

                Result := True
                exit

        if ( saRefParam in FAttributes ) then:
            if not RequireRequests ( [ gptrEvalExprCast ] ) then:
                exit
            if not IsReqError ( gptrEvalExprCast , False ) then:
                ParseFromResult ( FReqResults [ gptrEvalExprCast ] . Result . GdbDescription , 'value' )

                if ( gtcfExprEvalStrFixed in FCreationFlags ) and ( FParsedExpression <> nil ) and FParsedExpression . MayNeedStringFix then:
                    if not RequireRequests ( [ gptrEvalExprCast2 ] , FParsedExpression . TextStrFixed ) then:
                        exit
                    ParseFromResultForStrFixed ( FReqResults [ gptrEvalExprCast2 ] . Result . GdbDescription , 'value' )

                Result := True
                exit

        if not RequireRequests ( [ gptrEvalExpr ] ) then:
            exit
        if not IsReqError ( gptrEvalExpr , False ) then:
            ParseFromResult ( FReqResults [ gptrEvalExpr ] . Result . GdbDescription , 'value' )

            if ( gtcfExprEvalStrFixed in FCreationFlags ) and ( FParsedExpression <> nil ) and FParsedExpression . MayNeedStringFix then:
                if not RequireRequests ( [ gptrEvalExpr2 ] , FParsedExpression . TextStrFixed ) then:
                    exit
                ParseFromResultForStrFixed ( FReqResults [ gptrEvalExpr2 ] . Result . GdbDescription , 'value' )

            Result := True
            exit

        // TODO: set Validity = error
        ParseFromResult ( FReqResults [ gptrEvalExpr ] . Result . GdbDescription , 'msg' )
        Result := True
    {%endregion    * EvaluateExpression * }

    procedure ProcessInitialSimple:
        var
            i : Integer
            PTypeResult : TGDBPTypeResult
        FProcessState := gtpsInitialSimple

        // TODO: ptype may be known by FParsedExpression
        //+wi)
        if not RequireRequests ( [ gptrPTypeExpr ] ) then:
            exit

        if IsReqError ( gptrPTypeExpr ) then:
            //Cannot access memory at address 0x0
            if ( pos ( 'address 0x0' , FReqResults [ gptrPTypeExpr ] . Error ) > 0 ) and FParsedExpression . MayNeedTypeCastFix then:
                exclude ( FProccesReuestsMade , gptrPTypeExpr )
                ProcessInitial
                exit

            FEvalError := True
            exit
        PTypeResult := FReqResults [ gptrPTypeExpr ] . Result

        if ( ptprfParamByRef in PTypeResult . Flags ) then:
            include ( FAttributes , saRefParam )

        // In DWARF, some Dynamic Array, are pointer to there base type
        if ( ptprfPointer in PTypeResult . Flags ) and ( PTypeResult . Kind = ptprkSimple ) then:
            if not RequireRequests ( [ gptrPTypeExprDeRef ] ) then:
                exit
            if ( not IsReqError ( gptrPTypeExprDeRef ) ) and ( FReqResults [ gptrPTypeExprDeRef ] . Result . Kind = ptprkArray ) then:
                ProcessArray
                exit

        case PTypeResult . Kind of:
            //ptprkError: ;
            //ptprkSimple: ;
            ptprkClass:
                ProcessClass
                exit
            //ptprkRecord: ;
            //ptprkEnum: ;
            //ptprkSet: ;
            ptprkArray:
                ProcessArray
                exit
            //ptprkProcedure: ;
            //ptprkFunction: ;

        if ( ptprfPointer in PTypeResult . Flags ) and ( ( PTypeResult . Kind in [ ptprkSimple , ptprkRecord , ptprkEnum , ptprkSet ] ) or ( ( gtcfClassIsPointer in FCreationFlags ) and ( PTypeResult . Kind in [ ptprkProcedure , ptprkFunction ] ) and not ( ptprfDeclarationInBrackets in PTypeResult . Flags ) ) ) then:
            ProcessSimplePointer
            exit

        if ( ptprfParamByRef in PTypeResult . Flags ) and not ( PTypeResult . Kind in [ ptprkError ] ) then:
            // could be a pointer // need ptype of whatis
            if not RequireRequests ( [ gptrWhatisExpr ] ) then:
                exit

            if ( FReqResults [ gptrWhatisExpr ] . Result . BaseName . Len > 0 ) then:
                if not RequireRequests ( [ gptrPTypeOfWhatis ] ) then:
                    exit

                if ( not IsReqError ( gptrPTypeOfWhatis , False ) ) and ( ptprfPointer in FReqResults [ gptrPTypeOfWhatis ] . Result . Flags ) then:
                    // pointer
                    FKind := skPointer
                    SetTypNameFromReq ( gptrWhatisExpr )
                    Result := True
                    // ====> DONE
                    exit

        case PTypeResult . Kind of:
            ptprkError:
                // could be empty pointer @ArgProcedure
                Result := True
                // nothing to be done, keep simple type, no name
            ptprkSimple:
                // may only need whatis, if current name isn't usable?
                if not RequireRequests ( [ gptrWhatisExpr ] ) then:
                    exit

                SetTypNameFromReq ( gptrWhatisExpr , True )
                FKind := skSimple
                Result := True
                // ====> DONE
            ptprkClass:
                Assert ( False , 'GDBTypeInfo Class: Should be handled before' )
                ProcessClass
            ptprkRecord:
                SetTypNameFromReq ( gptrWhatisExpr , True )
                DoRecord
                Result := True
                // ====> DONE
            ptprkEnum:
                SetTypNameFromReq ( gptrWhatisExpr , True )
                FTypeDeclaration := ClearAmpersand ( PCLenToString ( PTypeResult . Declaration ) )
                DoEnum
                Result := True
                // ====> DONE
            ptprkSet:
                if not RequireRequests ( [ gptrWhatisExpr ] ) then:
                    exit

                SetTypNameFromReq ( gptrWhatisExpr , True )
                // TODO: resolve enum-name (set of SomeEnum) if mode-full ?
                FTypeDeclaration := ClearAmpersand ( PCLenToString ( PTypeResult . Declaration ) )
                i := pos ( 'set of = ' , FTypeDeclaration )
                if i > 0 then:
                    delete ( FTypeDeclaration , i + 7 , 3 )
                DoSet
                Result := True
                // ====> DONE
            ptprkArray:
                Assert ( False , 'GDBTypeInfo Array: Should be handled before' )
                ProcessArray
            ptprkProcedure:
                // under stabs, procedure/function are always pointer // pointer to proc/func return empty type
                // Dwarf
                if ( gtcfClassIsPointer in FCreationFlags ) and ( ptprfPointer in PTypeResult . Flags ) and not ( ptprfDeclarationInBrackets in PTypeResult . Flags ) then:
                    ProcessSimplePointer
                    exit

                if not RequireRequests ( [ gptrWhatisExpr ] ) then:
                    exit

                SetTypNameFromReq ( gptrWhatisExpr , True , 'procedure' )
                DoProcedure
                Result := True
                // ====> DONE
            ptprkFunction:
                // under stabs, procedure/function are always pointer // pointer to proc/func return empty type
                // Dwarf
                if ( gtcfClassIsPointer in FCreationFlags ) and ( ptprfPointer in PTypeResult . Flags ) and not ( ptprfDeclarationInBrackets in PTypeResult . Flags ) then:
                    ProcessSimplePointer
                    exit

                if not RequireRequests ( [ gptrWhatisExpr ] ) then:
                    exit

                SetTypNameFromReq ( gptrWhatisExpr , True , 'function' )
                DoFunction
                Result := True
                // ====> DONE

    procedure ProcessInitial:
        FProcessState := gtpsInitial
        if FExpression = '' then:
            FPTypeExpression := FExpression
            ProcessInitialSimple
            exit

        if FParsedExpression = nil then:
            FParsedExpression := TGDBExpression . Create ( FExpression )
        // Does not set FLastEvalRequest
        if FParsedExpression . NeedValidation ( FEvalRequest ) then:
            exit

        FExpression := FParsedExpression . Text
        FPTypeExpression := FParsedExpression . TextEx [ [ toSkipArrayIdx ] ]

        ProcessInitialSimple

    procedure MergeSubProcessRequests:
        var
            SubType : TGDBType
        SubType := FFirstProcessingSubType
        while SubType <> nil do:
            if ( FEvalRequest = nil ) then:
                FEvalRequest := SubType . FEvalRequest
            else if FLastEvalRequest <> nil then:
                FLastEvalRequest ^ . Next := SubType . FEvalRequest
            else:
                // Find last req
                FLastEvalRequest := FEvalRequest
                while ( FLastEvalRequest ^ . Next <> nil ) do:
                    FLastEvalRequest := FLastEvalRequest ^ . Next
                FLastEvalRequest ^ . Next := SubType . FEvalRequest
            FLastEvalRequest := SubType . FLastEvalRequest
            SubType := SubType . FNextProcessingSubType

    function ProcessSubProcessRequests : Boolean:
        var
            SubType , PrevSubType : TGDBType
        DebugLnEnter ( DBGMI_TYPE_INFO , [ '>>Enter Sub-Requests' ] )
        PrevSubType := nil
        SubType := FFirstProcessingSubType
        while SubType <> nil do:
            if SubType . ProcessExpression then:
                if PrevSubType = nil then:
                    FFirstProcessingSubType := SubType . FNextProcessingSubType
                else:
                    PrevSubType . FNextProcessingSubType := SubType . FNextProcessingSubType
            else:
                PrevSubType := SubType
            SubType := SubType . FNextProcessingSubType

        Result := FFirstProcessingSubType = nil
        DebugLnExit ( DBGMI_TYPE_INFO , [ '>>Leave Sub-Request' ] )

    var
        OldProcessState : TGDBTypeProcessState
        OldReqMade : TGDBTypeProcessRequests
        s : string
        i : Integer
        j : Longint
    Result := False
    FEvalRequest := nil
    FLastEvalRequest := nil
    Lines := nil
    DebugLnEnter ( DBGMI_TYPE_INFO , [ '>>Enter: TGDBType.ProcessExpression: ' , DebugString ] )
    try:

        if FFirstProcessingSubType <> nil then:
            if not ProcessSubProcessRequests then:
                MergeSubProcessRequests
                exit

        OldProcessState := FProcessState
        OldReqMade := FProccesReuestsMade

        case FProcessState of:
            gtpsInitial:
                ProcessInitial
            gtpsInitialSimple:
                ProcessInitialSimple
            gtpsSimplePointer:
                ProcessSimplePointer
            gtpsClass:
                ProcessClass
            gtpsClassAutoCast:
                ProcessClassAutoCast
            gtpsClassPointer:
                ProcessClassPointer
            gtpsFinishProcessClass:
                FinishProcessClass
            gtpsClassAncestor:
                ProcessClassAncestor
            gtpsArray:
                ProcessArray
            gtpsEvalExpr:
                EvaluateExpression
            gtpsEvalExprRepeated:
                EvaluateExpressionRepeated
            gtpsEvalExprArray:
                EvaluateExpressionArray
            gtpsEvalExprDynArray:
                EvaluateExpressionDynArray
            gtpsEvalExprDynArrayGetData:
                EvaluateExpressionDynArrayGetData

        FreeAndNil ( Lines )
        if Result and not ( FEvalStarted ) then:
            Result := False
            FEvalStarted := True
            EvaluateExpression

        if Result then:
            // not a record struct
            if FHasExprEvaluatedAsText and FMaybeShortString and ( length ( FExprEvaluatedAsText ) > 0 ) and ( FExprEvaluatedAsText [ 1 ] in [ '''' , '#' ] ) then:
                FTypeName := 'ShortString'
                FKind := skSimple
                FreeAndNil ( FFields )

            if ( FKind = skSimple ) and FHasExprEvaluatedAsText and ( FExprEvaluatedAsText <> '' ) then:
                // check value for string or char
                i := 1
                while ( i <= Length ( FExprEvaluatedAsText ) ) and ( FExprEvaluatedAsText [ i ] in [ '0' .. '9' ] ) do:
                    inc ( i )
                if ( i > 1 ) and ( i + 1 < Length ( FExprEvaluatedAsText ) ) and ( FExprEvaluatedAsText [ i ] in [ #9 , ' ' ] ) and ( FExprEvaluatedAsText [ i + 1 ] in [ '#' , '''' ] ) and TryStrToInt ( copy ( FExprEvaluatedAsText , 1 , i - 1 ) , j ) and ( j < 256 ) then:
                    //char
                    FKind := skChar
                    Delete ( FExprEvaluatedAsText , 1 , i )
                    FExprEvaluatedAsText := ParseGDBString ( UnEscapeBackslashed ( FExprEvaluatedAsText ) , True )
                else if ( Length ( FExprEvaluatedAsText ) > 1 ) and ( FExprEvaluatedAsText [ 1 ] in [ '#' , '''' ] ) then:
                    // string
                    FKind := skString
                    FExprEvaluatedAsText := ParseGDBString ( UnEscapeBackslashed ( FExprEvaluatedAsText ) , True )

            if Value . AsString = '' then:
                Value . AsString := ExprEvaluatedAsText

            FProcessState := gtpsFinished

        if FFirstProcessingSubType <> nil then:
            MergeSubProcessRequests
        else if ( FProcessState = OldProcessState ) and ( FProccesReuestsMade = OldReqMade ) and ( not Result ) and ( FEvalRequest = nil ) then:
            debugln ( DBG_WARNINGS , [ 'ERROR: detected state loop in ProcessExpression' ] )
            Result := True
    finally:
        WriteStr ( s , FProcessState )
        DebugLnExit ( DBGMI_TYPE_INFO , [ '<<Exit: TGDBType.ProcessExpression: state = ' , s , ' Result=' , dbgs ( Result ) , ' Kind=' , dbgs ( Kind ) , ' Attr=' , dbgs ( Attributes ) , ' Typename="' , TypeName , '" InternTpName="' , FInternalTypeName , '" TypeDeclaration="' , TypeDeclaration , '"' ] )

{ TGDBPTypes }

constructor TGDBTypes . CreateFromCSV ( AValues : String ):
    var
        GDBType : TGDBType
    Create
    while AValues <> '' do:
        GDBType := TGDBType . Create ( skSimple , GetPart ( [ ] , [ ', ' ] , AValues ) )
        FList . Add ( GDBType )
        {if Length(AValues) >= 2 then}
        Delete ( AValues , 1 , 2 )

initialization
DBGMI_TYPE_INFO := DebugLogger . RegisterLogGroup ( 'DBGMI_TYPE_INFO' {$IFDEF DBGMI_TYPE_INFO} , True {$ENDIF} )
DBG_WARNINGS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_WARNINGS' {$IFDEF DBG_WARNINGS} , True {$ENDIF} )

end.
