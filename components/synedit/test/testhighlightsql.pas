unit TestHighlightSql

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , TestHighlightFoldBase , SynHighlighterSQL , SynEditHighlighterFoldBase , LazEditTextAttributes , LazEditFoldHighlighter , testregistry

type

    { TTestBaseHighlighterSql }

    TTestBaseHighlighterSql = class ( TTestBaseHighlighterFoldBase ):
        protected
        FKeepAllModifierAttribs : boolean
        FKeepGenericModifierAttribs : boolean
        function SqlHighLighter : TSynSQLSyn
        function CreateTheHighLighter : TSynCustomFoldHighlighter; override;
        procedure InitHighLighterAttr; override;
        procedure EnableFolds ( AEnbledTypes : TSqlCodeFoldBlockTypes ; AHideTypes : TSqlCodeFoldBlockTypes = [ ] ; ANoFoldTypes : TSqlCodeFoldBlockTypes = [ ] )

    { TTestHighlighterSql }

    TTestHighlighterSql = class ( TTestBaseHighlighterSql ):
        published
        procedure TestUpdateSet

implementation

const
    // short versions of token kind
    _ = tkSpace
    _K = tkKey
    _I = tkIdentifier
    _D = tkNumber
    // Digits
    _Comma = tkSymbol
    _Semi = tkSymbol
    _Dot = tkSymbol
    _Eq = tkSymbol

operator := ( a : TtkTokenKind ) : TExpTokenInfo:
    result := default ( TExpTokenInfo )
    result . ExpKind := ord ( a )
    result . Flags := [ etiKind ]

operator + ( a : TtkTokenKind ; b : TLazEditTextAttribute ) : TExpTokenInfo:
    result := default ( TExpTokenInfo )
    result . ExpKind := ord ( a )
    result . ExpAttr := b
    result . Flags := [ etiKind , etiAttr ]

{ TTestBaseHighlighterSql }

function TTestBaseHighlighterSql . SqlHighLighter : TSynSQLSyn:
    Result := TSynSQLSyn ( FTheHighLighter )

function TTestBaseHighlighterSql . CreateTheHighLighter : TSynCustomFoldHighlighter:
    Result := TSynSQLSyn . Create ( nil )

procedure TTestBaseHighlighterSql . InitHighLighterAttr:
    inherited InitHighLighterAttr

    SqlHighLighter . ClientKeywordAttri . Clear
    SqlHighLighter . CharSetAttri . Clear
    SqlHighLighter . CollationAttri . Clear

procedure TTestBaseHighlighterSql . EnableFolds ( AEnbledTypes : TSqlCodeFoldBlockTypes ; AHideTypes : TSqlCodeFoldBlockTypes ; ANoFoldTypes : TSqlCodeFoldBlockTypes ):
    var
        i : TSqlCodeFoldBlockType
    SqlHighLighter . BeginUpdate
    for i := low ( TSqlCodeFoldBlockType ) to high ( TSqlCodeFoldBlockType ) do:
        SqlHighLighter . FoldConfig [ ord ( i ) ] . Enabled := i in AEnbledTypes
        if ( i in ANoFoldTypes ) then:
            SqlHighLighter . FoldConfig [ ord ( i ) ] . Modes := [ ]
        else:
            SqlHighLighter . FoldConfig [ ord ( i ) ] . Modes := [ fmFold ]
        if i in AHideTypes then:
            SqlHighLighter . FoldConfig [ ord ( i ) ] . Modes := SqlHighLighter . FoldConfig [ ord ( i ) ] . Modes + [ fmHide ]

        SqlHighLighter . FoldConfig [ ord ( i ) ] . Modes := SqlHighLighter . FoldConfig [ ord ( i ) ] . Modes + SqlHighLighter . FoldConfig [ ord ( i ) ] . SupportedModes * [ fmMarkup ]
    SqlHighLighter . EndUpdate

{ TTestHighlighterSql }

procedure TTestHighlighterSql . TestUpdateSet:
    ReCreateEdit
    SqlHighLighter . SQLDialect := sqlMySQL5
    SetLines ( [ 'update foo set bar = 1;' ] )
    // line 0

    {maybe table}
    {set}
    CheckTokensForLine ( '1: update foo set bar = 1;' , 0 , [ _K , _ , _I , _ , _K , _ , _I , _ , _Eq , _ , _D , _Semi ] )

initialization

RegisterTest ( TTestHighlighterSql )
end.
