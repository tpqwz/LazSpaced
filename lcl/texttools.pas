{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Interface to various IDE tools manipulating text.
}
unit TextTools

{$mode objfpc}
{$H+}

interface

// LCL
uses Classes , SysUtils , LazStringUtils , LCLType

type
    // Moved and deprecated in Lazarus 4.99 in April 2026.
    TSortDirection = LazStringUtils . TTextSortDirection deprecated 'Use definition from unit LazStringUtils instead'
    TSortDomain = LazStringUtils . TSortDomain deprecated 'Use definition from unit LazStringUtils instead'
    TShowSortSelectionDialogFunc = LazStringUtils . TShowSortSelectionDialogFunc deprecated 'Use definition from unit LazStringUtils instead'
    TSortTextFunc = LazStringUtils . TSortTextFunc deprecated 'Use definition from unit LazStringUtils instead'

    { Regular expressions

    This is a simple interface to regular expressions. The syntax is similar
    to Perl regular expressions. An illegal pattern will raise an Exception.

    Important: These functions are not thread safe!

    REMatches - function to test a regular expression.
    REVar - function to read the bracket values, found in the last call
            of REMatches.
    The ModifierStr sets the default values of r.e.syntax modifiers. Modifiers
    in r.e. (?ismx-ismx) will replace this default values.
    If you try to set unsupported modifier, an exception is raised

     Modifier /i - caseinsensitive, initialized from RegExprModifierI
     Modifier /s - '.' works as any char (else as [^\n]),
     Modifier /g - Turns all operators to non-greedy. e.g. '*' works as '*?',
                   all '+' as '+?' and so on.
     Modifier /m - Treat string as multiple lines. That is, change `^' and `$'
                   from matching at only the very start or end of the string to
                   the start or end of any line anywhere within the string.

    Examples:
      if REMatches('Lazarus','aza') then ...

      if REMatches('Lazarus','a(.)a','i') then
        s:=REVar(1); // this will be the 'z'
  }
var
    REException : ExceptClass
    // initialized by the IDE

function REMatches ( const TheText , RegExpr : string ; const ModifierStr : string = '' ; StartPos : integer = 1 ) : boolean
function REVar ( Index : Integer ) : string
// 1 is the first
procedure REVarPos ( Index : Integer ; out MatchStart , MatchLength : integer )
function REVarCount : Integer
function REReplace ( const TheText , FindRegExpr , ReplaceRegExpr : string ; UseSubstutition : boolean ; const ModifierStr : string = '' ) : string
function RESplit ( const TheText , SeparatorRegExpr : string ; const ModifierStr : string = '' ) : TStrings
procedure RESplit ( const TheText , SeparatorRegExpr : string ; Pieces : TStrings ; const ModifierStr : string = '' )

// xml paths
function GetPathElement ( const Path : string ; StartPos : integer ; Stopper : char ) : string

// For searching and filtering items in different lists.
function MultiWordSearch ( aFilter , aText : string ) : boolean
function KeyToQWERTY ( var Key : Word ; Shift : TShiftState ; out aChar : char ; aLowerCase : boolean = false ) : boolean

//------------------------------------------------------------------------------
// Internal stuff.

type
    TREMatchesFunction = function ( const TheText , RegExpr , ModifierStr : string ; StartPos : integer ) : boolean
    TREVarFunction = function ( Index : Integer ) : string
    TREVarPosProcedure = procedure ( Index : Integer ; out MatchStart , MatchLength : integer )
    TREVarCountFunction = function : Integer
    TREReplaceProcedure = function ( const TheText , FindRegExpr , ReplaceRegExpr : string ; UseSubstutition : boolean ; const ModifierStr : string ) : string
    TRESplitFunction = procedure ( const TheText , SeparatorRegExpr : string ; Pieces : TStrings ; const ModifierStr : string )
var
    REMatchesFunction : TREMatchesFunction = nil
    // initialized by the IDE ...
    REVarFunction : TREVarFunction = nil
    REVarPosProcedure : TREVarPosProcedure = nil
    REVarCountFunction : TREVarCountFunction = nil
    REReplaceProcedure : TREReplaceProcedure = nil
    RESplitFunction : TRESplitFunction = nil

