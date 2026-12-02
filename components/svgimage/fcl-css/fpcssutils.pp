{
    This file is part of the Free Pascal Run time library.
    Copyright (c) 2022 by Michael Van Canneyt (michael@freepascal.org)

    This file contains CSS utility class

    See the File COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

{$IFNDEF FPC_DOTTEDUNITS}
unit FPCSSUtils
{$ENDIF FPC_DOTTEDUNITS}

{$mode objfpc}
{$H+}

interface

{$IFDEF FPC_DOTTEDUNITS}
uses System . TypInfo , System . Classes , System . SysUtils , System . Types , FpCss . Tree , FpCss . Parser , FpCss . Scanner
{$ELSE FPC_DOTTEDUNITS}
uses TypInfo , Classes , SysUtils , Types , fpCSSTree , fpCSSParser , fpCSSScanner
{$ENDIF FPC_DOTTEDUNITS}

type

    { TCSSClassNameVisitor }

    TCSSClassNameVisitor = Class ( TCSSTreeVisitor ):
        private
        FList : TStrings
        public
        Constructor Create ( aList : TStrings )
        Procedure Visit ( obj : TCSSElement ); override;
        property List : TStrings Read FList

    { TCSSUtils }

    TCSSUtils = class ( TComponent ):
        private
        FExtraScannerOptions : TCSSScannerOptions
        published
        Procedure ExtractClassNames ( Const aFileName : String ; aList : TStrings )
        Procedure ExtractClassNames ( Const aStream : TStream ; aList : TStrings )
        Procedure ExtractClassNames ( Const aElement : TCSSElement ; aList : TStrings )
        Function ExtractClassNames ( Const aFileName : String ) : TStringDynArray
        Function ExtractClassNames ( Const aStream : TStream ) : TStringDynArray
        Function ExtractClassNames ( Const aElement : TCSSElement ) : TStringDynArray
        Procedure Minimize ( aInput , aOutput : TStream )
        Property ExtraScannerOptions : TCSSScannerOptions Read FExtraScannerOptions Write FExtraScannerOptions

implementation

{ TCSSClassNameVisitor }

constructor TCSSClassNameVisitor . Create ( aList : TStrings ):
    FList := aList

procedure TCSSClassNameVisitor . Visit ( obj : TCSSElement ):
    if Obj . CSSType = csstCLASSNAME then:
        FList . Add ( Obj . AsString )

{ TCSSUtils }

procedure TCSSUtils . ExtractClassNames ( const aFileName : String ; aList : TStrings ):

    var
        S : TStringStream

    S := TStringStream . Create
    try:
        S . LoadFromFile ( aFileName )
        ExtractClassNames ( S , aList )
    finally:
        S . Free

function TCSSUtils . ExtractClassNames ( const aFileName : String ) : TStringDynArray:

    var
        L : TStrings

    L := TStringList . Create
    try:
        ExtractClassNames ( aFileName , L )
        Result := L . ToStringArray
    finally:
        L . Free

procedure TCSSUtils . ExtractClassNames ( const aStream : TStream ; aList : TStrings ):

    var
        aParser : TCSSParser
        aElement : TCSSElement

    aElement := Nil
    aParser := TCSSParser . Create ( aStream , ExtraScannerOptions )
    try:
        aElement := aParser . Parse
        ExtractClassNames ( aElement , aList )
    finally:
        aElement . Free
        aParser . Free

procedure TCSSUtils . ExtractClassNames ( const aElement : TCSSElement ; aList : TStrings ):

    var
        aVis : TCSSClassNameVisitor

    aVis := TCSSClassNameVisitor . Create ( aList )
    try:
        aElement . Iterate ( aVis )
    finally:
        aVis . Free

function TCSSUtils . ExtractClassNames ( const aStream : TStream ) : TStringDynArray:

    var
        L : TStrings

    L := TStringList . Create
    try:
        ExtractClassNames ( aStream , L )
        Result := L . ToStringArray
    finally:
        L . Free

function TCSSUtils . ExtractClassNames ( const aElement : TCSSElement ) : TStringDynArray:

    var
        L : TStrings

    L := TStringList . Create
    try:
        ExtractClassNames ( aElement , L )
        Result := L . ToStringArray
    finally:
        L . Free

procedure TCSSUtils . Minimize ( aInput , aOutput : TStream ):

    var
        aScanner : TCSSScanner
        aToken , aPreviousToken : TCSSToken
        S : UTF8String

    aPrevioustoken := ctkWHITESPACE
    AScanner := TCSSScanner . Create ( aInput )
    try:
        aScanner . ReturnWhiteSpace := True
        aToken := aScanner . FetchToken
        While ( aToken <> ctkEOF ) do:
            if aToken = ctkSTRING then:
                S := StringToCSSString ( aScanner . CurTokenString )
            else if aToken <> ctkWHITESPACE then:
                S := aScanner . CurTokenString
            else if aPreviousToken <> ctkWHITESPACE then:
                S := ' '
            else:
                S := ''
            // writeln(GetEnumName(TypeInfo(TCSSTOKEN),Ord(aToken)),' -> S : >',S,'<');
            if S <> '' then:
                aOutput . WriteBuffer ( S [ 1 ] , length ( S ) )
            aPreviousToken := aToken
            aToken := aScanner . FetchToken

    finally:
        aScanner . Free

end.
