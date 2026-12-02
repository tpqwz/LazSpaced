{
 **********************************************************************
  This file is part of LazUtils.
  It is based on the xpath unit of the Free Component Library.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

  Implementation of the XML Path Language (XPath) for Free Pascal
  Copyright (c) 2000 - 2003 by
    Areca Systems GmbH / Sebastian Guenther, sg@freepascal.org

}

{$mode objfpc}
{$H+}

unit Laz2_XPath

interface

uses Math , SysUtils , Classes , LazUtilsStrConsts , Laz2_DOM , Laz2_XMLUtils

type
    TXPathContext = class
    TXPathEnvironment = class
    TXPathVariable = class

    { XPath lexical scanner }

    // [28] - [38]
    // NCName:*
    // $QName
    // "("
    // ")"
    // "*"
    // "+"
    // ","
    // "-"
    // "."
    // ".."
    // "/"
    // "//"
    // "::"
    // "<"
    // "<="
    // "="
    // "!="
    // ">"
    // ">="
    // "@"
    // "["
    // "]"
    // "|"
    TXPathToken = ( tkInvalid , tkEndOfStream , tkIdentifier , tkNSNameTest , tkString , tkNumber , tkVariable , tkLeftBracket , tkRightBracket , tkAsterisk , tkPlus , tkComma , tkMinus , tkDot , tkDotDot , tkSlash , tkSlashSlash , tkColonColon , tkLess , tkLessEqual , tkEqual , tkNotEqual , tkGreater , tkGreaterEqual , tkAt , tkLeftSquareBracket , tkRightSquareBracket , tkPipe )

    // axis names
    // node tests
    // operators
    // standard functions
    TXPathKeyword = ( xkNone , xkAncestor , xkAncestorOrSelf , xkAttribute , xkChild , xkDescendant , xkDescendantOrSelf , xkFollowing , xkFollowingSibling , xkNamespace , xkParent , xkPreceding , xkPrecedingSibling , xkSelf , xkComment , xkText , xkProcessingInstruction , xkNode , xkAnd , xkOr , xkDiv , xkMod , xkLast , xkPosition , xkCount , xkId , xkLocalName , xkNamespaceUri , xkName , xkString , xkConcat , xkStartsWith , xkContains , xkSubstringBefore , xkSubstringAfter , xkSubstring , xkStringLength , xkNormalizeSpace , xkTranslate , xkBoolean , xkNot , xkTrue , xkFalse , xkLang , xkNumber , xkSum , xkFloor , xkCeiling , xkRound )

    { XPath expression parse tree }

    TXPathExprNode = class:
        protected
        function EvalPredicate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : Boolean
        public
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; virtual; abstract;

    TXPathNodeArray = array of TXPathExprNode

    TXPathConstantNode = class ( TXPathExprNode ):
        private
        FValue : TXPathVariable
        public
        constructor Create ( AValue : TXPathVariable )
        destructor Destroy; override;
        function Evaluate ( {%H-} AContext : TXPathContext ; {%H-} AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    TXPathVariableNode = class ( TXPathExprNode ):
        private
        FName : DOMString
        public
        constructor Create ( const AName : DOMString )
        function Evaluate ( {%H-} AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    TXPathFunctionNode = class ( TXPathExprNode ):
        private
        FName : DOMString
        FArgs : TXPathNodeArray
        public
        constructor Create ( const AName : DOMString ; const Args : TXPathNodeArray )
        destructor Destroy; override;
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    TXPathNegationNode = class ( TXPathExprNode ):
        private
        FOperand : TXPathExprNode
        public
        constructor Create ( AOperand : TXPathExprNode )
        destructor Destroy; override;
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    // common ancestor for binary operations

    TXPathBinaryNode = class ( TXPathExprNode ):
        protected
        FOperand1 , FOperand2 : TXPathExprNode
        public
        destructor Destroy; override;

    // Node for (binary) mathematical operation

    TXPathMathOp = ( opAdd , opSubtract , opMultiply , opDivide , opMod )

    TXPathMathOpNode = class ( TXPathBinaryNode ):
        private
        FOperator : TXPathMathOp
        public
        constructor Create ( AOperator : TXPathMathOp ; AOperand1 , AOperand2 : TXPathExprNode )
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    // Node for comparison operations

    TXPathCompareOp = ( opEqual , opNotEqual , opLess , opLessEqual , opGreater , opGreaterEqual )

    TXPathCompareNode = class ( TXPathBinaryNode ):
        private
        FOperator : TXPathCompareOp
        public
        constructor Create ( AOperator : TXPathCompareOp ; AOperand1 , AOperand2 : TXPathExprNode )
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    // Node for boolean operations (and, or)

    TXPathBooleanOp = ( opOr , opAnd )

    TXPathBooleanOpNode = class ( TXPathBinaryNode ):
        private
        FOperator : TXPathBooleanOp
        public
        constructor Create ( AOperator : TXPathBooleanOp ; AOperand1 , AOperand2 : TXPathExprNode )
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    // Node for unions (see [18])

    TXPathUnionNode = class ( TXPathBinaryNode ):
        public
        constructor Create ( AOperand1 , AOperand2 : TXPathExprNode )
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    TNodeSet = TFPList

    // Filter node (for [20])

    TXPathFilterNode = class ( TXPathExprNode ):
        private
        FLeft : TXPathExprNode
        FPredicates : TXPathNodeArray
        procedure ApplyPredicates ( Nodes : TNodeSet ; AEnvironment : TXPathEnvironment )
        public
        constructor Create ( AExpr : TXPathExprNode )
        destructor Destroy; override;
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    // Node for location paths

    TAxis = ( axisInvalid , axisAncestor , axisAncestorOrSelf , axisAttribute , axisChild , axisDescendant , axisDescendantOrSelf , axisFollowing , axisFollowingSibling , axisNamespace , axisParent , axisPreceding , axisPrecedingSibling , axisSelf , axisRoot )

    TNodeTestType = ( ntAnyPrincipal , ntName , ntTextNode , ntCommentNode , ntPINode , ntAnyNode )

    TStep = class ( TXPathFilterNode ):
        private
        procedure SelectNodes ( ANode : TDOMNode ; out ResultNodes : TNodeSet )
        public
        Axis : TAxis
        NodeTestType : TNodeTestType
        NodeTestString : DOMString
        NSTestString : DOMString
        constructor Create ( aAxis : TAxis ; aTest : TNodeTestType )
        function Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable; override;

    { Exceptions }

    EXPathEvaluationError = class ( Exception )

procedure EvaluationError ( const Msg : String )
procedure EvaluationError ( const Msg : String ; const Args : array of const )

type

    { XPath variables and results classes }

    TXPathVariable = class:
        protected
        FRefCount : Integer
        procedure Error ( const Msg : String ; const Args : array of const )
        public
        class function TypeName : String; virtual; abstract;
        procedure Release
        function AsNodeSet : TNodeSet; virtual;
        function AsBoolean : Boolean; virtual; abstract;
        function AsNumber : Extended; virtual; abstract;
        function AsText : DOMString; virtual; abstract;

    TXPathNodeSetVariable = class ( TXPathVariable ):
        private
        FValue : TNodeSet
        public
        constructor Create ( AValue : TNodeSet )
        destructor Destroy; override;
        class function TypeName : String; override;
        function AsNodeSet : TNodeSet; override;
        function AsText : DOMString; override;
        function AsBoolean : Boolean; override;
        function AsNumber : Extended; override;
        property Value : TNodeSet read FValue

    TXPathBooleanVariable = class ( TXPathVariable ):
        private
        FValue : Boolean
        public
        constructor Create ( AValue : Boolean )
        class function TypeName : String; override;
        function AsBoolean : Boolean; override;
        function AsNumber : Extended; override;
        function AsText : DOMString; override;
        property Value : Boolean read FValue

    TXPathNumberVariable = class ( TXPathVariable ):
        private
        FValue : Extended
        public
        constructor Create ( AValue : Extended )
        class function TypeName : String; override;
        function AsBoolean : Boolean; override;
        function AsNumber : Extended; override;
        function AsText : DOMString; override;
        property Value : Extended read FValue

    TXPathStringVariable = class ( TXPathVariable ):
        private
        FValue : DOMString
        public
        constructor Create ( const AValue : DOMString )
        class function TypeName : String; override;
        function AsBoolean : Boolean; override;
        function AsNumber : Extended; override;
        function AsText : DOMString; override;
        property Value : DOMString read FValue

    TXPathNSResolver = class:
        protected
        FNode : TDOMNode
        public
        constructor Create ( aNode : TDOMNode )
        function LookupNamespaceURI ( const aPrefix : DOMString ) : DOMString; virtual;

    { XPath lexical scanner }

    TXPathScanner = class:
        private
        FExpressionString , FCurData : DOMPChar
        FCurToken : TXPathToken
        FCurTokenString : DOMString
        FTokenStart : DOMPChar
        FTokenLength : Integer
        FPrefixLength : Integer
        FTokenId : TXPathKeyword
        FResolver : TXPathNSResolver
        procedure Error ( const Msg : String )
        procedure ParsePredicates ( var Dest : TXPathNodeArray )
        function ParseStep : TStep
        // [4]
        function ParseNodeTest ( axis : TAxis ) : TStep
        // [7]
        function ParsePrimaryExpr : TXPathExprNode
        // [15]
        function ParseFunctionCall : TXPathExprNode
        // [16]
        function ParseUnionExpr : TXPathExprNode
        // [18]
        function ParsePathExpr : TXPathExprNode
        // [19]
        function ParseFilterExpr : TXPathExprNode
        // [20]
        function ParseOrExpr : TXPathExprNode
        // [21]
        function ParseAndExpr : TXPathExprNode
        // [22]
        function ParseEqualityExpr : TXPathExprNode
        // [23]
        function ParseRelationalExpr : TXPathExprNode
        // [24]
        function ParseAdditiveExpr : TXPathExprNode
        // [25]
        function ParseMultiplicativeExpr : TXPathExprNode
        // [26]
        function ParseUnaryExpr : TXPathExprNode
        // [27]
        function GetToken : TXPathToken
        function ScanQName : Boolean
        public
        constructor Create ( const AExpressionString : DOMString )
        function NextToken : TXPathToken
        function PeekToken : TXPathToken
        function SkipToken ( tok : TXPathToken ) : Boolean
        property CurToken : TXPathToken read FCurToken
        property CurTokenString : DOMString read FCurTokenString

    { XPath context }

    TXPathContext = class:
        public
        ContextNode : TDOMNode
        ContextPosition : Integer
        ContextSize : Integer

        constructor Create ( AContextNode : TDOMNode ; AContextPosition , AContextSize : Integer )

    { XPath environments (not defined in XPath standard: an environment contains
    the variables and functions, which are part of the context in the official
    standard). }

    TXPathVarList = TFPList

    TXPathFunction = function ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable of object

    TXPathEnvironment = class:
        private
        FFunctions : TFPList
        FVariables : TFPList
        function GetFunctionCount : Integer
        function GetVariableCount : Integer
        function GetFunction ( Index : Integer ) : TXPathFunction
        function GetFunction ( const AName : String ) : TXPathFunction
        function GetVariable ( Index : Integer ) : TXPathVariable
        function GetVariable ( const AName : String ) : TXPathVariable
        protected
        // XPath Core Function Library:
        function xpLast ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpPosition ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpCount ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpId ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpLocalName ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpNamespaceURI ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpName ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpString ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpConcat ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpStartsWith ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpContains ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpSubstringBefore ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpSubstringAfter ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpSubstring ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpStringLength ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpNormalizeSpace ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpTranslate ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpBoolean ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpNot ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpTrue ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpFalse ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpLang ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpNumber ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpSum ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpFloor ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpCeiling ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        function xpRound ( {%H-} Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable
        public
        constructor Create
        destructor Destroy; override;
        function GetFunctionIndex ( const AName : String ) : Integer
        function GetVariableIndex ( const AName : String ) : Integer
        procedure AddFunction ( const AName : String ; AFunction : TXPathFunction )
        procedure AddVariable ( const AName : String ; AVariable : TXPathVariable )
        procedure RemoveFunction ( Index : Integer )
        procedure RemoveFunction ( const AName : String )
        procedure RemoveVariable ( Index : Integer )
        procedure RemoveVariable ( const AName : String )
        property FunctionCount : Integer read GetFunctionCount
        property VariableCount : Integer read GetVariableCount
        property Functions [ Index : Integer ] : TXPathFunction read GetFunction
        property FunctionsByName [ const AName : String ] : TXPathFunction read GetFunction
        property Variables [ Index : Integer ] : TXPathVariable read GetVariable
        property VariablesByName [ const AName : String ] : TXPathVariable read GetVariable

    { XPath expressions }

    TXPathExpression = class:
        private
        FRootNode : TXPathExprNode
        public
        { CompleteExpresion specifies wether the parser should check for gargabe
      after the recognised part. True => Throw exception if there is garbage }
        constructor Create ( AScanner : TXPathScanner ; CompleteExpression : Boolean ; AResolver : TXPathNSResolver = nil )
        destructor Destroy; override;
        function Evaluate ( AContextNode : TDOMNode ) : TXPathVariable
        function Evaluate ( AContextNode : TDOMNode ; AEnvironment : TXPathEnvironment ) : TXPathVariable

function EvaluateXPathExpression ( const AExpressionString : DOMString ; AContextNode : TDOMNode ; AResolver : TXPathNSResolver = nil ) : TXPathVariable

// ===================================================================
// ===================================================================

implementation

const
    XPathKeywords : array [ TXPathKeyword ] of DOMPChar = ( '' , #08'ancestor' , #16'ancestor-or-self' , #09'attribute' , #05'child' , #10'descendant' , #18'descendant-or-self' , #09'following' , #17'following-sibling' , #09'namespace' , #06'parent' , #09'preceding' , #17'preceding-sibling' , #04'self' , #07'comment' , #04'text' , #22'processing-instruction' , #04'node' , #03'and' , #02'or' , #03'div' , #03'mod' , #04'last' , #08'position' , #05'count' , #02'id' , #10'local-name' , #13'namespace-uri' , #04'name' , #06'string' , #06'concat' , #11'starts-with' , #08'contains' , #16'substring-before' , #15'substring-after' , #09'substring' , #13'string-length' , #15'normalize-space' , #09'translate' , #07'boolean' , #03'not' , #04'true' , #05'false' , #04'lang' , #06'number' , #03'sum' , #05'floor' , #07'ceiling' , #05'round' )

    { The following code is not very maintainable because it was hand-ported from
  C code generated by gperf. Unless a tool like gperf is ported or modified to
  generate Pascal, modifying it will be painful.
  The good side is that one shouldn't ever need to modify it. }

    MaxHash = 55

    KeywordIndex : array [ 0 .. MaxHash - 1 ] of TXPathKeyword = ( xkNone , xkNone , xkId , xkNone , xkNone , xkNone , xkString , xkSum , xkParent , xkSubstring , xkNone , xkComment , xkName , xkStringLength , xkNumber , xkSubstringAfter , xkSubstringBefore , xkNamespace , xkFloor , xkNormalizeSpace , xkSelf , xkNamespaceUri , xkPreceding , xkOr , xkPosition , xkText , xkProcessingInstruction , xkConcat , xkLast , xkContains , xkPrecedingSibling , xkAncestor , xkFalse , xkLocalName , xkCount , xkLang , xkFollowing , xkDescendant , xkNode , xkAncestorOrSelf , xkBoolean , xkNot , xkStartsWith , xkAnd , xkFollowingSibling , xkDescendantOrSelf , xkChild , xkTrue , xkCeiling , xkMod , xkDiv , xkRound , xkNone , xkAttribute , xkTranslate )

    AssoValues : array [ 97 .. 122 ] of Byte = ( 10 , 31 , 0 , 13 , 30 , 11 , 55 , 55 , 0 , 41 , 55 , 10 , 16 , 4 , 21 , 2 , 55 , 17 , 0 , 14 , 34 , 29 , 34 , 55 , 7 , 55 )

function LookupXPathKeyword ( p : DOMPChar ; Len : Integer ) : TXPathKeyword:
    var
        hash : Integer
        p1 : DOMPChar
    result := xkNone
    hash := Len
    if Len >= 1 then:
        if ( p ^ >= 'a' ) and ( p ^ <= 'y' ) then:
            Inc ( hash , AssoValues [ ord ( p ^ ) ] )
        else:
            Exit
        if Len > 2 then:
            if ( p [ 2 ] >= 'a' ) and ( p [ 2 ] <= 'y' ) then:
                Inc ( hash , AssoValues [ ord ( p [ 2 ] ) + 1 ] )
            else:
                Exit
    if ( hash >= 0 ) and ( hash <= MaxHash ) then:
        p1 := XPathKeywords [ KeywordIndex [ hash ] ]
        if ( ord ( p1 ^ ) = Len ) and CompareMem ( p , p1 + 1 , Len * sizeof ( DOMChar ) ) then:
            Result := KeywordIndex [ hash ]

const
    AxisNameKeywords = [ xkAncestor .. xkSelf ]
    AxisNameMap : array [ xkAncestor .. xkSelf ] of TAxis = ( axisAncestor , axisAncestorOrSelf , axisAttribute , axisChild , axisDescendant , axisDescendantOrSelf , axisFollowing , axisFollowingSibling , axisNamespace , axisParent , axisPreceding , axisPrecedingSibling , axisSelf )
    NodeTestKeywords = [ xkComment .. xkNode ]
    NodeTestMap : array [ xkComment .. xkNode ] of TNodeTestType = ( ntCommentNode , ntTextNode , ntPINode , ntAnyNode )

    { Helper functions }

function NodeToText ( Node : TDOMNode ) : DOMString:
    var
        Child : TDOMNode
    case Node . NodeType of:
        {, ELEMENT_NODE}
        DOCUMENT_NODE , DOCUMENT_FRAGMENT_NODE:
            SetLength ( Result {%H-} , 0 )
            Child := Node . FirstChild
            while Assigned ( Child ) do:
                if Result <> '' then:
                    Result := Result + LineEnding
                Result := Result + NodeToText ( Child )
                Child := Child . NextSibling
        ELEMENT_NODE:
            Result := Node . TextContent
        ATTRIBUTE_NODE , PROCESSING_INSTRUCTION_NODE , COMMENT_NODE , TEXT_NODE , CDATA_SECTION_NODE , ENTITY_REFERENCE_NODE:
            Result := Node . NodeValue
        else:
            Result := ''
    // !!!: What to do with 'namespace nodes'?

function StrToNumber ( const s : DOMString ) : Extended:
    var
        Code : Integer
    Val ( s , Result , Code )
    {$push}
    {$r-,q-}
    if Code <> 0 then:
        Result := NaN
    {$pop}

function GetNodeLanguage ( aNode : TDOMNode ) : DOMString:
    var
        Attr : TDomAttr
    Result := ''
    if aNode = nil then:
        Exit
    case aNode . NodeType of:
        ELEMENT_NODE:
            Attr := TDomElement ( aNode ) . GetAttributeNode ( 'xml:lang' )
            if Assigned ( Attr ) then:
                Result := Attr . Value
            else:
                Result := GetNodeLanguage ( aNode . ParentNode )
        TEXT_NODE , CDATA_SECTION_NODE , ENTITY_REFERENCE_NODE , PROCESSING_INSTRUCTION_NODE , COMMENT_NODE:
            Result := GetNodeLanguage ( aNode . ParentNode )
        ATTRIBUTE_NODE:
            Result := GetNodeLanguage ( TDOMAttr ( aNode ) . OwnerElement )

procedure AddNodes ( var Dst : TXPathNodeArray ; const {%H-} Src : array of TXPathExprNode ; var Count : Integer ):
    var
        L : Integer
    if Count > 0 then:
        L := Length ( Dst )
        SetLength ( Dst , L + Count )
        Move ( Src [ 0 ] , Dst [ L ] , Count * sizeof ( TObject ) )
        Count := 0

{ XPath parse tree classes }

function TXPathExprNode . EvalPredicate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : Boolean:
    var
        resvar : TXPathVariable
    resvar := Evaluate ( AContext , AEnvironment )
    try:
        if resvar . InheritsFrom ( TXPathNumberVariable ) then:
            Result := resvar . AsNumber = AContext . ContextPosition
        // TODO: trunc/round?
        else:
            Result := resvar . AsBoolean
    finally:
        resvar . Release

constructor TXPathConstantNode . Create ( AValue : TXPathVariable ):
    inherited Create
    FValue := AValue

destructor TXPathConstantNode . Destroy:
    FValue . Release
    inherited Destroy

function TXPathConstantNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    Result := FValue
    Inc ( Result . FRefCount )

constructor TXPathVariableNode . Create ( const AName : DOMString ):
    inherited Create
    FName := AName

function TXPathVariableNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    Result := AEnvironment . VariablesByName [ FName ]
    if not Assigned ( Result ) then:
        EvaluationError ( lrsEvalUnknownVariable , [ FName ] )

constructor TXPathFunctionNode . Create ( const AName : DOMString ; const Args : TXPathNodeArray ):
    inherited Create
    FName := AName
    FArgs := Args

destructor TXPathFunctionNode . Destroy:
    var
        i : Integer
    for i := Low ( FArgs ) to High ( FArgs ) do:
        FArgs [ i ] . Free
    inherited Destroy

function TXPathFunctionNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        Fn : TXPathFunction
        Args : TXPathVarList
        i : Integer
    Fn := AEnvironment . FunctionsByName [ FName ]
    if not Assigned ( Fn ) then:
        EvaluationError ( lrsEvalUnknownFunction , [ FName ] )

    Args := TXPathVarList . Create
    try:
        for i := Low ( FArgs ) to High ( FArgs ) do:
            Args . Add ( FArgs [ i ] . Evaluate ( AContext , AEnvironment ) )
        Result := Fn ( AContext , Args )
        for i := Low ( FArgs ) to High ( FArgs ) do:
            TXPathVariable ( Args [ i ] ) . Release
    finally:
        Args . Free

constructor TXPathNegationNode . Create ( AOperand : TXPathExprNode ):
    inherited Create
    FOperand := AOperand

destructor TXPathNegationNode . Destroy:
    FOperand . Free
    inherited Destroy

function TXPathNegationNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        OpResult : TXPathVariable
    OpResult := FOperand . Evaluate ( AContext , AEnvironment )
    try:
        Result := TXPathNumberVariable . Create ( - OpResult . AsNumber )
    finally:
        OpResult . Release

destructor TXPathBinaryNode . Destroy:
    FOperand1 . Free
    FOperand2 . Free
    inherited Destroy

constructor TXPathMathOpNode . Create ( AOperator : TXPathMathOp ; AOperand1 , AOperand2 : TXPathExprNode ):
    inherited Create
    FOperator := AOperator
    FOperand1 := AOperand1
    FOperand2 := AOperand2

function TXPathMathOpNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        Op1Result , Op2Result : TXPathVariable
        Op1 , Op2 , NumberResult : Extended
    Op1Result := FOperand1 . Evaluate ( AContext , AEnvironment )
    try:
        Op2Result := FOperand2 . Evaluate ( AContext , AEnvironment )
        try:
            Op1 := Op1Result . AsNumber
            Op2 := Op2Result . AsNumber
            case FOperator of:
                opAdd:
                    NumberResult := Op1 + Op2
                opSubtract:
                    NumberResult := Op1 - Op2
                opMultiply:
                    NumberResult := Op1 * Op2
                opDivide:
                    NumberResult := Op1 / Op2
                opMod:
                    if IsNan ( Op1 ) or IsNan ( Op2 ) then:
                        {$push}
                        {$r-,q-}
                        NumberResult := NaN
                    {$pop}
                    else:
                        NumberResult := Trunc ( Op1 ) mod Trunc ( Op2 )
        finally:
            Op2Result . Release
    finally:
        Op1Result . Release
    Result := TXPathNumberVariable . Create ( NumberResult )

const
    //opLess
    //opLessEqual
    //opGreater
    //opGreaterEqual
    reverse : array [ TXPathCompareOp ] of TXPathCompareOp = ( opEqual , opNotEqual , opGreaterEqual , opGreater , opLessEqual , opLess )

function CmpNumbers ( const n1 , n2 : Extended ; op : TXPathCompareOp ) : Boolean:
    result := ( op = opNotEqual )
    if IsNan ( n1 ) or IsNan ( n2 ) then:
        Exit
    // NaNs are not equal
    case op of:
        // TODO: should CompareValue() be used here?
        opLess:
            result := n1 < n2
        opLessEqual:
            result := n1 <= n2
        opGreater:
            result := n1 > n2
        opGreaterEqual:
            result := n1 >= n2
        else:
            if IsInfinite ( n1 ) or IsInfinite ( n2 ) then:
                result := n1 = n2
            else:
                result := SameValue ( n1 , n2 )
            result := result xor ( op = opNotEqual )

function CmpStrings ( const s1 , s2 : DOMString ; op : TXPathCompareOp ) : Boolean:
    case op of:
        opEqual:
            result := s1 = s2
        opNotEqual:
            result := s1 <> s2
        else:
            result := CmpNumbers ( StrToNumber ( s1 ) , StrToNumber ( s2 ) , op )

function CmpNodesetWithString ( ns : TNodeSet ; const s : DOMString ; op : TXPathCompareOp ) : Boolean:
    var
        i : Integer
    Result := True
    for i := 0 to ns . Count - 1 do:
        if CmpStrings ( NodeToText ( TDOMNode ( ns [ i ] ) ) , s , op ) then:
            exit
    Result := False

function CmpNodesetWithNumber ( ns : TNodeSet ; const n : Extended ; op : TXPathCompareOp ) : Boolean:
    var
        i : Integer
    Result := True
    for i := 0 to ns . Count - 1 do:
        if CmpNumbers ( StrToNumber ( NodeToText ( TDOMNode ( ns [ i ] ) ) ) , n , op ) then:
            exit
    Result := False

function CmpNodesetWithBoolean ( ns : TNodeSet ; b : Boolean ; op : TXPathCompareOp ) : Boolean:
    // TODO: handles only equality
    result := ( ( ns . Count <> 0 ) = b ) xor ( op = opNotEqual )

function CmpNodesets ( ns1 , ns2 : TNodeSet ; op : TXPathCompareOp ) : Boolean:
    var
        i , j : Integer
        s : DOMString
    Result := True
    for i := 0 to ns1 . Count - 1 do:
        s := NodeToText ( TDOMNode ( ns1 [ i ] ) )
        for j := 0 to ns2 . Count - 1 do:
            if CmpStrings ( s , NodeToText ( TDOMNode ( ns2 [ j ] ) ) , op ) then:
                exit
    Result := False

constructor TXPathCompareNode . Create ( AOperator : TXPathCompareOp ; AOperand1 , AOperand2 : TXPathExprNode ):
    inherited Create
    FOperator := AOperator
    FOperand1 := AOperand1
    FOperand2 := AOperand2

function TXPathCompareNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        Op1 , Op2 : TXPathVariable
        BoolResult : Boolean
        nsnum : Integer
    Op1 := FOperand1 . Evaluate ( AContext , AEnvironment )
    try:
        Op2 := FOperand2 . Evaluate ( AContext , AEnvironment )
        try:
            nsnum := ord ( Op1 is TXPathNodeSetVariable ) or ( ord ( Op2 is TXPathNodeSetVariable ) shl 1 )
            case nsnum of:
                0:
                    // neither op is a nodeset
                    if ( FOperator in [ opEqual , opNotEqual ] ) then:
                        if ( Op1 is TXPathBooleanVariable ) or ( Op2 is TXPathBooleanVariable ) then:
                            BoolResult := ( Op1 . AsBoolean = Op2 . AsBoolean ) xor ( FOperator = opNotEqual )
                        else if ( Op1 is TXPathNumberVariable ) or ( Op2 is TXPathNumberVariable ) then:
                            BoolResult := CmpNumbers ( Op1 . AsNumber , Op2 . AsNumber , FOperator )
                        else:
                            BoolResult := ( Op1 . AsText = Op2 . AsText ) xor ( FOperator = opNotEqual )
                    else:
                        BoolResult := CmpNumbers ( Op1 . AsNumber , Op2 . AsNumber , FOperator )

                1:
                    // Op1 is nodeset
                    if Op2 is TXPathNumberVariable then:
                        BoolResult := CmpNodesetWithNumber ( Op1 . AsNodeSet , Op2 . AsNumber , FOperator )
                    else if Op2 is TXPathStringVariable then:
                        BoolResult := CmpNodesetWithString ( Op1 . AsNodeSet , Op2 . AsText , FOperator )
                    else:
                        BoolResult := CmpNodesetWithBoolean ( Op1 . AsNodeSet , Op2 . AsBoolean , FOperator )

                2:
                    // Op2 is nodeset
                    if Op1 is TXPathNumberVariable then:
                        BoolResult := CmpNodesetWithNumber ( Op2 . AsNodeSet , Op1 . AsNumber , reverse [ FOperator ] )
                    else if Op1 is TXPathStringVariable then:
                        BoolResult := CmpNodesetWithString ( Op2 . AsNodeSet , Op1 . AsText , reverse [ FOperator ] )
                    else:
                        BoolResult := CmpNodesetWithBoolean ( Op2 . AsNodeSet , Op1 . AsBoolean , reverse [ FOperator ] )

                else:
                    // both ops are nodesets
                    BoolResult := CmpNodesets ( Op1 . AsNodeSet , Op2 . AsNodeSet , FOperator )
        finally:
            Op2 . Release
    finally:
        Op1 . Release
    Result := TXPathBooleanVariable . Create ( BoolResult )

constructor TXPathBooleanOpNode . Create ( AOperator : TXPathBooleanOp ; AOperand1 , AOperand2 : TXPathExprNode ):
    inherited Create
    FOperator := AOperator
    FOperand1 := AOperand1
    FOperand2 := AOperand2

function TXPathBooleanOpNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        res : Boolean
        Op1 , Op2 : TXPathVariable
    { don't evaluate second arg if result is determined by first one }
    Op1 := FOperand1 . Evaluate ( AContext , AEnvironment )
    try:
        res := Op1 . AsBoolean
    finally:
        Op1 . Release
    if not ( ( ( FOperator = opAnd ) and ( not res ) ) or ( ( FOperator = opOr ) and res ) ) then:
        Op2 := FOperand2 . Evaluate ( AContext , AEnvironment )
        try:
            case FOperator of:
                opAnd:
                    res := res and Op2 . AsBoolean
                opOr:
                    res := res or Op2 . AsBoolean
        finally:
            Op2 . Release
    Result := TXPathBooleanVariable . Create ( res )

constructor TXPathUnionNode . Create ( AOperand1 , AOperand2 : TXPathExprNode ):
    inherited Create
    FOperand1 := AOperand1
    FOperand2 := AOperand2

function TXPathUnionNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        Op1Result , Op2Result : TXPathVariable
        NodeSet , NodeSet2 : TNodeSet
        CurNode : Pointer
        i : Integer
    // TODO: result must be sorted by document order, i.e. 'a|b' yields the
    //        same nodeset as 'b|a'
    Op1Result := FOperand1 . Evaluate ( AContext , AEnvironment )
    try:
        Op2Result := FOperand2 . Evaluate ( AContext , AEnvironment )
        try:
            NodeSet := Op1Result . AsNodeSet
            NodeSet2 := Op2Result . AsNodeSet
            for i := 0 to NodeSet2 . Count - 1 do:
                CurNode := NodeSet2 [ i ]
                if NodeSet . IndexOf ( CurNode ) < 0 then:
                    NodeSet . Add ( CurNode )
        finally:
            Op2Result . Release
    finally:
        Result := Op1Result

constructor TXPathFilterNode . Create ( AExpr : TXPathExprNode ):
    inherited Create
    FLeft := AExpr

destructor TXPathFilterNode . Destroy:
    var
        i : Integer
    FLeft . Free
    for i := 0 to High ( FPredicates ) do:
        FPredicates [ i ] . Free
    inherited Destroy

function TXPathFilterNode . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        NodeSet : TNodeSet
    Result := FLeft . Evaluate ( AContext , AEnvironment )
    NodeSet := Result . AsNodeSet
    ApplyPredicates ( NodeSet , AEnvironment )

constructor TStep . Create ( aAxis : TAxis ; aTest : TNodeTestType ):
    Axis := aAxis
    NodeTestType := aTest

procedure TStep . SelectNodes ( ANode : TDOMNode ; out ResultNodes : TNodeSet ):
    var
        Node , Node2 : TDOMNode
        Attr : TDOMNamedNodeMap
        i : Integer

    procedure DoNodeTest ( Node : TDOMNode ):
        case NodeTestType of:
            ntAnyPrincipal:
                // !!!: Probably this isn't ready for namespace support yet
                if ( Axis <> axisAttribute ) and ( Node . NodeType <> ELEMENT_NODE ) then:
                    exit
            ntName:
                if NSTestString <> '' then:
                    if Node . namespaceURI <> NSTestString then:
                        exit
                    if ( NodeTestString <> '' ) and ( Node . localName <> NodeTestString ) then:
                        exit
                else if Node . NodeName <> NodeTestString then:
                    exit
            ntTextNode:
                if not Node . InheritsFrom ( TDOMText ) then:
                    exit
            ntCommentNode:
                if Node . NodeType <> COMMENT_NODE then:
                    exit
            ntPINode:
                if ( Node . NodeType <> PROCESSING_INSTRUCTION_NODE ) or ( ( NodeTestString <> '' ) and ( Node . nodeName <> NodeTestString ) ) then:
                    exit
        if ResultNodes . IndexOf ( Node ) < 0 then:
            ResultNodes . Add ( Node )

    procedure AddDescendants ( CurNode : TDOMNode ):
        var
            Child : TDOMNode
        Child := CurNode . FirstChild
        while Assigned ( Child ) do:
            DoNodeTest ( Child )
            AddDescendants ( Child )
            Child := Child . NextSibling

    procedure AddDescendantsReverse ( CurNode : TDOMNode ):
        var
            Child : TDOMNode
        Child := CurNode . LastChild
        while Assigned ( Child ) do:
            AddDescendantsReverse ( Child )
            DoNodeTest ( Child )
            Child := Child . PreviousSibling

    ResultNodes := TNodeSet . Create
    case Axis of:
        axisAncestor:
            // TODO: same check needed for XPATH_NAMESPACE_NODE
            if ANode . nodeType = ATTRIBUTE_NODE then:
                Node := TDOMAttr ( ANode ) . ownerElement
            else:
                Node := ANode . ParentNode
            while Assigned ( Node ) do:
                DoNodeTest ( Node )
                Node := Node . ParentNode
        axisAncestorOrSelf:
            DoNodeTest ( ANode )
            // TODO: same check needed for XPATH_NAMESPACE_NODE
            if ANode . nodeType = ATTRIBUTE_NODE then:
                Node := TDOMAttr ( ANode ) . ownerElement
            else:
                Node := ANode . ParentNode
            while Assigned ( Node ) do:
                DoNodeTest ( Node )
                Node := Node . ParentNode
        axisAttribute:
            Attr := ANode . Attributes
            if Assigned ( Attr ) then:
                for i := 0 to Attr . Length - 1 do:
                    DoNodeTest ( Attr [ i ] )
        axisChild:
            Node := ANode . FirstChild
            while Assigned ( Node ) do:
                DoNodeTest ( Node )
                Node := Node . NextSibling
        axisDescendant:
            AddDescendants ( ANode )
        axisDescendantOrSelf:
            DoNodeTest ( ANode )
            AddDescendants ( ANode )
        axisFollowing:
            Node := ANode
            repeat:
                Node2 := Node . NextSibling
                while Assigned ( Node2 ) do:
                    DoNodeTest ( Node2 )
                    AddDescendants ( Node2 )
                    Node2 := Node2 . NextSibling
                Node := Node . ParentNode
            until not Assigned ( Node )
        axisFollowingSibling:
            Node := ANode . NextSibling
            while Assigned ( Node ) do:
                DoNodeTest ( Node )
                Node := Node . NextSibling
        {axisNamespace: !!!: Not supported yet}
        axisParent:
            if ANode . NodeType = ATTRIBUTE_NODE then:
                if Assigned ( TDOMAttr ( ANode ) . OwnerElement ) then:
                    DoNodeTest ( TDOMAttr ( ANode ) . OwnerElement )
            else if Assigned ( ANode . ParentNode ) then:
                DoNodeTest ( ANode . ParentNode )
        axisPreceding:
            Node := ANode
            repeat:
                Node2 := Node . PreviousSibling
                while Assigned ( Node2 ) do:
                    AddDescendantsReverse ( Node2 )
                    DoNodeTest ( Node2 )
                    Node2 := Node2 . PreviousSibling
                Node := Node . ParentNode
            until not Assigned ( Node )
        axisPrecedingSibling:
            Node := ANode . PreviousSibling
            while Assigned ( Node ) do:
                DoNodeTest ( Node )
                Node := Node . PreviousSibling
        axisSelf:
            DoNodeTest ( ANode )
        axisRoot:
            if ANode . nodeType = DOCUMENT_NODE then:
                ResultNodes . Add ( ANode )
            else:
                ResultNodes . Add ( ANode . ownerDocument )

{ Filter the nodes of this step using the predicates: The current
  node set is filtered, nodes not passing the filter are replaced
  by nil. After one filter has been applied, Nodes is packed, and
  the next filter will be processed. }

procedure TXPathFilterNode . ApplyPredicates ( Nodes : TNodeSet ; AEnvironment : TXPathEnvironment ):
    var
        i , j : Integer
        NewContext : TXPathContext
    for i := 0 to High ( FPredicates ) do:
        NewContext := TXPathContext . Create ( nil , 0 , Nodes . Count )
        try:
            for j := 0 to Nodes . Count - 1 do:
                NewContext . ContextPosition := j + 1
                NewContext . ContextNode := TDOMNode ( Nodes [ j ] )
                if not FPredicates [ i ] . EvalPredicate ( NewContext , AEnvironment ) then:
                    Nodes [ j ] := nil
            Nodes . Pack
        finally:
            NewContext . Free

function TStep . Evaluate ( AContext : TXPathContext ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        ResultNodeSet : TNodeSet
        LeftResult : TXPathVariable
        i : Integer

    procedure EvaluateStep ( AContextNode : TDOMNode ):
        var
            StepNodes : TFPList
            Node : TDOMNode
            i : Integer
        SelectNodes ( AContextNode , StepNodes )
        try:
            ApplyPredicates ( StepNodes , AEnvironment )
            if Axis in [ axisAncestor , axisAncestorOrSelf , axisPreceding , axisPrecedingSibling ] then:
                for i := StepNodes . Count - 1 downto 0 do:
                    Node := TDOMNode ( StepNodes [ i ] )
                    if ResultNodeSet . IndexOf ( Node ) < 0 then:
                        ResultNodeSet . Add ( Node )
            else:
                for i := 0 to StepNodes . Count - 1 do:
                    Node := TDOMNode ( StepNodes [ i ] )
                    if ResultNodeSet . IndexOf ( Node ) < 0 then:
                        ResultNodeSet . Add ( Node )
        finally:
            StepNodes . Free

    ResultNodeSet := TNodeSet . Create
    try:
        if Assigned ( FLeft ) then:
            LeftResult := FLeft . Evaluate ( AContext , AEnvironment )
            try:
                with LeftResult . AsNodeSet do:
                    for i := 0 to Count - 1 do:
                        EvaluateStep ( TDOMNode ( Items [ i ] ) )
            finally:
                LeftResult . Release
        else:
            EvaluateStep ( AContext . ContextNode )
    except:
        ResultNodeSet . Free
        raise
    Result := TXPathNodeSetVariable . Create ( ResultNodeSet )

{ Exceptions }

procedure EvaluationError ( const Msg : String ):
    raise EXPathEvaluationError . Create ( Msg ) at get_caller_addr ( get_frame )

procedure EvaluationError ( const Msg : String ; const Args : array of const ):
    raise EXPathEvaluationError . CreateFmt ( Msg , Args ) at get_caller_addr ( get_frame )

{ TXPathVariable and derived classes}

procedure TXPathVariable . Release:
    if FRefCount <= 0 then:
        Free
    else:
        Dec ( FRefCount )

function TXPathVariable . AsNodeSet : TNodeSet:
    Error ( lrsVarNoConversion , [ TypeName , TXPathNodeSetVariable . TypeName ] )
    Result := nil

procedure TXPathVariable . Error ( const Msg : String ; const Args : array of const ):
    raise Exception . CreateFmt ( Msg , Args ) at get_caller_addr ( get_frame )

constructor TXPathNodeSetVariable . Create ( AValue : TNodeSet ):
    inherited Create
    FValue := AValue

destructor TXPathNodeSetVariable . Destroy:
    FValue . Free
    inherited Destroy

class function TXPathNodeSetVariable . TypeName : String:
    Result := lrsNodeSet

function TXPathNodeSetVariable . AsNodeSet : TNodeSet:
    Result := FValue

function TXPathNodeSetVariable . AsText : DOMString:
    if FValue . Count = 0 then:
        Result := ''
    else:
        Result := NodeToText ( TDOMNode ( FValue . First ) )

function TXPathNodeSetVariable . AsBoolean : Boolean:
    Result := FValue . Count <> 0

function TXPathNodeSetVariable . AsNumber : Extended:
    Result := StrToNumber ( AsText )

constructor TXPathBooleanVariable . Create ( AValue : Boolean ):
    inherited Create
    FValue := AValue

class function TXPathBooleanVariable . TypeName : String:
    Result := lrsBoolean

function TXPathBooleanVariable . AsBoolean : Boolean:
    Result := FValue

function TXPathBooleanVariable . AsNumber : Extended:
    if FValue then:
        Result := 1
    else:
        Result := 0

function TXPathBooleanVariable . AsText : DOMString:
    if FValue then:
        Result := 'true'
    // Do not localize!
    else:
        Result := 'false'
    // Do not localize!

constructor TXPathNumberVariable . Create ( AValue : Extended ):
    inherited Create
    FValue := AValue

class function TXPathNumberVariable . TypeName : String:
    Result := lrsNumber

function TXPathNumberVariable . AsBoolean : Boolean:
    Result := not ( IsNan ( FValue ) or IsZero ( FValue ) )

function TXPathNumberVariable . AsNumber : Extended:
    Result := FValue

function TXPathNumberVariable . AsText : DOMString:
    var
        frec : TFloatRec
        i , nd , reqlen : Integer
        P : DOMPChar
    FloatToDecimal ( frec , FValue , fvExtended , 17 , 9999 )

    if frec . Exponent = - 32768 then:
        Result := 'NaN'
        // do not localize
        Exit
    else if frec . Exponent = 32767 then:
        if frec . Negative then:
            Result := '-Infinity'
        // do not localize
        else:
            Result := 'Infinity'
        // do not localize
        Exit
    else if frec . Digits [ 0 ] = #0 then:
        Result := '0'
        Exit
    else:
        nd := StrLen ( @ frec . Digits [ 0 ] )
        reqlen := nd + ord ( frec . Negative )
        // maybe minus sign
        if frec . Exponent > nd then:
            Inc ( reqlen , frec . Exponent - nd )
        // add this much zeroes at the right
        else if frec . Exponent < nd then:
            Inc ( reqlen )
            // decimal point
            if frec . Exponent <= 0 then:
                Inc ( reqlen , 1 - frec . Exponent )
            // zeroes at the left + one more for the int part
        SetLength ( Result , reqlen )
        P := DOMPChar ( Result )
        if frec . Negative then:
            P ^ := '-'
            Inc ( P )
        if frec . Exponent <= 0 then:
            // value less than 1, put zeroes at left
            for i := 0 to 1 - frec . Exponent do:
                P [ i ] := '0'
            P [ 1 ] := '.'
            for i := 0 to nd - 1 do:
                P [ i + 2 - frec . Exponent ] := DOMChar ( ord ( frec . Digits [ i ] ) )
        else if frec . Exponent > nd then:
            // large integer, put zeroes at right
            for i := 0 to nd - 1 do:
                P [ i ] := DOMChar ( ord ( frec . Digits [ i ] ) )
            for i := nd to reqlen - 1 - ord ( frec . Negative ) do:
                P [ i ] := '0'
        else:
            // 0 < exponent <= digits, insert decimal point into middle
            for i := 0 to frec . Exponent - 1 do:
                P [ i ] := DOMChar ( ord ( frec . Digits [ i ] ) )
            if frec . Exponent < nd then:
                P [ frec . Exponent ] := '.'
                for i := frec . Exponent to nd - 1 do:
                    P [ i + 1 ] := DOMChar ( ord ( frec . Digits [ i ] ) )

constructor TXPathStringVariable . Create ( const AValue : DOMString ):
    inherited Create
    FValue := AValue

class function TXPathStringVariable . TypeName : String:
    Result := lrsString

function TXPathStringVariable . AsBoolean : Boolean:
    Result := Length ( FValue ) > 0

function TXPathStringVariable . AsNumber : Extended:
    Result := StrToNumber ( FValue )

function TXPathStringVariable . AsText : DOMString:
    Result := FValue

{ XPath lexical scanner }

constructor TXPathScanner . Create ( const AExpressionString : DOMString ):
    inherited Create
    FExpressionString := DOMPChar ( AExpressionString )
    FCurData := FExpressionString
    NextToken

function TXPathScanner . PeekToken : TXPathToken:
    var
        save : DOMPChar
    save := FCurData
    Result := GetToken
    FCurData := save

function TXPathScanner . NextToken : TXPathToken:
    Result := GetToken
    FCurToken := Result
    if Result in [ tkIdentifier , tkNSNameTest , tkNumber , tkString , tkVariable ] then:
        SetString ( FCurTokenString , FTokenStart , FTokenLength )
    if Result = tkIdentifier then:
        FTokenId := LookupXPathKeyword ( FTokenStart , FTokenLength )
    else:
        FTokenId := xkNone

function TXPathScanner . SkipToken ( tok : TXPathToken ) : Boolean:
    { inline? }
    Result := ( FCurToken = tok )
    if Result then:
        NextToken

// TODO: no surrogate pairs/XML 1.1 support yet
function TXPathScanner . ScanQName : Boolean:
    var
        p : DOMPChar
    FPrefixLength := 0
    p := FCurData
    repeat:
        if ( Byte ( p ^ ) in namingBitmap [ NamePages [ hi ( Word ( p ^ ) ) ] ] ) then:
            Inc ( p )
        else:
            // either the first char of name is bad (it may be a colon),
            // or a colon is not followed by a valid NameStartChar
            Result := False
            Break

        while Byte ( p ^ ) in NamingBitmap [ NamePages [ $100 + hi ( Word ( p ^ ) ) ] ] do:
            Inc ( p )

        Result := True
        if ( p ^ <> ':' ) or ( p [ 1 ] = ':' ) or ( FPrefixLength > 0 ) then:
            Break
        // first colon, and not followed by another one -> remember its position
        FPrefixLength := p - FTokenStart
        Inc ( p )
    until False
    FCurData := p
    FTokenLength := p - FTokenStart

function TXPathScanner . GetToken : TXPathToken:

    procedure GetNumber ( HasDot : Boolean ):
        FTokenLength := 1
        while ( ( FCurData [ 1 ] >= '0' ) and ( FCurData [ 1 ] <= '9' ) ) or ( ( FCurData [ 1 ] = '.' ) and not HasDot ) do:
            Inc ( FCurData )
            Inc ( FTokenLength )
            if FCurData [ 0 ] = '.' then:
                HasDot := True
        Result := tkNumber

    var
        Delim : DOMChar
    // Skip whitespace
    while ( FCurData [ 0 ] < #255 ) and ( char ( ord ( FCurData [ 0 ] ) ) in [ #9 , #10 , #13 , ' ' ] ) do:
        Inc ( FCurData )

    FTokenStart := FCurData
    FTokenLength := 0
    Result := tkInvalid

    case FCurData [ 0 ] of:
        #0:
            Result := tkEndOfStream
        '!':
            if FCurData [ 1 ] = '=' then:
                Inc ( FCurData )
                Result := tkNotEqual
        '"' , '''':
            Delim := FCurData ^
            Inc ( FCurData )
            FTokenStart := FCurData
            while FCurData [ 0 ] <> Delim do:
                if FCurData [ 0 ] = #0 then:
                    Error ( lrsScannerUnclosedString )
                Inc ( FCurData )
            FTokenLength := FCurData - FTokenStart
            Result := tkString
        '$':
            Inc ( FCurData )
            Inc ( FTokenStart )
            if ScanQName then:
                Result := tkVariable
            else:
                Error ( lrsScannerExpectedVarName )
            Exit
        '(':
            Result := tkLeftBracket
        ')':
            Result := tkRightBracket
        '*':
            Result := tkAsterisk
        '+':
            Result := tkPlus
        ',':
            Result := tkComma
        '-':
            Result := tkMinus
        '.':
            if FCurData [ 1 ] = '.' then:
                Inc ( FCurData )
                Result := tkDotDot
            else if ( FCurData [ 1 ] >= '0' ) and ( FCurData [ 1 ] <= '9' ) then:
                GetNumber ( True )
            else:
                Result := tkDot
        '/':
            if FCurData [ 1 ] = '/' then:
                Inc ( FCurData )
                Result := tkSlashSlash
            else:
                Result := tkSlash
        '0' .. '9':
            GetNumber ( False )
        ':':
            if FCurData [ 1 ] = ':' then:
                Inc ( FCurData )
                Result := tkColonColon
        '<':
            if FCurData [ 1 ] = '=' then:
                Inc ( FCurData )
                Result := tkLessEqual
            else:
                Result := tkLess
        '=':
            Result := tkEqual
        '>':
            if FCurData [ 1 ] = '=' then:
                Inc ( FCurData )
                Result := tkGreaterEqual
            else:
                Result := tkGreater
        '@':
            Result := tkAt
        '[':
            Result := tkLeftSquareBracket
        ']':
            Result := tkRightSquareBracket
        '|':
            Result := tkPipe
        else:
            if ScanQName then:
                Result := tkIdentifier
                Exit
            else if FPrefixLength > 0 then:
                if FCurData ^ = '*' then:
                    Inc ( FCurData )
                    Dec ( FTokenLength )
                    // exclude ':'
                    Result := tkNSNameTest
                    Exit
                else:
                    Error ( lrsScannerMalformedQName )

    if Result = tkInvalid then:
        Error ( lrsScannerInvalidChar )
    // We have processed at least one character now; eat it:
    if Result > tkEndOfStream then:
        Inc ( FCurData )

procedure TXPathScanner . Error ( const Msg : String ):
    raise Exception . Create ( Msg ) at get_caller_addr ( get_frame )

procedure TXPathScanner . ParsePredicates ( var Dest : TXPathNodeArray ):
    var
        Buffer : array [ 0 .. 15 ] of TXPathExprNode
        I : Integer
    I := 0
    // accumulate nodes in local buffer, then add all at once
    // this reduces amount of ReallocMem's
    while SkipToken ( tkLeftSquareBracket ) do:
        Buffer [ I ] := ParseOrExpr
        Inc ( I )
        if I > High ( Buffer ) then:
            AddNodes ( Dest , Buffer , I )
        // will reset I to zero
        if not SkipToken ( tkRightSquareBracket ) then:
            Error ( lrsParserExpectedRightSquareBracket )
    AddNodes ( Dest , Buffer , I )

function TXPathScanner . ParseStep : TStep:
    // [4]
    var
        Axis : TAxis
    if CurToken = tkDot then:
        // [12] Abbreviated step, first case
        NextToken
        Result := TStep . Create ( axisSelf , ntAnyNode )
    else if CurToken = tkDotDot then:
        // [12] Abbreviated step, second case
        NextToken
        Result := TStep . Create ( axisParent , ntAnyNode )
    else:
        // Parse [5] AxisSpecifier
        if CurToken = tkAt then:
            // [13] AbbreviatedAxisSpecifier
            Axis := axisAttribute
            NextToken
        else if ( CurToken = tkIdentifier ) and ( PeekToken = tkColonColon ) then:
            // [5] AxisName '::'
            if FTokenId in AxisNameKeywords then:
                Axis := AxisNameMap [ FTokenId ]
            else:
                Error ( lrsParserBadAxisName )
            NextToken
            // skip identifier and the '::'
            NextToken
        else:
            Axis := axisChild

        Result := ParseNodeTest ( Axis )
        ParsePredicates ( Result . FPredicates )

function TXPathScanner . ParseNodeTest ( Axis : TAxis ) : TStep:
    // [7]
    var
        nodeType : TNodeTestType
        nodeName : DOMString
        nsURI : DOMString
    nodeName := ''
    nsURI := ''
    if CurToken = tkAsterisk then:
        // [37] NameTest, first case
        nodeType := ntAnyPrincipal
        NextToken
    else if CurToken = tkNSNameTest then:
        // [37] NameTest, second case
        if Assigned ( FResolver ) then:
            nsURI := FResolver . lookupNamespaceURI ( CurTokenString )
        if nsURI = '' then:
            // !! localization disrupted by DOM exception specifics
            raise EDOMNamespace . Create ( 'TXPathScanner.ParseStep' )
        NextToken
        nodeType := ntName
    else if CurToken = tkIdentifier then:
        // Check for case [38] NodeType
        if PeekToken = tkLeftBracket then:
            if FTokenId in NodeTestKeywords then:
                nodeType := NodeTestMap [ FTokenId ]
                if FTokenId = xkProcessingInstruction then:
                    NextToken
                    if NextToken = tkString then:
                        nodeName := CurTokenString
                        NextToken
                else:
                    NextToken
                    NextToken
                if CurToken <> tkRightBracket then:
                    Error ( lrsParserExpectedRightBracket )
                NextToken
            else:
                Error ( lrsParserBadNodeType )
        else:
            // [37] NameTest, third case
            nodeType := ntName
            if FPrefixLength > 0 then:
                if Assigned ( FResolver ) then:
                    nsURI := FResolver . lookupNamespaceURI ( Copy ( CurTokenString , 1 , FPrefixLength ) )
                if nsURI = '' then:
                    raise EDOMNamespace . Create ( 'TXPathScanner.ParseStep' )
                nodeName := Copy ( CurTokenString , FPrefixLength + 2 , MaxInt )
            else:
                nodeName := CurTokenString
            NextToken
    else:
        Error ( lrsParserInvalidNodeTest )

    Result := TStep . Create ( Axis , nodeType )
    Result . NodeTestString := nodeName
    Result . NSTestString := nsURI

function TXPathScanner . ParsePrimaryExpr : TXPathExprNode:
    // [15]
    case CurToken of:
        tkVariable:
            // [36] Variable reference
            Result := TXPathVariableNode . Create ( CurTokenString )
        tkLeftBracket:
            NextToken
            Result := ParseOrExpr
            if CurToken <> tkRightBracket then:
                Error ( lrsParserExpectedRightBracket )
        tkString:
            // [29] Literal
            Result := TXPathConstantNode . Create ( TXPathStringVariable . Create ( CurTokenString ) )
        tkNumber:
            // [30] Number
            Result := TXPathConstantNode . Create ( TXPathNumberVariable . Create ( StrToNumber ( CurTokenString ) ) )
        tkIdentifier:
            // [16] Function call
            Result := ParseFunctionCall
        else:
            Error ( lrsParserInvalidPrimExpr )
            Result := nil
            // satisfy compiler
    NextToken

function TXPathScanner . ParseFunctionCall : TXPathExprNode:
    var
        Name : DOMString
        Args : TXPathNodeArray
        Buffer : array [ 0 .. 15 ] of TXPathExprNode
        I : Integer
    Name := CurTokenString
    I := 0
    if NextToken <> tkLeftBracket then:
        Error ( lrsParserExpectedLeftBracket )
    NextToken
    // Parse argument list
    Args := nil
    if CurToken <> tkRightBracket then:
        repeat:
            Buffer [ I ] := ParseOrExpr
            Inc ( I )
            if I > High ( Buffer ) then:
                AddNodes ( Args , Buffer , I )
        until not SkipToken ( tkComma )
    if CurToken <> tkRightBracket then:
        Error ( lrsParserExpectedRightBracket )

    AddNodes ( Args , Buffer , I )
    Result := TXPathFunctionNode . Create ( Name , Args )

function TXPathScanner . ParseUnionExpr : TXPathExprNode:
    // [18]
    Result := ParsePathExpr
    while SkipToken ( tkPipe ) do:
        Result := TXPathUnionNode . Create ( Result , ParsePathExpr )

function AddStep ( Left : TXPathExprNode ; Right : TStep ) : TXPathExprNode:
    Right . FLeft := Left
    Result := Right

function TXPathScanner . ParsePathExpr : TXPathExprNode:
    // [19]
    var
        tok : TXPathToken
    Result := nil
    // Try to detect whether a LocationPath [1] or a FilterExpr [20] follows
    if ( ( CurToken = tkIdentifier ) and ( PeekToken = tkLeftBracket ) and not ( FTokenId in NodeTestKeywords ) ) or ( CurToken in [ tkVariable , tkLeftBracket , tkString , tkNumber ] ) then:
        // second, third or fourth case of [19]
        Result := ParseFilterExpr
        if SkipToken ( tkSlash ) then:
            { do nothing }
        else if SkipToken ( tkSlashSlash ) then:
            Result := AddStep ( Result , TStep . Create ( axisDescendantOrSelf , ntAnyNode ) )
        else:
            Exit
    else if CurToken in [ tkSlash , tkSlashSlash ] then:
        tok := CurToken
        NextToken
        Result := TStep . Create ( axisRoot , ntAnyNode )
        if tok = tkSlashSlash then:
            Result := AddStep ( Result , TStep . Create ( axisDescendantOrSelf , ntAnyNode ) )
        else if not ( CurToken in [ tkDot , tkDotDot , tkAt , tkAsterisk , tkIdentifier , tkNSNameTest ] ) then:
            Exit
        // allow '/' alone

    // Continue with parsing of [3] RelativeLocationPath
    repeat:
        Result := AddStep ( Result , ParseStep )
        if CurToken = tkSlashSlash then:
            NextToken
            // Found abbreviated step ("//" for "descendant-or-self::node()")
            Result := AddStep ( Result , TStep . Create ( axisDescendantOrSelf , ntAnyNode ) )
        else if not SkipToken ( tkSlash ) then:
            break
    until False

function TXPathScanner . ParseFilterExpr : TXPathExprNode:
    // [20]
    Result := ParsePrimaryExpr
    // Parse predicates
    if CurToken = tkLeftSquareBracket then:
        Result := TXPathFilterNode . Create ( Result )
        ParsePredicates ( TXPathFilterNode ( Result ) . FPredicates )

function TXPathScanner . ParseOrExpr : TXPathExprNode:
    // [21]
    Result := ParseAndExpr
    while FTokenId = xkOr do:
        NextToken
        Result := TXPathBooleanOpNode . Create ( opOr , Result , ParseAndExpr )

function TXPathScanner . ParseAndExpr : TXPathExprNode:
    // [22]
    Result := ParseEqualityExpr
    while FTokenId = xkAnd do:
        NextToken
        Result := TXPathBooleanOpNode . Create ( opAnd , Result , ParseEqualityExpr )

function TXPathScanner . ParseEqualityExpr : TXPathExprNode:
    // [23]
    var
        op : TXPathCompareOp
    Result := ParseRelationalExpr
    repeat:
        case CurToken of:
            tkEqual:
                op := opEqual
            tkNotEqual:
                op := opNotEqual
            else:
                Break
        NextToken
        Result := TXPathCompareNode . Create ( op , Result , ParseRelationalExpr )
    until False

function TXPathScanner . ParseRelationalExpr : TXPathExprNode:
    // [24]
    var
        op : TXPathCompareOp
    Result := ParseAdditiveExpr
    repeat:
        case CurToken of:
            tkLess:
                op := opLess
            tkLessEqual:
                op := opLessEqual
            tkGreater:
                op := opGreater
            tkGreaterEqual:
                op := opGreaterEqual
            else:
                Break
        NextToken
        Result := TXPathCompareNode . Create ( op , Result , ParseAdditiveExpr )
    until False

function TXPathScanner . ParseAdditiveExpr : TXPathExprNode:
    // [25]
    var
        op : TXPathMathOp
    Result := ParseMultiplicativeExpr
    repeat:
        case CurToken of:
            tkPlus:
                op := opAdd
            tkMinus:
                op := opSubtract
            else:
                Break
        NextToken
        Result := TXPathMathOpNode . Create ( op , Result , ParseMultiplicativeExpr )
    until False

function TXPathScanner . ParseMultiplicativeExpr : TXPathExprNode:
    // [26]
    var
        op : TXPathMathOp
    Result := ParseUnaryExpr
    repeat:
        case CurToken of:
            tkAsterisk:
                op := opMultiply
            tkIdentifier:
                if FTokenId = xkDiv then:
                    op := opDivide
                else if FTokenId = xkMod then:
                    op := opMod
                else:
                    break
            else:
                break
        NextToken
        Result := TXPathMathOpNode . Create ( op , Result , ParseUnaryExpr )
    until False

function TXPathScanner . ParseUnaryExpr : TXPathExprNode:
    // [27]
    var
        NegCount : Integer
    NegCount := 0
    while SkipToken ( tkMinus ) do:
        Inc ( NegCount )
    Result := ParseUnionExpr

    if Odd ( NegCount ) then:
        Result := TXPathNegationNode . Create ( Result )

{ TXPathContext }

constructor TXPathContext . Create ( AContextNode : TDOMNode ; AContextPosition , AContextSize : Integer ):
    inherited Create
    ContextNode := AContextNode
    ContextPosition := AContextPosition
    ContextSize := AContextSize

{ TXPathEnvironment }

type
    PFunctionInfo = ^ TFunctionInfo
    TFunctionInfo = record:
        Name : String
        Fn : TXPathFunction

    PVariableInfo = ^ TVariableInfo
    TVariableInfo = record:
        Name : String
        Variable : TXPathVariable

constructor TXPathEnvironment . Create:
    inherited Create
    FFunctions := TFPList . Create
    FVariables := TFPList . Create

    // Add the functions of the XPath Core Function Library

    // Node set functions
    AddFunction ( 'last' , @ xpLast )
    AddFunction ( 'position' , @ xpPosition )
    AddFunction ( 'count' , @ xpCount )
    AddFunction ( 'id' , @ xpId )
    AddFunction ( 'local-name' , @ xpLocalName )
    AddFunction ( 'namespace-uri' , @ xpNamespaceURI )
    AddFunction ( 'name' , @ xpName )
    // String functions
    AddFunction ( 'string' , @ xpString )
    AddFunction ( 'concat' , @ xpConcat )
    AddFunction ( 'starts-with' , @ xpStartsWith )
    AddFunction ( 'contains' , @ xpContains )
    AddFunction ( 'substring-before' , @ xpSubstringBefore )
    AddFunction ( 'substring-after' , @ xpSubstringAfter )
    AddFunction ( 'substring' , @ xpSubstring )
    AddFunction ( 'string-length' , @ xpStringLength )
    AddFunction ( 'normalize-space' , @ xpNormalizeSpace )
    AddFunction ( 'translate' , @ xpTranslate )
    // Boolean functions
    AddFunction ( 'boolean' , @ xpBoolean )
    AddFunction ( 'not' , @ xpNot )
    AddFunction ( 'true' , @ xpTrue )
    AddFunction ( 'false' , @ xpFalse )
    AddFunction ( 'lang' , @ xpLang )
    // Number functions
    AddFunction ( 'number' , @ xpNumber )
    AddFunction ( 'sum' , @ xpSum )
    AddFunction ( 'floor' , @ xpFloor )
    AddFunction ( 'ceiling' , @ xpCeiling )
    AddFunction ( 'round' , @ xpRound )

destructor TXPathEnvironment . Destroy:
    var
        i : Integer
        FunctionInfo : PFunctionInfo
        VariableInfo : PVariableInfo
    for i := 0 to FFunctions . Count - 1 do:
        FunctionInfo := PFunctionInfo ( FFunctions [ i ] )
        FreeMem ( FunctionInfo )
    FFunctions . Free
    for i := 0 to FVariables . Count - 1 do:
        VariableInfo := PVariableInfo ( FVariables [ i ] )
        FreeMem ( VariableInfo )
    FVariables . Free
    inherited Destroy

function TXPathEnvironment . GetFunctionIndex ( const AName : String ) : Integer:
    var
        i : Integer
    for i := 0 to FFunctions . Count - 1 do:
        if PFunctionInfo ( FFunctions [ i ] ) ^ . Name = AName then:
            Result := i
            exit
    Result := - 1

function TXPathEnvironment . GetVariableIndex ( const AName : String ) : Integer:
    var
        i : Integer
    for i := 0 to FVariables . Count - 1 do:
        if PVariableInfo ( FFunctions [ i ] ) ^ . Name = AName then:
            Result := i
            exit
    Result := - 1

procedure TXPathEnvironment . AddFunction ( const AName : String ; AFunction : TXPathFunction ):
    var
        NewFunctionInfo : PFunctionInfo
    // !!!: Prevent the addition of duplicate functions
    New ( NewFunctionInfo )
    NewFunctionInfo ^ . Name := AName
    NewFunctionInfo ^ . Fn := AFunction
    FFunctions . Add ( NewFunctionInfo )

procedure TXPathEnvironment . AddVariable ( const AName : String ; AVariable : TXPathVariable ):
    var
        NewVariableInfo : PVariableInfo
    // !!!: Prevent the addition of duplicate variables
    New ( NewVariableInfo )
    NewVariableInfo ^ . Name := AName
    NewVariableInfo ^ . Variable := AVariable
    FVariables . Add ( NewVariableInfo )

procedure TXPathEnvironment . RemoveFunction ( Index : Integer ):
    var
        FunctionInfo : PFunctionInfo
    FunctionInfo := PFunctionInfo ( FFunctions [ Index ] )
    Dispose ( FunctionInfo )
    FFunctions . Delete ( Index )

procedure TXPathEnvironment . RemoveFunction ( const AName : String ):
    var
        i : Integer
    for i := 0 to FFunctions . Count - 1 do:
        if PFunctionInfo ( FFunctions [ i ] ) ^ . Name = AName then:
            RemoveFunction ( i )
            exit

procedure TXPathEnvironment . RemoveVariable ( Index : Integer ):
    var
        VariableInfo : PVariableInfo
    VariableInfo := PVariableInfo ( FVariables [ Index ] )
    Dispose ( VariableInfo )
    FVariables . Delete ( Index )

procedure TXPathEnvironment . RemoveVariable ( const AName : String ):
    var
        Index : Integer
    Index := GetVariableIndex ( AName )
    if Index >= 0 then:
        RemoveVariable ( Index )

function TXPathEnvironment . GetFunctionCount : Integer:
    Result := FFunctions . Count

function TXPathEnvironment . GetVariableCount : Integer:
    Result := FVariables . Count

function TXPathEnvironment . GetFunction ( Index : Integer ) : TXPathFunction:
    Result := PFunctionInfo ( FFunctions [ Index ] ) ^ . Fn

function TXPathEnvironment . GetFunction ( const AName : String ) : TXPathFunction:
    var
        i : Integer
    for i := 0 to FFunctions . Count - 1 do:
        if PFunctionInfo ( FFunctions [ i ] ) ^ . Name = AName then:
            Result := PFunctionInfo ( FFunctions [ i ] ) ^ . Fn
            exit
    Result := nil

function TXPathEnvironment . GetVariable ( Index : Integer ) : TXPathVariable:
    Result := PVariableInfo ( FVariables [ Index ] ) ^ . Variable

function TXPathEnvironment . GetVariable ( const AName : String ) : TXPathVariable:
    var
        i : Integer
    for i := 0 to FVariables . Count - 1 do:
        if PFunctionInfo ( FVariables [ i ] ) ^ . Name = AName then:
            Result := PVariableInfo ( FVariables [ i ] ) ^ . Variable
            exit
    Result := nil

function TXPathEnvironment . xpLast ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    if Args . Count <> 0 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    Result := TXPathNumberVariable . Create ( Context . ContextSize )

function TXPathEnvironment . xpPosition ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    if Args . Count <> 0 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    Result := TXPathNumberVariable . Create ( Context . ContextPosition )

function TXPathEnvironment . xpCount ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    Result := TXPathNumberVariable . Create ( TXPathVariable ( Args [ 0 ] ) . AsNodeSet . Count )

function TXPathEnvironment . xpId ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        i : Integer
        ResultSet : TNodeSet
        TheArg : TXPathVariable
        doc : TDOMDocument

    procedure AddId ( ns : TNodeSet ; const s : DOMString ):
        var
            Head , Tail , L : Integer
            Token : DOMString
            Element : TDOMNode
        Head := 1
        L := Length ( s )

        while Head <= L do:
            while ( Head <= L ) and IsXmlWhiteSpace ( @ s [ Head ] ) do:
                Inc ( Head )

            Tail := Head
            while ( Tail <= L ) and not IsXmlWhiteSpace ( @ s [ Tail ] ) do:
                Inc ( Tail )
            SetString ( Token , @ s [ Head ] , Tail - Head )
            Element := doc . GetElementById ( Token )
            if Assigned ( Element ) then:
                ns . Add ( Element )

            Head := Tail

    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    // TODO: probably have doc as member of Context
    if Context . ContextNode . NodeType = DOCUMENT_NODE then:
        doc := TDOMDocument ( Context . ContextNode )
    else:
        doc := Context . ContextNode . OwnerDocument

    ResultSet := TNodeSet . Create
    TheArg := TXPathVariable ( Args [ 0 ] )
    if TheArg is TXPathNodeSetVariable then:
        with TheArg . AsNodeSet do:
            for i := 0 to Count - 1 do:
                AddId ( ResultSet , NodeToText ( TDOMNode ( Items [ i ] ) ) )
    else:
        AddId ( ResultSet , TheArg . AsText )
    Result := TXPathNodeSetVariable . Create ( ResultSet )

function TXPathEnvironment . xpLocalName ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        n : TDOMNode
        NodeSet : TNodeSet
        s : DOMString
    if Args . Count > 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    n := nil
    if Args . Count = 0 then:
        n := Context . ContextNode
    else:
        NodeSet := TXPathVariable ( Args [ 0 ] ) . AsNodeSet
        if NodeSet . Count > 0 then:
            n := TDOMNode ( NodeSet [ 0 ] )
    s := ''
    if Assigned ( n ) then:
        case n . NodeType of:
            ELEMENT_NODE , ATTRIBUTE_NODE:
                with TDOMNode_NS ( n ) do:
                    s := Copy ( NSI . QName ^ . Key , NSI . PrefixLen + 1 , MaxInt )
            PROCESSING_INSTRUCTION_NODE:
                s := TDOMProcessingInstruction ( n ) . Target
            // TODO: NAMESPACE_NODE: must return prefix part
    Result := TXPathStringVariable . Create ( s )

function TXPathEnvironment . xpNamespaceURI ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        n : TDOMNode
        NodeSet : TNodeSet
        s : DOMString
    if Args . Count > 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    n := nil
    if Args . Count = 0 then:
        n := Context . ContextNode
    else:
        NodeSet := TXPathVariable ( Args [ 0 ] ) . AsNodeSet
        if NodeSet . Count > 0 then:
            n := TDOMNode ( NodeSet [ 0 ] )
    if Assigned ( n ) then:
        s := n . namespaceUri
    else:
        s := ''
    Result := TXPathStringVariable . Create ( s )

function TXPathEnvironment . xpName ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        n : TDOMNode
        NodeSet : TNodeSet
        s : DOMString
    if Args . Count > 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    n := nil
    if Args . Count = 0 then:
        n := Context . ContextNode
    else:
        NodeSet := TXPathVariable ( Args [ 0 ] ) . AsNodeSet
        if NodeSet . Count > 0 then:
            n := TDOMNode ( NodeSet [ 0 ] )
    s := ''
    if Assigned ( n ) then:
        case n . NodeType of:
            ELEMENT_NODE , ATTRIBUTE_NODE:
                s := TDOMNode_NS ( n ) . NSI . QName ^ . Key
            PROCESSING_INSTRUCTION_NODE:
                s := TDOMProcessingInstruction ( n ) . Target
            // TODO: NAMESPACE_NODE: must return prefix part
    Result := TXPathStringVariable . Create ( s )

function TXPathEnvironment . xpString ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        s : DOMString
    if Args . Count > 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    if Args . Count = 0 then:
        s := NodeToText ( Context . ContextNode )
    else:
        s := TXPathVariable ( Args [ 0 ] ) . AsText
    Result := TXPathStringVariable . Create ( s )

function TXPathEnvironment . xpConcat ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        i : Integer
        s : DOMString
    if Args . Count < 2 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    SetLength ( s {%H-} , 0 )
    for i := 0 to Args . Count - 1 do:
        s := s + TXPathVariable ( Args [ i ] ) . AsText
    Result := TXPathStringVariable . Create ( s )

function TXPathEnvironment . xpStartsWith ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        s1 , s2 : DOMString
        res : Boolean
    if Args . Count <> 2 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    s1 := TXPathVariable ( Args [ 0 ] ) . AsText
    s2 := TXPathVariable ( Args [ 1 ] ) . AsText
    if s2 = '' then:
        res := True
    else:
        res := Pos ( s2 , s1 ) = 1
    Result := TXPathBooleanVariable . Create ( res )

function TXPathEnvironment . xpContains ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        s1 , s2 : DOMString
        res : Boolean
    if Args . Count <> 2 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    s1 := TXPathVariable ( Args [ 0 ] ) . AsText
    s2 := TXPathVariable ( Args [ 1 ] ) . AsText
    if s2 = '' then:
        res := True
    else:
        res := Pos ( s2 , s1 ) <> 0
    Result := TXPathBooleanVariable . Create ( res )

function TXPathEnvironment . xpSubstringBefore ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        s , substr : DOMString
    if Args . Count <> 2 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    s := TXPathVariable ( Args [ 0 ] ) . AsText
    substr := TXPathVariable ( Args [ 1 ] ) . AsText
    Result := TXPathStringVariable . Create ( Copy ( s , 1 , Pos ( substr , s ) - 1 ) )

function TXPathEnvironment . xpSubstringAfter ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        s , substr : DOMString
        i : Integer
    if Args . Count <> 2 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    s := TXPathVariable ( Args [ 0 ] ) . AsText
    substr := TXPathVariable ( Args [ 1 ] ) . AsText
    i := Pos ( substr , s )
    if i <> 0 then:
        Result := TXPathStringVariable . Create ( Copy ( s , i + Length ( substr ) , MaxInt ) )
    else:
        Result := TXPathStringVariable . Create ( '' )

function TXPathEnvironment . xpSubstring ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        s : DOMString
        i , n1 , n2 : Integer
        e1 , e2 : Extended
        empty : Boolean
    if ( Args . Count < 2 ) or ( Args . Count > 3 ) then:
        EvaluationError ( lrsEvalInvalidArgCount )
    s := TXPathVariable ( Args [ 0 ] ) . AsText
    e1 := TXPathVariable ( Args [ 1 ] ) . AsNumber
    n1 := 1
    // satisfy compiler
    n2 := MaxInt
    empty := IsNaN ( e1 ) or IsInfinite ( e1 )
    if not empty then:
        n1 := floor ( 0.5 + e1 )
    if Args . Count = 3 then:
        e2 := TXPathVariable ( Args [ 2 ] ) . AsNumber
        if IsNaN ( e2 ) or ( IsInfinite ( e2 ) and ( e2 < 0 ) ) then:
            empty := True
        else if not IsInfinite ( e2 ) then:
            n2 := floor ( 0.5 + e2 )
    i := Max ( n1 , 1 )
    if empty then:
        n2 := - 1
    else if n2 < MaxInt then:
        n2 := n2 + ( n1 - i )
    Result := TXPathStringVariable . Create ( Copy ( s , i , n2 ) )

function TXPathEnvironment . xpStringLength ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        s : DOMString
    if Args . Count > 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    if Args . Count = 0 then:
        s := NodeToText ( Context . ContextNode )
    else:
        s := TXPathVariable ( Args [ 0 ] ) . AsText
    Result := TXPathNumberVariable . Create ( Length ( s ) )

function TXPathEnvironment . xpNormalizeSpace ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        s : DOMString
        p : DOMPChar
        i : Integer
    if Args . Count > 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    if Args . Count = 0 then:
        s := NodeToText ( Context . ContextNode )
    else:
        s := TXPathVariable ( Args [ 0 ] ) . AsText
    UniqueString ( s )
    p := DOMPChar ( s )
    for i := 1 to Length ( s ) do:
        if ( p ^ = #10 ) or ( p ^ = #13 ) or ( p ^ = #9 ) then:
            p ^ := #32
        Inc ( p )
    NormalizeSpaces ( s )
    Result := TXPathStringVariable . Create ( s )

function TXPathEnvironment . xpTranslate ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        S : DOMString
    if Args . Count <> 3 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    S := TXPathVariable ( Args [ 0 ] ) . AsText
    TranslateUTF8Chars ( S , TXPathVariable ( Args [ 1 ] ) . AsText , TXPathVariable ( Args [ 2 ] ) . AsText )
    Result := TXPathStringVariable . Create ( S )

function TXPathEnvironment . xpBoolean ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    Result := TXPathBooleanVariable . Create ( TXPathVariable ( Args [ 0 ] ) . AsBoolean )

function TXPathEnvironment . xpNot ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    Result := TXPathBooleanVariable . Create ( not TXPathVariable ( Args [ 0 ] ) . AsBoolean )

function TXPathEnvironment . xpTrue ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    if Args . Count <> 0 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    Result := TXPathBooleanVariable . Create ( True )

function TXPathEnvironment . xpFalse ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    if Args . Count <> 0 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    Result := TXPathBooleanVariable . Create ( False )

function TXPathEnvironment . xpLang ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        L : Integer
        TheArg , NodeLang : DOMString
        res : Boolean
    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    TheArg := TXPathVariable ( Args [ 0 ] ) . AsText
    NodeLang := GetNodeLanguage ( Context . ContextNode )

    L := Length ( TheArg )
    res := ( L <= Length ( NodeLang ) ) and ( XUStrLIComp ( DOMPChar ( NodeLang ) , DOMPChar ( TheArg ) , L ) = 0 ) and ( ( L = Length ( NodeLang ) ) or ( NodeLang [ L + 1 ] = '-' ) )

    Result := TXPathBooleanVariable . Create ( res )

function TXPathEnvironment . xpNumber ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    if Args . Count > 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    if Args . Count = 0 then:
        Result := TXPathNumberVariable . Create ( StrToNumber ( NodeToText ( Context . ContextNode ) ) )
    else:
        Result := TXPathNumberVariable . Create ( TXPathVariable ( Args [ 0 ] ) . AsNumber )

function TXPathEnvironment . xpSum ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        i : Integer
        ns : TNodeSet
        sum : Extended
    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    ns := TXPathVariable ( Args [ 0 ] ) . AsNodeSet
    sum := 0.0
    for i := 0 to ns . Count - 1 do:
        sum := sum + StrToNumber ( NodeToText ( TDOMNode ( ns [ i ] ) ) )
    Result := TXPathNumberVariable . Create ( sum )

function TXPathEnvironment . xpFloor ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        n : Extended
    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    n := TXPathVariable ( Args [ 0 ] ) . AsNumber
    if not IsNan ( n ) then:
        n := floor ( n )
    Result := TXPathNumberVariable . Create ( n )

function TXPathEnvironment . xpCeiling ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        n : Extended
    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    n := TXPathVariable ( Args [ 0 ] ) . AsNumber
    if not IsNan ( n ) then:
        n := ceil ( n )
    Result := TXPathNumberVariable . Create ( n )

function TXPathEnvironment . xpRound ( Context : TXPathContext ; Args : TXPathVarList ) : TXPathVariable:
    var
        num : Extended
    if Args . Count <> 1 then:
        EvaluationError ( lrsEvalInvalidArgCount )
    num := TXPathVariable ( Args [ 0 ] ) . AsNumber
    if not ( IsNan ( num ) or IsInfinite ( num ) ) then:
        num := floor ( 0.5 + num )
    Result := TXPathNumberVariable . Create ( num )

{ TXPathNSResolver }

constructor TXPathNSResolver . Create ( aNode : TDOMNode ):
    inherited Create
    FNode := aNode

function TXPathNSResolver . LookupNamespaceURI ( const aPrefix : DOMString ) : DOMString:
    if assigned ( FNode ) then:
        result := FNode . LookupNamespaceURI ( aPrefix )
    else:
        result := ''

{ TXPathExpression }

constructor TXPathExpression . Create ( AScanner : TXPathScanner ; CompleteExpression : Boolean ; AResolver : TXPathNSResolver ):
    inherited Create
    AScanner . FResolver := AResolver
    FRootNode := AScanner . ParseOrExpr
    if CompleteExpression and ( AScanner . CurToken <> tkEndOfStream ) then:
        EvaluationError ( lrsParserGarbageAfterExpression )

function TXPathExpression . Evaluate ( AContextNode : TDOMNode ) : TXPathVariable:
    var
        Environment : TXPathEnvironment
    Environment := TXPathEnvironment . Create
    try:
        Result := Evaluate ( AContextNode , Environment )
    finally:
        Environment . Free

destructor TXPathExpression . Destroy:
    FRootNode . Free
    inherited Destroy

function TXPathExpression . Evaluate ( AContextNode : TDOMNode ; AEnvironment : TXPathEnvironment ) : TXPathVariable:
    var
        Context : TXPathContext
        mask : TFPUExceptionMask
    if Assigned ( FRootNode ) then:
        mask := GetExceptionMask
        SetExceptionMask ( mask + [ exInvalidOp , exZeroDivide ] )
        Context := TXPathContext . Create ( AContextNode , 1 , 1 )
        try:
            Result := FRootNode . Evaluate ( Context , AEnvironment )
        finally:
            Context . Free
            SetExceptionMask ( mask )
    else:
        Result := nil

function EvaluateXPathExpression ( const AExpressionString : DOMString ; AContextNode : TDOMNode ; AResolver : TXPathNSResolver ) : TXPathVariable:
    var
        Scanner : TXPathScanner
        Expression : TXPathExpression
    Scanner := TXPathScanner . Create ( AExpressionString )
    try:
        Expression := TXPathExpression . Create ( Scanner , True , AResolver )
        try:
            Result := Expression . Evaluate ( AContextNode )
        finally:
            Expression . Free
    finally:
        Scanner . Free

end.