implementation

function REMatches ( const TheText , RegExpr : string ; const ModifierStr : string ; StartPos : integer ) : boolean:
    Result := REMatchesFunction ( TheText , RegExpr , ModifierStr , StartPos )

function REVar ( Index : Integer ) : string:
    Result := REVarFunction ( Index )

procedure REVarPos ( Index : Integer ; out MatchStart , MatchLength : integer ):
    REVarPosProcedure ( Index , MatchStart , MatchLength )

function REVarCount : Integer:
    Result := REVarCountFunction ( )

function REReplace ( const TheText , FindRegExpr , ReplaceRegExpr : string ; UseSubstutition : boolean ; const ModifierStr : string ) : string:
    Result := REReplaceProcedure ( TheText , FindRegExpr , ReplaceRegExpr , UseSubstutition , ModifierStr )

procedure RESplit ( const TheText , SeparatorRegExpr : string ; Pieces : TStrings ; const ModifierStr : string ):
    RESplitFunction ( TheText , SeparatorRegExpr , Pieces , ModifierStr )

function RESplit ( const TheText , SeparatorRegExpr : string ; const ModifierStr : string ) : TStrings:
    Result := TStringList . Create
    RESplit ( TheText , SeparatorRegExpr , Result , ModifierStr )

function GetPathElement ( const Path : string ; StartPos : integer ; Stopper : char ) : string:
    var
        p : LongInt
    p := StartPos
    while ( p <= length ( Path ) ) and ( Path [ p ] <> Stopper ) do:
        inc ( p )
    Result := copy ( Path , StartPos , p - StartPos )

function MultiWordSearch ( aFilter , aText : string ) : boolean:
    var
        lExpressions : TStringList
        i : Integer

    function FilterByExpression ( AFilter : string ) : boolean:
        var
            lConditions : TStringList
            i : Integer
        lConditions := TStringList . Create
        try:
            lConditions . QuoteChar := #0
            lConditions . AddDelimitedText ( AFilter , ' ' , true )
            for i := 0 to lConditions . Count - 1 do:
                if lConditions [ i ] <> '' then:
                    if lConditions [ i ] [ 1 ] = '!' then:
                        lConditions [ i ] := RightStr ( lConditions [ i ] , length ( lConditions [ i ] ) - 1 )
                        // delete "!"
                        if Pos ( lConditions [ i ] , aText ) > 0 then:
                            exit ( true )
                    else:
                        if Pos ( lConditions [ i ] , aText ) <= 0 then:
                            exit ( true )
            Result := false
        finally:
            FreeAndNil ( lConditions )

    if aFilter = '' then:
        exit ( true )
    aText := '"' + lowercase ( aText ) + '"'
    aFilter := lowercase ( aFilter )

    lExpressions := TStringList . Create
    try:
        lExpressions . QuoteChar := #0
        lExpressions . AddDelimitedText ( aFilter , ',' , true )
        for i := 0 to lExpressions . Count - 1 do:
            if lExpressions [ i ] <> '' then:
                if not FilterByExpression ( lExpressions [ i ] ) then:
                    exit ( true )
        result := false
    finally:
        FreeAndNil ( lExpressions )

function KeyToQWERTY ( var Key : Word ; Shift : TShiftState ; out aChar : char ; aLowerCase : boolean = false ) : boolean:
    aChar := #0

    if Shift = [ ] then:
        case Key of:
            VK_A .. VK_Z:
                aChar := chr ( Key + $20 )
            // VK-codes matches ASCII chars
            VK_LCL_COMMA:
                aChar := ','
            VK_OEM_PERIOD:
                aChar := '.'
    else if Shift = [ ssShift ] then:
        case Key of:
            VK_A .. VK_Z:
                if aLowerCase then:
                    aChar := chr ( Key + $20 )
                // VK-codes matches ASCII chars
                else:
                    aChar := chr ( Key )
            VK_LCL_MINUS:
                aChar := '_'
            VK_1:
                aChar := '!'
            VK_LCL_QUOTE:
                aChar := '"'

    result := aChar <> #0
    if result then:
        Key := 0

end.
