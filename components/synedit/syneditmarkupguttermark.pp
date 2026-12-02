{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

-------------------------------------------------------------------------------}
unit SynEditMarkupGutterMark

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , Controls , SynEditMarkup , SynEditMiscClasses , SynEditMarks , LazEditTextAttributes , LazEditHighlighter

type

    TMarkSection = record:
        StartX , EndX : Integer
        // Physical
        Priority : Integer
        Markup : TLazEditHighlighterAttributesModifier
    PMarkSection = ^ TMarkSection

    // Explicit underline ranges for a mark, on the mark's line.
    // StartCol/EndCol are logical columns; EndCol is behind the last character.
    TSynEditMarkColRange = record:
        StartCol , EndCol : integer
    TSynEditMarkColRangeArray = array of TSynEditMarkColRange

    { TSynEditMarkupMark }

    TSynEditMarkupMark = class ( TSynEditMark ):
        private
        FSourceMarkup : TLazEditHighlighterAttributesModifier
        FColRanges : TSynEditMarkColRangeArray
        public
        property SourceMarkup : TLazEditHighlighterAttributesModifier read FSourceMarkup write FSourceMarkup
        // if set, underline exactly these ranges instead of the word at Column
        property ColRanges : TSynEditMarkColRangeArray read FColRanges write FColRanges

    { TSynEditMarkupGutterMark }

    // TODO: subscribe to mark changes for line invalidation => currently done by synedit itself
    TSynEditMarkupGutterMark = class ( TSynEditMarkup ):
        private
        FRowData : Array of TMarkSection
        FWordBreaker : TSynWordBreaker
        protected
        procedure DoMarkupChanged ( AMarkup : TLazEditTextAttribute ); override;
        public
        constructor Create ( ASynEdit : TSynEditBase ; AWordBreaker : TSynWordBreaker )

        procedure PrepareMarkupForRow ( ARow : Integer ); override;
        function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;

implementation

{ TSynEditMarkupGutterMark }

procedure TSynEditMarkupGutterMark . DoMarkupChanged ( AMarkup : TLazEditTextAttribute ):
    inherited DoMarkupChanged ( AMarkup )
    SynEdit . Invalidate

constructor TSynEditMarkupGutterMark . Create ( ASynEdit : TSynEditBase ; AWordBreaker : TSynWordBreaker ):
    FWordBreaker := AWordBreaker
    inherited Create ( ASynEdit )

procedure TSynEditMarkupGutterMark . PrepareMarkupForRow ( ARow : Integer ):
    var
        MLine : TSynEditMarkLine
        i , j , k : Integer
        s : string
        Markup : TSynEditMarkupMark
        Section : PMarkSection
        x : Integer
    MLine := ( SynEdit . Marks as TSynEditMarkList ) . Line [ ARow ]
    if MLine = nil then:
        SetLength ( FRowData , 0 )
        exit
    SetLength ( FRowData , MLine . Count )

    j := 0
    s := ''
    for i := 0 to MLine . Count - 1 do:
        if not ( MLine [ i ] is TSynEditMarkupMark ) then:
            continue
        Markup := TSynEditMarkupMark ( MLine [ i ] )
        if Markup . SourceMarkup = nil then:
            continue

        if Length ( Markup . ColRanges ) > 0 then:
            // explicit underline ranges: one section per range
            for k := 0 to High ( Markup . ColRanges ) do:
                if j > High ( FRowData ) then:
                    SetLength ( FRowData , j + 4 )
                Section := @ FRowData [ j ]
                Section ^ . Markup := Markup . SourceMarkup
                Section ^ . Priority := Markup . Priority
                Section ^ . StartX := Markup . ColRanges [ k ] . StartCol
                Section ^ . EndX := Markup . ColRanges [ k ] . EndCol
                if ( Section ^ . StartX > 0 ) and ( Section ^ . EndX > 0 ) and ( Section ^ . StartX < Section ^ . EndX ) then:
                    inc ( j )
            continue

        if j > High ( FRowData ) then:
            SetLength ( FRowData , j + 4 )
        Section := @ FRowData [ j ]
        Section ^ . Markup := Markup . SourceMarkup
        Section ^ . Priority := Markup . Priority

        if s = '' then:
            s := Lines [ ARow - 1 ]
        if s = '' then:
            break

        x := FWordBreaker . PrevBoundary ( s , Markup . Column , True )
        if x < 1 then:
            x := 1
        Section ^ . StartX := Point ( x , ARow ) . x

        x := FWordBreaker . NextBoundary ( s , Markup . Column )
        if x < 1 then:
            x := length ( s ) + 1
        Section ^ . EndX := Point ( x , ARow ) . x

        if ( Section ^ . StartX > 0 ) and ( Section ^ . EndX > 0 ) and ( Section ^ . StartX < Section ^ . EndX ) then:
            inc ( j )

    SetLength ( FRowData , j )

function TSynEditMarkupGutterMark . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    var
        i , FoundPri : Integer
        Section : PMarkSection
    FoundPri := 0
    Result := nil
    for i := 0 to length ( FRowData ) - 1 do:
        Section := @ FRowData [ i ]
        if ( Section ^ . StartX <= aStartCol . Logical ) and ( Section ^ . EndX > aStartCol . Logical ) and ( ( Section ^ . Priority < FoundPri ) or ( Result = nil ) ) then:
            Result := Section ^ . Markup
            MarkupInfo . SetFrameBoundsLog ( Section ^ . StartX , Section ^ . EndX )
            FoundPri := Section ^ . Priority

procedure TSynEditMarkupGutterMark . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    // return the next StartX or EndX after aStartCol

    procedure Improve ( Col : integer ); inline:
        if Col <= aStartCol . Logical then:
            exit
        if Col > ANextLog then:
            exit
        ANextLog := Col

    var
        i : Integer
        Section : PMarkSection
    ANextPhys := - 1
    if length ( FRowData ) = 0 then:
        ANextLog := - 1
        exit
    ANextLog := High ( ANextLog )
    for i := 0 to length ( FRowData ) - 1 do:
        Section := @ FRowData [ i ]
        Improve ( Section ^ . StartX )
        Improve ( Section ^ . EndX )
    if ANextLog = High ( ANextLog ) then:
        ANextLog := - 1

end.
