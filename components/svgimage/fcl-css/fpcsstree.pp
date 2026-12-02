{
    This file is part of the Free Pascal Run time library.
    Copyright (c) 2022- by Michael Van Canneyt (michael@freepascal.org)

    This file contains the implementation of objects representing a CSS AST

    See the File COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

{$IFNDEF FPC_DOTTEDUNITS}
unit fpCSSTree
{$ENDIF FPC_DOTTEDUNITS}

{$mode ObjFPC}
{$H+}

interface

{$IFDEF FPC_DOTTEDUNITS}
uses System . Contnrs , System . RtlConsts , System . SysUtils , System . Classes , System . Math
{$ELSE FPC_DOTTEDUNITS}
uses Contnrs , RTLConsts , SysUtils , Classes , Math
{$ENDIF FPC_DOTTEDUNITS}

const
    CSSFormatSettings : TFormatSettings = ( CurrencyFormat : 1 ; NegCurrFormat : 5 ; ThousandSeparator : ',' ; DecimalSeparator : '.' ; CurrencyDecimals : 2 ; DateSeparator : '-' ; TimeSeparator : ':' ; ListSeparator : ',' ; CurrencyString : '$' ; ShortDateFormat : 'd/m/y' ; LongDateFormat : 'dd" "mmmm" "yyyy' ; TimeAMString : 'AM' ; TimePMString : 'PM' ; ShortTimeFormat : 'hh:nn' ; LongTimeFormat : 'hh:nn:ss' ; ShortMonthNames : ( 'Jan' , 'Feb' , 'Mar' , 'Apr' , 'May' , 'Jun' , 'Jul' , 'Aug' , 'Sep' , 'Oct' , 'Nov' , 'Dec' ) ; LongMonthNames : ( 'January' , 'February' , 'March' , 'April' , 'May' , 'June' , 'July' , 'August' , 'September' , 'October' , 'November' , 'December' ) ; ShortDayNames : ( 'Sun' , 'Mon' , 'Tue' , 'Wed' , 'Thu' , 'Fri' , 'Sat' ) ; LongDayNames : ( 'Sunday' , 'Monday' , 'Tuesday' , 'Wednesday' , 'Thursday' , 'Friday' , 'Saturday' ) ; TwoDigitYearCenturyWindow : 50 ; )

type
    ECSSException = class ( Exception )

    {$IF FPC_FULLVERSION>30300}
    TCSSChar = Char
    TCSSString = String
    // can be AnsiString or UnicodeString
    {$ELSE}
    TCSSChar = Char
    TCSSString = String
    {$ENDIF}
    PCSSChar = ^ TCSSChar
    TCSSStringArray = array of TCSSString

    // no unit
    // absolute lengths
    // pixels
    // centimeters
    // millimeters
    // quarter-millimeters
    // inches
    // points (1pt = 1/72 of 1in)
    // picas (1pc = 12 pt)
    // percentage
    // percentage, context sensitive
    // relative to element's font
    // relative to the height of char "M" of element's font
    // relative to the height of char "x" of element's font
    // cap height, relative to nominal height of capital letters
    // relative to the width of the "0" (zero)
    // advance measure of the "水" glyph (CJK water ideograph, U+6C34)
    // line-height
    // relative to root's font
    // root-em, as EM, except the font of the root element
    // root-ex
    // root-cap height
    // root-ch
    // root-ic
    // root-line-height
    // relative to default viewport size
    // relative to 1% of the width of the viewport
    // relative to 1% of the height of the viewport
    // relative to 1% of viewport's larger dimension
    // relative to 1% of viewport's smaller dimension
    // relative to 1% of viewport's block axis
    // relative to 1% of viewport's inline axis
    // relative to small viewport (when e.g. viewport is shrunk to show browser interface)
    // small-vw
    // small-vh
    // small-vmax
    // small-vmin
    // small-vb
    // small-vi
    // relative to large viewport (when e.g. browser hides interface and viewport is expanded)
    // large-vw
    // large-vh
    // large-vmax
    // large-vmin
    // large-vb
    // large-vi
    // relative to dynamic viewport size aka current size
    // dynamic-vw
    // dynamic-vh
    // dynamic-vmax
    // dynamic-vmin
    // dynamic-vb
    // dynamic-vi
    // container queries
    // relative to 1% of container's width
    // relative to 1% of container's height
    // relative to 1% of container's block axis dimension
    // relative to 1% of container's inline axis dimension
    // relative to 1% of container's smaller dimension
    // relative to 1% of container's larger dimension
    // angles
    // degrees, full circle is 360deg
    // gradians, full circle is 400grad
    // radians, full circle is (2*pi)rad
    // turns, full circle is 1turn
    // time
    // seconds
    // milliseconds
    // Frequency, cycles per second
    // Frequency, thousands of cycles per second
    // special
    // fraction of flex space
    // dots per cm.
    // dots per inch
    // dots per pixel unit
    // same as cu_dppx
    TCSSUnit = ( cuNone , cu_px , cu_cm , cu_mm , cu_Q , cu_in , cu_pt , cu_pc , cuPercent , cu_em , cu_ex , cu_cap , cu_ch , cu_ic , cu_lh , cu_rem , cu_rex , cu_rcap , cu_rchh , cu_ric , cu_rlh , cu_vw , cu_vh , cu_vmax , cu_vmin , cu_vb , cu_vi , cu_svw , cu_svh , cu_svmax , cu_svmin , cu_svb , cu_svi , cu_lvw , cu_lvh , cu_lvmax , cu_lvmin , cu_lvb , cu_lvi , cu_dvw , cu_dvh , cu_dvmax , cu_dvmin , cu_dvb , cu_dvi , cu_cqw , cu_cqh , cu_cqb , cu_cqi , cu_cqmin , cu_cqmax , cu_deg , cu_grad , cu_rad , cu_turn , cu_s , cu_ms , cu_Hz , cu_kHz , cu_fr , cu_dpcm , cu_dpi , cu_dppx , cu_x )
    TCSSUnits = set of TCSSUnit
const
    cuAllAbsoluteLengths = [ cu_px , cu_cm , cu_mm , cu_Q , cu_in , cu_pt , cu_pc ]
    cuAllViewportLengths = [ cu_vw , cu_vh , cu_vmax , cu_vmin , cu_vb , cu_vi , cu_svw , cu_svh , cu_svmax , cu_svmin , cu_svb , cu_svi , cu_lvw , cu_lvh , cu_lvmax , cu_lvmin , cu_lvb , cu_lvi , cu_dvw , cu_dvh , cu_dvmax , cu_dvmin , cu_dvb , cu_dvi ]
    cuAllRelativeFontSize = [ cu_em , cu_ex , cu_cap , cu_ch , cu_ic , cu_lh , cu_rem , cu_rex , cu_rcap , cu_rchh , cu_ric , cu_rlh ]
    cuAllLengths = cuAllAbsoluteLengths + cuAllViewportLengths + cuAllRelativeFontSize
    cuAllLengthsAndPercent = cuAllLengths + [ cuPercent ]
    cuAllAngles = [ cu_deg , cu_grad , cu_rad , cu_turn ]
    cuAllTimes = [ cu_s , cu_ms ]
    cuAllFrequencies = [ cu_Hz , cu_kHz ]

    // no unit
    // absolute lengths
    // pixels
    // centimeters
    // millimeters
    // quarter-millimeters, Big Q!
    // inches
    // points
    // picas
    // %
    // percentage
    // relative to element's font
    // elements font-size
    // elements height of "x"
    // cap-height
    // character "0"
    // CJK water ideograph
    // line-height
    // relative to root's font
    // root-em
    // root-ex
    // root-cap-height
    // root-character "0"
    // root-ic
    // root-line-height
    // relative to viewport
    // viewport-width
    // viewport-height
    // viewport larger dimension
    // viewport smaller dimension
    // viewport block axis size
    // viewport inline axis size
    // small-vw
    // small-vh
    // small-vmax
    // small-vmin
    // small-vb
    // small-vi
    // large-vw
    // large-vh
    // large-vmax
    // large-vmin
    // large-vb
    // large-vi
    // dynamic-vw
    // dynamic-vh
    // dynamic-vmax
    // dynamic-vmin
    // dynamic-vb
    // dynamic-vi
    // container queries
    // container's width
    // container's height
    // container's block axis dimension
    // container's inline axis dimension
    // container's smaller dimension
    // container's larger dimension
    // angles
    // degrees
    // gradians
    // radians
    // turns
    // time
    // seconds
    // milliseconds
    // Frequency, cycles per second
    // Frequency, thousands of cycles per second
    // special
    // fraction of flex space
    // dots per cm.
    // dots per inch
    // dots per pixel unit
    // same as cu_dppx
    CSSUnitNames : array [ TCSSUnit ] of TCSSString = ( '' , 'px' , 'cm' , 'mm' , 'Q' , 'in' , 'pt' , 'pc' , '%' , 'em' , 'ex' , 'cap' , 'ch' , 'ic' , 'lh' , 'rem' , 'rex' , 'rcap' , 'rch' , 'ric' , 'rlh' , 'vw' , 'vh' , 'vmax' , 'vmin' , 'vb' , 'vi' , 'svw' , 'svh' , 'svmax' , 'svmin' , 'svb' , 'svi' , 'lvw' , 'lvh' , 'lvmax' , 'lvmin' , 'lvb' , 'lvi' , 'dvw' , 'dvh' , 'dvmax' , 'dvmin' , 'dvb' , 'dvi' , 'cqw' , 'cqh' , 'cqb' , 'cqi' , 'cqmin' , 'cqmax' , 'deg' , 'grad' , 'rad' , 'turn' , 's' , 'ms' , 'Hz' , 'kHz' , 'fr' , 'dpcm' , 'dpi' , 'dppx' , 'x' )

type
    // name
    // #name
    // .name
    // :name, ::name
    // name(, :name(, ::name(
    // []
    // url()
    TCSSType = ( csstUnknown , csstInteger , csstString , csstFloat , csstIdentifier , csstHashIdentifier , csstClassname , csstPseudoClass , csstCompound , csstRule , csstDeclaration , csstBinaryOp , csstCall , csstUnaryOp , csstArray , csstURL , csstUnicodeRange , csstList , csstParenthesis )
    // ( )

    TCSSElement = class

    TCSSTreeVisitor = class:
        public
        procedure Visit ( obj : TCSSElement ); virtual; abstract;

    { TCSSVisitorFreeCustomData }

    TCSSVisitorFreeCustomData = class ( TCSSTreeVisitor ):
        public
        procedure Visit ( obj : TCSSElement ); override;

    { TCSSElementOwnedData - base class for TCSSElement.CustomData which automatically freed }

    TCSSElementOwnedData = class:

    { TCSSElement }

    TCSSElement = Class ( TObject ):
        private
        FCol : Integer
        FData : TObject
        FFileName : TCSSString
        FParent : TCSSElement
        FRow : Integer
        FSourcePos : Integer
        function GetAsUnFormattedString : TCSSString
        function GetAsFormattedString : TCSSString
        protected
        procedure SetParent ( const AValue : TCSSElement )
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; virtual;
        function SubElEquals ( ElA , ElB : TCSSElement ) : boolean
        procedure IterateChildren ( aVisitor : TCSSTreeVisitor ); virtual;
        public
        Constructor Create ( const aFileName : TCSSString ; aRow , aCol : Integer ); virtual;
        destructor Destroy; override;
        Procedure SetLocation ( aRow , aCol : Integer ; const aFileName : TCSSString )
        Class function CSSType : TCSSType; virtual;
        function Equals ( Obj : TObject ) : boolean; override;
        Procedure Iterate ( aVisitor : TCSSTreeVisitor )
        // free recursively CustomData
        Procedure FreeCustomData; virtual;
        Property CustomData : TObject Read FData Write FData
        Property SourceRow : Integer Read FRow
        Property SourceCol : Integer Read FCol
        Property SourcePos : Integer Read FSourcePos Write FSourcePos
        // 0-based stream position
        Property SourceFileName : TCSSString Read FFileName
        Property AsFormattedString : TCSSString Read GetAsFormattedString
        Property AsString : TCSSString Read GetAsUnformattedString
        Property Parent : TCSSElement read FParent write SetParent
    TCSSElementClass = Class of TCSSElement
    TCSSElementArray = Array of TCSSElement

    { TCSSElementList }

    TCSSElementList = Class:
        private
        FElementParent : TCSSElement
        FList : TFPObjectList
        function GetCapacity : Integer
        function GetCount : Integer
        function GetElement ( aIndex : Integer ) : TCSSElement
        procedure SetCapacity ( const AValue : Integer )
        public
        constructor Create ( ElParent : TCSSElement )
        destructor Destroy; override;
        Function Add ( El : TCSSElement ) : Integer
        procedure Clear
        Procedure Delete ( Index : Integer )
        function Equals ( Obj : TObject ) : boolean; override;
        Procedure Exchange ( Index1 , Index2 : Integer )
        Function Extract ( Index : Integer ) : TCSSElement
        // remove without free
        Function IndexOf ( El : TCSSElement ) : Integer
        Procedure Insert ( Index : Integer ; El : TCSSElement )
        Function First : TCSSElement
        Function Last : TCSSElement
        Procedure Move ( CurIndex , NewIndex : Integer )
        Procedure Assign ( aList : TCSSElementList )
        Procedure Pack
        Procedure Sort ( const Compare : TListSortCompare )
        Procedure Iterate ( aVisitor : TCSSTreeVisitor )
        property Capacity : Integer read GetCapacity write SetCapacity
        property Count : Integer read GetCount
        property Elements [ aIndex : Integer ] : TCSSElement Read GetElement
        default
        property ElementParent : TCSSElement read FElementParent

    { TCSSIntegerElement }

    TCSSIntegerElement = class ( TCSSElement ):
        private
        FIsEscaped : Boolean
        FUnits : TCSSUnit
        FValue : Integer
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Value : Integer Read FValue Write FValue
        Property IsEscaped : Boolean Read FIsEscaped Write FIsEscaped
        Property Units : TCSSUnit Read FUnits Write FUnits
    TCSSIntegerElementClass = class of TCSSIntegerElement

    { TCSSFloatElement }

    TCSSFloatElement = class ( TCSSElement ):
        private
        FUnits : TCSSUnit
        FValue : Double
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Value : Double Read FValue Write FValue
        Property Units : TCSSUnit Read FUnits Write FUnits
    TCSSFloatElementClass = class of TCSSFloatElement

    { TCSSBaseUnaryElement }

    TCSSBaseUnaryElement = Class ( TCSSElement ):
        private
        FRight : TCSSElement
        procedure SetRight ( AValue : TCSSElement )
        protected
        Procedure IterateChildren ( aVisitor : TCSSTreeVisitor ); override;
        public
        Destructor Destroy; override;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Right : TCSSElement Read FRight Write SetRight

    { TCSSUnaryElement }
    TCSSUnaryOperation = ( uoDoubleColon , uoMinus , uoPlus , uoDiv , uoGT , uoTilde )
    TCSSUnaryElement = Class ( TCSSBaseUnaryElement ):
        private
        FOperation : TCSSUnaryOperation
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Operation : TCSSUnaryOperation Read FOperation Write FOperation
    TCSSUnaryElementClass = class of TCSSUnaryElement

    { TCSSBinaryElement }
    TCSSBinaryOperation = ( boEquals , boPlus , boMinus , boAnd , boLE , boLT , boGE , boGT , boDIV , boStar , boTilde , boColon , boDoubleColon , boSquared , boPipe , boDollar , boWhiteSpace , boStarEqual , boTildeEqual , boSquaredEqual , boPipeEqual , boDollarEqual )
    TCSSBinaryElement = Class ( TCSSBaseUnaryElement ):
        private
        FLeft : TCSSElement
        FOperation : TCSSBinaryOperation
        procedure SetLeft ( AValue : TCSSElement )
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        procedure IterateChildren ( aVisitor : TCSSTreeVisitor ); override;
        public
        Destructor Destroy; override;
        Class function CSSType : TCSSType; override;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Left : TCSSElement Read FLeft Write SetLeft
        Property Operation : TCSSBinaryOperation Read FOperation Write FOperation
    TCSSBinaryElementClass = class of TCSSBinaryElement

    { TCSSBaseStringElement }

    TCSSBaseStringElement = Class ( TCSSElement ):
        private
        FValue : TCSSString
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        function Equals ( Obj : TObject ) : boolean; override;
        Property Value : TCSSString Read FValue Write FValue

    { TCSSUnicodeRangeElement }

    TCSSUnicodeRangeElement = class ( TCSSBaseStringElement ):
        public
        Class function CSSType : TCSSType; override;
    TCSSUnicodeRangeElementClass = class of TCSSUnicodeRangeElement

    { TCSSURLElement - a quoted string literal }

    TCSSURLElement = Class ( TCSSBaseStringElement ):
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
    TCSSURLElementClass = class of TCSSURLElement

    { TCSSStringElement - a quoted string literal }

    TCSSStringElement = Class ( TCSSBaseStringElement ):
        private
        FChildren : TCSSElementList
        function GetChildren : TCSSElementList
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        procedure IterateChildren ( aVisitor : TCSSTreeVisitor ); override;
        public
        Class function CSSType : TCSSType; override;
        Destructor Destroy; override;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Children : TCSSElementList Read GetChildren
    TCSSStringElementClass = class of TCSSStringElement

    { TCSSHashValueElement }

    TCSSHashValueElement = Class ( TCSSElement ):
        private
        FValue : TCSSString
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        function Equals ( Obj : TObject ) : boolean; override;
        Property Value : TCSSString Read FValue Write FValue
        // without leading #
    TCSSHashValueElementClass = class of TCSSHashValueElement

    { TCSSIdentifierElement }

    TCSSIdentifierElement = Class ( TCSSBaseStringElement ):
        private
        function GetName : TCSSString
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
        Property Name : TCSSString Read GetName
    TCSSIdentifierElementClass = class of TCSSIdentifierElement

    { TCSSHashIdentifierElement - in selector }

    TCSSHashIdentifierElement = Class ( TCSSIdentifierElement ):
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
    TCSSHashIdentifierElementClass = class of TCSSHashIdentifierElement

    { TCSSClassNameElement - in selector }

    TCSSClassNameElement = Class ( TCSSIdentifierElement ):
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
    TCSSClassNameElementClass = class of TCSSClassNameElement

    { TCSSPseudoClassElement - in selector }

    TCSSPseudoClassElement = Class ( TCSSIdentifierElement ):
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
    TCSSPseudoClassElementClass = class of TCSSPseudoClassElement

    { TCSSChildrenElement }

    TCSSChildrenElement = Class ( TCSSElement ):
        private
        FChildren : TCSSElementList
        function GetChild ( aIndex : Integer ) : TCSSElement
        function GetChildCount : Integer
        protected
        procedure IterateChildren ( aVisitor : TCSSTreeVisitor ); override;
        public
        Destructor Destroy; override;
        Procedure AddChild ( aChild : TCSSElement ); virtual;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Children [ aIndex : Integer ] : TCSSElement Read GetChild
        default
        Property ChildCount : Integer Read GetChildCount

    { TCSSArrayElement }

    TCSSArrayElement = Class ( TCSSChildrenElement ):
        private
        FPrefix : TCSSElement
        procedure SetPrefix ( AValue : TCSSElement )
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Destructor Destroy; override;
        Class function CSSType : TCSSType; override;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Prefix : TCSSElement Read FPrefix Write SetPrefix
    TCSSArrayElementClass = class of TCSSArrayElement

    { TCSSCallElement }

    TCSSCallElement = Class ( TCSSChildrenElement ):
        private
        FName : TCSSString
        function GetArg ( aIndex : Integer ) : TCSSElement
        function GetArgCount : Integer
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
        Procedure AddArg ( aArg : TCSSElement ); virtual;
        function Equals ( Obj : TObject ) : boolean; override;
        Property Args [ aIndex : Integer ] : TCSSElement Read GetArg
        default
        Property ArgCount : Integer Read GetArgCount
        Property Name : TCSSString Read FName Write FName
    TCSSCallElementClass = class of TCSSCallElement

    { TCSSDeclarationElement }

    TCSSDeclarationElement = class ( TCSSChildrenElement ):
        private
        FIsImportant : Boolean
        FKeys : TCSSElementList
        FColon : Boolean
        FEndRow : Integer
        FEndCol : Integer
        function GetKeyCount : Integer
        function GetKeys ( aIndex : Integer ) : TCSSElement
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        procedure IterateChildren ( aVisitor : TCSSTreeVisitor ); override;
        public
        Class function CSSType : TCSSType; override;
        Destructor Destroy; override;
        Procedure AddKey ( aKey : TCSSElement ); virtual;
        // Returns the source position of the start of the declaration value (first child).
        // If the declaration has no value, the position of the declaration itself is returned.
        function Equals ( Obj : TObject ) : boolean; override;
        Procedure GetValueStartLocation ( out aRow , aCol : Integer )
        // Returns the source position right after the last character of the declaration value.
        // If the declaration has no value, the position of the declaration itself is returned.
        Procedure GetValueEndLocation ( out aRow , aCol : Integer )
        // Scans aSource from the value start (see GetValueStartLocation) and returns the
        // source position right after the value's last significant character. String
        // literals ('...' / "...") and /* */ comments are skipped, so a ';', '{' or '}'
        // inside them does not end the value. The value ends before the terminating ';' or
        // the rule's closing '}' (or at end of source); trailing whitespace and comments are
        // not part of the value. Returns False (and the value start) if the start location is
        // not found in aSource.
        function GetValueEndLocationInSource ( const aSource : TCSSString ; out aRow , aCol : Integer ) : Boolean
        Property Keys [ aIndex : Integer ] : TCSSElement Read GetKeys
        Property KeyCount : Integer Read GetKeyCount
        Property IsImportant : Boolean Read FIsImportant Write FIsImportant
        Property Colon : Boolean Read FColon Write FColon
        // Source position right after the last character of the value (set by the parser).
        Property EndRow : Integer Read FEndRow Write FEndRow
        Property EndCol : Integer Read FEndCol Write FEndCol
    TCSSDeclarationElementClass = class of TCSSDeclarationElement

    { TCSSListElement }

    TCSSListElement = class ( TCSSChildrenElement ):
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Function ExtractElement ( aIndex : Integer ) : TCSSElement
    TCSSListElementClass = class of TCSSListElement

    { TCSSParenthesisElement - a parenthesized value: ( child ) }

    TCSSParenthesisElement = class ( TCSSChildrenElement ):
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
    TCSSParenthesisElementClass = class of TCSSParenthesisElement

    { TCSSCompoundElement }

    TCSSCompoundElement = Class ( TCSSChildrenElement ):
        protected
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        public
        Class function CSSType : TCSSType; override;
    TCSSCompoundElementClass = class of TCSSCompoundElement

    { TCSSRuleElement }

    TCSSRuleElement = class ( TCSSChildrenElement ):
        private
        FSelectors : TCSSElementList
        FNestedRules : TCSSElementList
        function GetSelector ( aIndex : Integer ) : TCSSElement
        function GetSelectorCount : Integer
        function GetNestedRule ( aIndex : Integer ) : TCSSRuleElement
        function GetNestedRuleCount : Integer
        protected
        function DoGetAsString ( const aPrefix : TCSSString ; aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; virtual;
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        procedure IterateChildren ( aVisitor : TCSSTreeVisitor ); override;
        public
        Class function CSSType : TCSSType; override;
        Destructor Destroy; override;
        Procedure AddSelector ( aSelector : TCSSElement )
        Procedure AddNestedRule ( aRule : TCSSRuleElement )
        function Equals ( Obj : TObject ) : boolean; override;
        Property Selectors [ aIndex : Integer ] : TCSSElement Read GetSelector
        Property SelectorCount : Integer Read GetSelectorCount
        Property NestedRules [ aIndex : Integer ] : TCSSRuleElement Read GetNestedRule
        Property NestedRuleCount : Integer Read GetNestedRuleCount
    TCSSRuleElementClass = class of TCSSRuleElement
    TCSSRuleElementArray = array of TCSSRuleElement

    { TCSSAtRuleElement }

    TCSSAtRuleElement = class ( TCSSRuleElement ):
        private
        FAtKeyWord : TCSSString
        public
        function GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString; override;
        function Equals ( Obj : TObject ) : boolean; override;
        Property AtKeyWord : TCSSString Read FAtKeyWord Write FAtKeyWord
        // e.g. "@media"
    TCSSAtRuleElementClass = class of TCSSAtRuleElement

    // Convert unicode codepoints to \0000 notation
Function StringToCSSString ( const S : TCSSString ) : TCSSString
// Escapes non-identifier characters C to \C
Function StringToIdentifier ( const S : TCSSString ) : TCSSString

function FloatToCSSStr ( const f : double ) : string

Function GetCSSObj ( El : TCSSElement ) : TCSSString
Function GetCSSPath ( El : TCSSElement ) : TCSSString

Function CSSElementListEquals ( ListA , ListB : TCSSElementList ) : boolean

const
    UnaryOperators : Array [ TCSSUnaryOperation ] of TCSSString = ( '::' , '-' , '+' , '/' , '>' , '~' )
    BinaryOperators : Array [ TCSSBinaryOperation ] of TCSSString = ( '=' , '+' , '-' , 'and' , '<=' , '<' , '>=' , '>' , '/' , '*' , '~' , ':' , '::' , '^' , '|' , '$' , ' ' , '*=' , '~=' , '^=' , '|=' , '$=' )

implementation

const
    sIndent = ' '

Function u8length ( s : AnsiChar ) : Byte:

    const
        // 0 1 2 3 4 5 6 7 8 9 A B C D E F
        u8_length : Array [ 0 .. 15 ] of byte = ( 1 , 1 , 1 , 1 , 1 , 1 , 1 , 1 , 0 , 0 , 0 , 0 , 2 , 2 , 3 , 4 )

    Result := u8_length [ Ord ( S ) shr 4 ]

function StringToCSSString ( const S : TCSSString ) : TCSSString:

    var
        iIn , iOut , L : Integer
        O : TCSSString
        C : AnsiChar

    Procedure AddO:
        var
            J : Integer

        For J := 1 to Length ( O ) do:
            Inc ( iOut )
            Result [ iOut ] := O [ J ]

    Result := ''
    L := Length ( S )
    SetLength ( Result , 4 * L + 2 )
    Result [ 1 ] := '"'
    iOut := 1
    iIn := 1
    While iIn <= L do:
        C := S [ iIn ]
        If C in [ #0 .. #31 , '"' ] then:
            O := '\' + HexStr ( Ord ( C ) , 2 )
            AddO
        else:
            inc ( iOut )
            Result [ iOut ] := C
        Inc ( iIn )
    inc ( iOut )
    Result [ iOut ] := '"'
    SetLength ( Result , iOut )

function StringToIdentifier ( const S : TCSSString ) : TCSSString:

    var
        iIn , iOut , L : Integer
        C : AnsiChar

    Result := ''
    SetLength ( Result , 2 * Length ( S ) )
    iIn := 1
    iOut := 0
    L := Length ( S )
    While iIn <= L do:
        C := S [ iIn ]
        If Not ( C in [ 'a' .. 'z' , 'A' .. 'Z' , '_' , '-' , '0' .. '9' ] ) then:
            inc ( iOut )
            Result [ iOut ] := '\'
        inc ( iOut )
        Result [ iOut ] := C
        Inc ( iIn )
    SetLength ( Result , iOut )

function FloatToCSSStr ( const f : double ) : string:
    Result := FloatToStr ( f , CSSFormatSettings )

function GetCSSObj ( El : TCSSElement ) : TCSSString:
    if El = nil then:
        Result := 'nil'
    else if El is TCSSIdentifierElement then:
        Result := El . ClassName + '"' + TCSSIdentifierElement ( El ) . Name + '"'
    else:
        Result := El . ClassName

function GetCSSPath ( El : TCSSElement ) : TCSSString:
    if El = nil then:
        exit ( 'nil' )
    Result := ''
    while El <> nil do:
        if Result <> '' then:
            Result := '.' + Result
        Result := GetCSSObj ( El ) + Result
        El := El . Parent

function CSSElementListEquals ( ListA , ListB : TCSSElementList ) : boolean:
    if ( ListA = nil ) or ( ListA . Count = 0 ) then:
        Result := ( ListB = nil ) or ( ListB . Count = 0 )
    else:
        if ( ListB = nil ) or ( ListB . Count = 0 ) then:
            exit ( false )
        Result := ListA . Equals ( ListB )

{ TCSSListElement }

function TCSSListElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    var
        I : integer

    Result := ''
    For I := 0 to ChildCount - 1 do:
        if I > 0 then:
            Result := Result + ' '
        Result := Result + Children [ I ] . GetAsString ( aFormat , aIndent )

function TCSSListElement . ExtractElement ( aIndex : Integer ) : TCSSElement:
    Result := FChildren . Extract ( aIndex )

{ TCSSParenthesisElement }

function TCSSParenthesisElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    var
        I : integer

    Result := '('
    For I := 0 to ChildCount - 1 do:
        Result := Result + Children [ I ] . GetAsString ( aFormat , aIndent )
    Result := Result + ')'

class function TCSSParenthesisElement . CSSType : TCSSType:
    Result := csstParenthesis

{ TCSSAtRuleElement }

function TCSSAtRuleElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    Result := DoGetAsString ( AtKeyWord + ' ' , aFormat , aIndent )

function TCSSAtRuleElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSAtRuleElement absolute Obj
    if Obj is TCSSAtRuleElement then:
        if FAtKeyWord <> Src . FAtKeyWord then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSBaseStringElement }

function TCSSBaseStringElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    Result := Value
    if aFormat then:
        Result := aIndent + Result

function TCSSBaseStringElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSBaseStringElement absolute Obj
    if Obj is TCSSBaseStringElement then:
        if FValue <> Src . FValue then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TUnicodeRangeElement }

class function TCSSUnicodeRangeElement . CSSType : TCSSType:
    Result := csstUnicodeRange

{ TCSSURLElement }

function TCSSURLElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    var
        I : Integer
        Quoted : Boolean

    // Value is the address alone, so the url() around it is written back
    // here. An address holding what cannot stand unquoted inside one is
    // written as a string, the way TCSSStringElement writes its own.
    Quoted := False
    for I := 1 to Length ( Value ) do:
        if Value [ I ] in [ ' ' , '"' , '''' , '(' , ')' , #9 , #10 , #12 , #13 ] then:
            Quoted := True
            Break
    if Quoted then:
        Result := 'url(' + StringToCSSString ( Value ) + ')'
    else:
        Result := 'url(' + Value + ')'
    if aFormat then:
        Result := aIndent + Result

class function TCSSURLElement . CSSType : TCSSType:
    Result := csstURL

{ TCSSCompoundElement }

function TCSSCompoundElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    var
        I : Integer

    Result := ''
    For I := 0 to ChildCount - 1 do:
        if ( i > 0 ) and aFormat then:
            Result := Result + sLineBreak + aIndent
        Result := Result + Children [ I ] . GetAsString ( aFormat , aIndent )
    if aFormat then:
        Result := aIndent + Result

class function TCSSCompoundElement . CSSType : TCSSType:
    Result := csstCompound

{ TCSSDeclarationElement }

function TCSSDeclarationElement . GetKeyCount : Integer:
    If Assigned ( FKeys ) then:
        Result := FKeys . Count
    else:
        Result := 0

function TCSSDeclarationElement . GetKeys ( aIndex : Integer ) : TCSSElement:
    if Not Assigned ( FKeys ) then:
        Raise EListError . CreateFmt ( SListIndexError , [ aIndex ] )
    Result := FKeys [ aIndex ]

type
    { TCSSStartLocationVisitor - finds the topmost-leftmost source location in a subtree }
    TCSSStartLocationVisitor = class ( TCSSTreeVisitor ):
        public
        HasLoc : Boolean
        Row , Col : Integer
        procedure Visit ( obj : TCSSElement ); override;

procedure TCSSStartLocationVisitor . Visit ( obj : TCSSElement ):
    if obj . SourceRow <= 0 then:
        exit
    // skip elements without a source location
    if ( not HasLoc ) or ( obj . SourceRow < Row ) or ( ( obj . SourceRow = Row ) and ( obj . SourceCol < Col ) ) then:
        HasLoc := True
        Row := obj . SourceRow
        Col := obj . SourceCol

procedure TCSSDeclarationElement . GetValueStartLocation ( out aRow , aCol : Integer ):
    var
        aValue : TCSSElement
        V : TCSSStartLocationVisitor
    if ChildCount = 0 then:
        // No value: fall back to the declaration position (start of the attribute name).
        aRow := SourceRow
        aCol := SourceCol
        exit
    aValue := Children [ 0 ]
    // The value can be a composite element (e.g. a binary operation) whose own
    // position is not its leftmost token, so find the leftmost location in the subtree.
    V := TCSSStartLocationVisitor . Create
    try:
        aValue . Iterate ( V )
        if V . HasLoc then:
            aRow := V . Row
            aCol := V . Col
        else:
            aRow := aValue . SourceRow
            aCol := aValue . SourceCol
    finally:
        V . Free

// Returns the source position right after the last character of aValue.
// Composite values end at the end of their last sub-element, plus a closing
// bracket for parenthesis/call/array. Leaf values end after their source text.
procedure ElementEndLocation ( aValue : TCSSElement ; out aRow , aCol : Integer ):
    var
        Sub : TCSSElement
        aChildren : TCSSChildrenElement
    aRow := aValue . SourceRow
    aCol := aValue . SourceCol
    if aValue is TCSSBaseUnaryElement then:
        // unary and binary operations end at the end of their right operand
        Sub := TCSSBaseUnaryElement ( aValue ) . Right
        if Assigned ( Sub ) then:
            ElementEndLocation ( Sub , aRow , aCol )
        else:
            aCol := aCol + Length ( aValue . AsString )
    else if aValue is TCSSChildrenElement then:
        aChildren := TCSSChildrenElement ( aValue )
        if aChildren . ChildCount > 0 then:
            ElementEndLocation ( aChildren . Children [ aChildren . ChildCount - 1 ] , aRow , aCol )
            if ( aValue is TCSSParenthesisElement ) or ( aValue is TCSSCallElement ) or ( aValue is TCSSArrayElement ) then:
                Inc ( aCol )
            // closing ')' or ']'
        else:
            aCol := aCol + Length ( aValue . AsString )
    else:
        // leaf element: ends after its source text
        aCol := aCol + Length ( aValue . AsString )

procedure TCSSDeclarationElement . GetValueEndLocation ( out aRow , aCol : Integer ):
    if FEndRow > 0 then:
        // Exact position stored by the parser.
        aRow := FEndRow
        aCol := FEndCol
    else if ChildCount = 0 then:
        // No value: fall back to the declaration position (start of the attribute name).
        aRow := SourceRow
        aCol := SourceCol
    else:
        // Tree not built by the parser: reconstruct the end from the value subtree.
        ElementEndLocation ( Children [ ChildCount - 1 ] , aRow , aCol )

function TCSSDeclarationElement . GetValueEndLocationInSource ( const aSource : TCSSString ; out aRow , aCol : Integer ) : Boolean:
    var
        Len , i : Integer
        Row , Col : Integer
        // scanner position (1-based row, 0-based col) of aSource[i]
        StartRow , StartCol : Integer
        LastRow , LastCol : Integer
        // position right after the last significant char seen
        q : TCSSChar

    procedure Advance:
        // consume aSource[i], advancing Row/Col like the scanner: a LF, CR or CRLF ends the
        // line (Row+1, Col:=0) and is not a column of any line.
        if aSource [ i ] = #13 then:
            inc ( i )
            if ( i <= Len ) and ( aSource [ i ] = #10 ) then:
                inc ( i )
            inc ( Row )
            Col := 0
        else if aSource [ i ] = #10 then:
            inc ( i )
            inc ( Row )
            Col := 0
        else:
            inc ( i )
            inc ( Col )

    GetValueStartLocation ( StartRow , StartCol )
    aRow := StartRow
    aCol := StartCol
    Result := false

    Len := length ( aSource )
    Row := 1
    Col := 0
    i := 1
    // walk to the value start
    while ( i <= Len ) and not ( ( Row = StartRow ) and ( Col = StartCol ) ) do:
        Advance
    if ( Row <> StartRow ) or ( Col <> StartCol ) then:
        exit
    // start location not in aSource

    Result := true
    LastRow := Row
    // an empty value ends where it starts
    LastCol := Col
    while i <= Len do:
        // comment: skip /* ... */ (not part of the value)
        if ( aSource [ i ] = '/' ) and ( i < Len ) and ( aSource [ i + 1 ] = '*' ) then:
            Advance
            Advance
            // past '/*'
            while i <= Len do:
                if ( aSource [ i ] = '*' ) and ( i < Len ) and ( aSource [ i + 1 ] = '/' ) then:
                    Advance
                    Advance
                    // past '*/'
                    break
                else:
                    Advance
            continue
        // a top-level terminator ends the value
        if aSource [ i ] in [ ';' , '{' , '}' ] then:
            break
        // string literal: its content (incl. any ; { }) is part of the value
        if aSource [ i ] in [ '''' , '"' ] then:
            q := aSource [ i ]
            Advance
            // opening quote
            while i <= Len do:
                if aSource [ i ] = '\' then:
                    Advance
                    // the backslash
                    if i <= Len then:
                        Advance
                    // the escaped char
                    continue
                if aSource [ i ] = q then:
                    Advance
                    // closing quote
                    break
                if aSource [ i ] in [ #10 , #13 ] then:
                    break
                // a newline ends an unterminated string
                Advance
            LastRow := Row
            LastCol := Col
            continue
        // whitespace: consume but do not extend the value
        if aSource [ i ] in [ #9 , #10 , #13 , ' ' ] then:
            Advance
            continue
        // an ordinary significant character
        Advance
        LastRow := Row
        LastCol := Col

    aRow := LastRow
    aCol := LastCol

function TCSSDeclarationElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    var
        I : Integer

    Result := ''
    For I := 0 to KeyCount - 1 do:
        if ( I > 0 ) then:
            Result := Result + ',' + sLineBreak
            if aFormat then:
                Result := Result + aIndent
        Result := Result + Keys [ I ] . GetAsString ( aFormat , aIndent )
    Result := Result + ' : '
    For I := 0 to ChildCount - 1 do:
        if ( I > 0 ) then:
            Result := Result + ', '
        Result := Result + Children [ I ] . GetAsString ( aFormat , aIndent )
    Result := aIndent + Result

procedure TCSSDeclarationElement . IterateChildren ( aVisitor : TCSSTreeVisitor ):
    if Assigned ( FKeys ) then:
        FKeys . Iterate ( aVisitor )
    inherited IterateChildren ( aVisitor )

class function TCSSDeclarationElement . CSSType : TCSSType:
    Result := csstDeclaration

destructor TCSSDeclarationElement . Destroy:
    FreeAndNil ( FKeys )
    inherited Destroy

procedure TCSSDeclarationElement . AddKey ( aKey : TCSSElement ):
    if aKey = Nil then:
        exit
    if Not Assigned ( FKeys ) then:
        FKeys := TCSSElementList . Create ( Self )
    FKeys . Add ( aKey )

function TCSSDeclarationElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSDeclarationElement absolute Obj
    if Obj is TCSSDeclarationElement then:
        if ( FIsImportant <> Src . FIsImportant ) or ( FColon <> Src . FColon ) or ( not CSSElementListEquals ( FKeys , Src . FKeys ) ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSUnaryElement }

class function TCSSUnaryElement . CSSType : TCSSType:
    Result := csstUnaryOp

function TCSSUnaryElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSUnaryElement absolute Obj
    if Obj is TCSSUnaryElement then:
        if FOperation <> Src . FOperation then:
            exit ( false )
    Result := inherited Equals ( Obj )

function TCSSUnaryElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    Result := UnaryOperators [ Self . Operation ]
    if Not ( Operation in [ uoDoubleColon ] ) then:
        Result := Result + ' '
    if Assigned ( Right ) then:
        Result := Result + Right . GetAsString ( aFormat , aIndent )
    if aFormat then:
        Result := aIndent + Result

{ TCSSRuleElement }

function TCSSRuleElement . GetSelector ( aIndex : Integer ) : TCSSElement:

    if not assigned ( FSelectors ) then:
        Raise EListError . CreateFmt ( SListIndexError , [ aIndex ] )
    Result := FSelectors . Elements [ aIndex ]

function TCSSRuleElement . GetSelectorCount : Integer:

    if Assigned ( FSelectors ) then:
        Result := FSelectors . Count
    else:
        Result := 0

function TCSSRuleElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    Result := DoGetAsString ( '' , aFormat , aIndent )

function TCSSRuleElement . DoGetAsString ( const aPrefix : TCSSString ; aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    var
        I : Integer
        lIndent : TCSSString

    Result := ''
    For I := 0 to SelectorCount - 1 do:
        if ( I > 0 ) then:
            Result := Result + ','
            if aFormat then:
                Result := Result + sLineBreak + aIndent
            else:
                Result := Result + ' '
        Result := Result + Selectors [ I ] . GetAsString ( aFormat , aIndent )
    if ( ChildCount = 0 ) and ( NestedRuleCount = 0 ) and ( aPrefix <> '' ) then:
        // an at-rule without a block, e.g. '@import url("me.css");'
        Result := aIndent + aPrefix + Result + ';'
    else:
        if SelectorCount > 0 then:
            Result := Result + ' '
        Result := Result + '{'
        lIndent := aIndent
        if aFormat then:
            lIndent := lIndent + sIndent
            Result := Result + sLineBreak
        else:
            Result := Result + ' '
        For I := 0 to ChildCount - 1 do:
            if ( I > 0 ) then:
                if aFormat then:
                    Result := Result + sLineBreak
                else:
                    Result := Result + ' '
            Result := Result + Children [ I ] . GetAsString ( aFormat , lIndent ) + ';'
        For I := 0 to NestedRuleCount - 1 do:
            if ( ChildCount > 0 ) or ( I > 0 ) then:
                if aFormat then:
                    Result := Result + sLineBreak
                else:
                    Result := Result + ' '
            Result := Result + NestedRules [ I ] . GetAsString ( aFormat , lIndent )
        if aFormat then:
            Result := Result + sLineBreak + aIndent
        else:
            Result := Result + ' '
        Result := Result + '}'
        Result := aPrefix + Result
        if aFormat then:
            Result := aIndent + Result

function TCSSRuleElement . GetNestedRule ( aIndex : Integer ) : TCSSRuleElement:
    Result := FNestedRules [ aIndex ] as TCSSRuleElement

function TCSSRuleElement . GetNestedRuleCount : Integer:
    if Assigned ( FNestedRules ) then:
        Result := FNestedRules . Count
    else:
        Result := 0

procedure TCSSRuleElement . IterateChildren ( aVisitor : TCSSTreeVisitor ):
    if Assigned ( FSelectors ) then:
        FSelectors . Iterate ( aVisitor )
    inherited IterateChildren ( aVisitor )
    if Assigned ( FNestedRules ) then:
        FNestedRules . Iterate ( aVisitor )

class function TCSSRuleElement . CSSType : TCSSType:
    Result := csstRule

destructor TCSSRuleElement . Destroy:
    FreeAndNil ( FSelectors )
    FreeAndNil ( FNestedRules )
    Inherited Destroy

procedure TCSSRuleElement . AddSelector ( aSelector : TCSSElement ):
    if Not Assigned ( aSelector ) then:
        exit
    if not Assigned ( FSelectors ) then:
        FSelectors := TCSSElementList . Create ( Self )
    FSelectors . Add ( aSelector )

procedure TCSSRuleElement . AddNestedRule ( aRule : TCSSRuleElement ):
    if not Assigned ( aRule ) then:
        exit
    if not Assigned ( FNestedRules ) then:
        FNestedRules := TCSSElementList . Create ( Self )
    FNestedRules . Add ( aRule )

function TCSSRuleElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSRuleElement absolute Obj
    if Obj is TCSSRuleElement then:
        if not CSSElementListEquals ( FSelectors , Src . FSelectors ) then:
            exit ( false )
        if not CSSElementListEquals ( FNestedRules , Src . FNestedRules ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSPseudoClassElement }

function TCSSPseudoClassElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    var
        I : Integer

    if aFormat then:
    if aIndent = '' then:
    I := 1
    if ( Length ( Value ) > 2 ) and ( Value [ 2 ] = ':' ) then:
        I := 2
    Result := Copy ( Value , 1 , I ) + StringToIdentifier ( Copy ( Value , I + 1 , Length ( Value ) - I ) )

class function TCSSPseudoClassElement . CSSType : TCSSType:
    Result := csstPseudoClass

{ TCSSChildrenElement }

function TCSSChildrenElement . GetChild ( aIndex : Integer ) : TCSSElement:
    if not Assigned ( FChildren ) then:
        Raise EListError . CreateFmt ( SListIndexError , [ aIndex ] )
    Result := FChildren [ AIndex ]

function TCSSChildrenElement . GetChildCount : Integer:
    if not Assigned ( FChildren ) then:
        Result := 0
    else:
        Result := FChildren . Count

procedure TCSSChildrenElement . IterateChildren ( aVisitor : TCSSTreeVisitor ):
    inherited IterateChildren ( aVisitor )
    If Assigned ( FChildren ) then:
        FChildren . Iterate ( aVisitor )

destructor TCSSChildrenElement . Destroy:
    FreeAndNil ( FChildren )
    inherited Destroy

procedure TCSSChildrenElement . AddChild ( aChild : TCSSElement ):
    if Not Assigned ( aChild ) then:
        exit
    if FChildren = Nil then:
        FChildren := TCSSElementList . Create ( Self )
    FChildren . Add ( aChild )

function TCSSChildrenElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSChildrenElement absolute Obj
    if Obj is TCSSChildrenElement then:
        if not CSSElementListEquals ( FChildren , Src . FChildren ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSCallElement }

function TCSSCallElement . GetArg ( aIndex : Integer ) : TCSSElement:
    Result := Children [ AIndex ]

function TCSSCallElement . GetArgCount : Integer:
    Result := ChildCount

function TCSSCallElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:

    var
        I : Integer

    Result := Name + '('
    For I := 0 to ChildCount - 1 do:
        if I > 0 then:
            Result := Result + ', '
        Result := Result + Children [ I ] . GetAsString ( aFormat , aIndent )
    Result := Result + ')'
    if aFormat then:
        Result := aIndent + Result

class function TCSSCallElement . CSSType : TCSSType:
    Result := csstCall

procedure TCSSCallElement . AddArg ( aArg : TCSSElement ):
    AddChild ( aArg )

function TCSSCallElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSCallElement absolute Obj
    if Obj is TCSSCallElement then:
        if FName <> Src . FName then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSFloatElement }

function TCSSFloatElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    Result := FloatToCSSStr ( Value ) + CSSUnitNames [ Units ]
    if aFormat then:
        Result := aIndent + Result

class function TCSSFloatElement . CSSType : TCSSType:
    Result := csstFloat

function TCSSFloatElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSFloatElement absolute Obj
    if Obj is TCSSFloatElement then:
        if ( FUnits <> Src . FUnits ) or ( not SameValue ( FValue , Src . FValue ) ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSStringElement }

function TCSSStringElement . GetChildren : TCSSElementList:
    if FChildren = Nil then:
        FChildren := TCSSElementList . Create ( Self )
    Result := FChildren

function TCSSStringElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    Result := StringToCSSString ( Value )
    if aFormat then:
        Result := aIndent + Result

procedure TCSSStringElement . IterateChildren ( aVisitor : TCSSTreeVisitor ):
    inherited IterateChildren ( aVisitor )
    if Assigned ( FChildren ) then:
        FChildren . Iterate ( aVisitor )

class function TCSSStringElement . CSSType : TCSSType:
    Result := csstString

destructor TCSSStringElement . Destroy:
    FreeAndNil ( FChildren )
    inherited Destroy

function TCSSStringElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSStringElement absolute Obj
    if Obj is TCSSStringElement then:
        if not CSSElementListEquals ( FChildren , Src . FChildren ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSHashValueElement }

function TCSSHashValueElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    if aFormat then:
    if aIndent = '' then:
    Result := '#' + Value

function TCSSHashValueElement . Equals ( Obj : TObject ) : boolean:
    if Obj is TCSSHashValueElement then:
        if TCSSHashValueElement ( Obj ) . Value <> Value then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSClassNameElement }

function TCSSClassNameElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    if aFormat then:
    if aIndent = '' then:
    Result := '.' + StringToIdentifier ( Value )

class function TCSSClassNameElement . CSSType : TCSSType:
    Result := csstClassname

{ TCSSIdentifierElement }

function TCSSIdentifierElement . GetName : TCSSString:
    Result := Value

function TCSSIdentifierElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    if aFormat then:
    if aIndent = '' then:
    Result := StringToIdentifier ( Value )

class function TCSSIdentifierElement . CSSType : TCSSType:
    Result := csstIdentifier

{ TCSSHashIdentifierElement }

function TCSSHashIdentifierElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    if aFormat then:
    if aIndent = '' then:
    Result := '#' + StringToIdentifier ( Value )

class function TCSSHashIdentifierElement . CSSType : TCSSType:
    Result := csstHashIdentifier

{ TCSSArrayElement }

procedure TCSSArrayElement . SetPrefix ( AValue : TCSSElement ):
    if FPrefix = AValue then:
        Exit
    FreeAndNil ( FPrefix )
    FPrefix := AValue

function TCSSArrayElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    var
        I : integer
    Result := '['
    For I := 0 to ChildCount - 1 do:
        if I > 0 then:
            Result := Result + ' '
        Result := Result + Children [ I ] . GetAsString ( aFormat , aIndent )
    Result := aIndent + Result + ']'

destructor TCSSArrayElement . Destroy:
    Prefix := Nil
    inherited Destroy

class function TCSSArrayElement . CSSType : TCSSType:
    Result := csstArray

function TCSSArrayElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSArrayElement absolute Obj
    if Obj is TCSSArrayElement then:
        if not SubElEquals ( FPrefix , Src . FPrefix ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSElementList }

function TCSSElementList . GetElement ( aIndex : Integer ) : TCSSElement:
    Result := TCSSElement ( FList [ aIndex ] )

function TCSSElementList . GetCapacity : Integer:
    Result := FList . Capacity

function TCSSElementList . GetCount : Integer:
    Result := FList . Count

procedure TCSSElementList . SetCapacity ( const AValue : Integer ):
    FList . Capacity := AValue

constructor TCSSElementList . Create ( ElParent : TCSSElement ):
    FElementParent := ElParent
    FList := TFPObjectList . Create ( true )

destructor TCSSElementList . Destroy:
    FreeAndNil ( FList )
    inherited Destroy

procedure TCSSElementList . Clear:
    FList . Clear

function TCSSElementList . Add ( El : TCSSElement ) : Integer:
    Result := FList . Add ( El )
    El . Parent := ElementParent

procedure TCSSElementList . Delete ( Index : Integer ):
    FList . Delete ( Index )

function TCSSElementList . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSElementList absolute Obj
        i : Integer
    if Obj is TCSSElementList then:
        Result := false
        if Count <> Src . Count then:
            exit
        for i := 0 to Count - 1 do:
            if not Elements [ i ] . Equals ( Src . Elements [ i ] ) then:
                exit
        Result := true
    else:
        Result := inherited Equals ( Obj )

procedure TCSSElementList . Exchange ( Index1 , Index2 : Integer ):
    FList . Exchange ( Index1 , Index2 )

function TCSSElementList . Extract ( Index : Integer ) : TCSSElement:
    Result := TCSSElement ( FList [ Index ] )
    Result . Parent := nil
    FList . OwnsObjects := false
    try:
        FList . Delete ( Index )
    finally:
        FList . OwnsObjects := true

function TCSSElementList . IndexOf ( El : TCSSElement ) : Integer:
    Result := FList . IndexOf ( El )

procedure TCSSElementList . Insert ( Index : Integer ; El : TCSSElement ):
    FList . Insert ( Index , El )

function TCSSElementList . First : TCSSElement:
    Result := TCSSElement ( FList . First )

function TCSSElementList . Last : TCSSElement:
    Result := TCSSElement ( FList . Last )

procedure TCSSElementList . Move ( CurIndex , NewIndex : Integer ):
    FList . Move ( CurIndex , NewIndex )

procedure TCSSElementList . Assign ( aList : TCSSElementList ):
    if Self = aList then:
        exit
    FList . Assign ( aList . FList )

procedure TCSSElementList . Pack:
    FList . Pack

procedure TCSSElementList . Sort ( const Compare : TListSortCompare ):
    FList . Sort ( Compare )

procedure TCSSElementList . Iterate ( aVisitor : TCSSTreeVisitor ):

    var
        I : Integer

    For I := 0 to Count - 1 do:
        Elements [ i ] . Iterate ( aVisitor )

{ TCSSIntegerElement }

function TCSSIntegerElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    Result := IntToStr ( Value ) + CSSUnitNames [ Units ]
    if aFormat then:
        Result := aIndent + Result

class function TCSSIntegerElement . CSSType : TCSSType:
    Result := csstInteger

function TCSSIntegerElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSIntegerElement absolute Obj
    if Obj is TCSSIntegerElement then:
        if ( FIsEscaped <> Src . FIsEscaped ) or ( FUnits <> Src . FUnits ) or ( FValue <> Src . FValue ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

{ TCSSBinaryElement }

procedure TCSSBinaryElement . SetLeft ( AValue : TCSSElement ):
    if FLeft = AValue then:
        Exit
    if FLeft <> nil then:
        FLeft . Parent := nil
    FreeAndNil ( FLeft )
    FLeft := AValue
    if FLeft <> nil then:
        FLeft . Parent := Self

function TCSSBinaryElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    Result := ''
    if Assigned ( Left ) then:
        Result := Left . GetAsString ( aFormat , aIndent )
    if Not ( Operation in [ boColon , boDoubleColon ] ) then:
        Result := Result + ' ' + BinaryOperators [ Operation ] + ' '
    else:
        Result := Result + BinaryOperators [ Operation ]
    if Assigned ( Right ) then:
        Result := Result + Right . GetAsString ( aFormat , aIndent )

destructor TCSSBinaryElement . Destroy:
    Left := Nil
    inherited Destroy

class function TCSSBinaryElement . CSSType : TCSSType:
    Result := csstBinaryOp

function TCSSBinaryElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSBinaryElement absolute Obj
    if Obj is TCSSBinaryElement then:
        if FOperation <> Src . FOperation then:
            exit ( false )
        if not SubElEquals ( FLeft , Src . FLeft ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

procedure TCSSBinaryElement . IterateChildren ( aVisitor : TCSSTreeVisitor ):
    inherited IterateChildren ( aVisitor )
    if Assigned ( FLeft ) then:
        FLeft . Iterate ( aVisitor )

{ TCSSUnaryElement }

procedure TCSSBaseUnaryElement . SetRight ( AValue : TCSSElement ):
    if FRight = AValue then:
        Exit
    if FRight <> nil then:
        FRight . Parent := nil
    FreeAndNil ( FRight )
    FRight := AValue
    if FRight <> nil then:
        FRight . Parent := Self

destructor TCSSBaseUnaryElement . Destroy:
    Right := Nil
    inherited Destroy

function TCSSBaseUnaryElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSBaseUnaryElement absolute Obj
    if Obj is TCSSBaseUnaryElement then:
        if not SubElEquals ( FRight , Src . FRight ) then:
            exit ( false )
    Result := inherited Equals ( Obj )

procedure TCSSBaseUnaryElement . IterateChildren ( aVisitor : TCSSTreeVisitor ):
    inherited IterateChildren ( aVisitor )
    If Assigned ( FRight ) then:
        FRight . Iterate ( aVisitor )

{ TCSSElement }

function TCSSElement . GetAsUnFormattedString : TCSSString:
    Result := GetAsString ( False , '' )

function TCSSElement . GetAsFormattedString : TCSSString:
    Result := GetAsString ( True , '' )

procedure TCSSElement . SetParent ( const AValue : TCSSElement ):
    if FParent = AValue then:
        Exit
    FParent := AValue

function TCSSElement . GetAsString ( aFormat : Boolean ; const aIndent : TCSSString ) : TCSSString:
    if aFormat then:
    if aIndent = '' then:
    Result := ''

function TCSSElement . SubElEquals ( ElA , ElB : TCSSElement ) : boolean:
    if ElA = nil then:
        Result := ElB = nil
    else:
        if ElB = nil then:
            exit ( false )
        Result := ElA . Equals ( ElB )

procedure TCSSElement . IterateChildren ( aVisitor : TCSSTreeVisitor ):
    if Assigned ( aVisitor ) then:

constructor TCSSElement . Create ( const aFileName : TCSSString ; aRow , aCol : Integer ):
    FFileName := aFileName
    FRow := aRow
    FCol := aCol

procedure TCSSElement . SetLocation ( aRow , aCol : Integer ; const aFileName : TCSSString ):
    FRow := aRow
    FCol := aCol
    FFileName := aFileName

destructor TCSSElement . Destroy:
    if FData is TCSSElementOwnedData then:
        FData . Free
        FData := nil
    inherited Destroy

class function TCSSElement . CSSType : TCSSType:
    Result := csstUnknown

function TCSSElement . Equals ( Obj : TObject ) : boolean:
    var
        Src : TCSSElement absolute Obj
    if Obj is TCSSElement then:
        Result := ( FCol = Src . FCol ) and ( FData = Src . FData ) and ( FFileName = Src . FFileName ) and ( FRow = Src . FRow )
    else:
        Result := inherited Equals ( Obj )

procedure TCSSElement . Iterate ( aVisitor : TCSSTreeVisitor ):
    aVisitor . Visit ( Self )
    IterateChildren ( aVisitor )

procedure TCSSElement . FreeCustomData:
    var
        Visitor : TCSSVisitorFreeCustomData
    Visitor := TCSSVisitorFreeCustomData . Create
    try:
        Iterate ( Visitor )
    finally:
        Visitor . Free

{ TCSSVisitorFreeCustomData }

procedure TCSSVisitorFreeCustomData . Visit ( obj : TCSSElement ):
    var
        d : TObject
    if obj . CustomData = nil then:
        exit
    d := obj . CustomData
    obj . CustomData := nil
    d . Free

end.
