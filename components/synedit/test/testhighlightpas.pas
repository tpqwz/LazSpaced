unit TestHighlightPas

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , testregistry , TestBase , Forms , Graphics , LazLoggerBase , TestHighlightFoldBase , SynEdit , SynEditTypes , SynHighlighterPas , SynEditHighlighterFoldBase , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter , LazEditHighlighterFoldNodeHighlighter

type

    // used by Fold / MarkupWord

    { TTestBaseHighlighterPas }

    TTestBaseHighlighterPas = class ( TTestBaseHighlighterFoldBase ):
        protected
        FKeepAllModifierAttribs : boolean
        FKeepGenericModifierAttribs : boolean
        function PasHighLighter : TSynPasSyn
        function CreateTheHighLighter : TSynCustomFoldHighlighter; override;
        procedure InitHighLighterAttr; override;
        procedure EnableFolds ( AnEnabledTypes : TPascalCodeFoldBlockTypes ; AHideTypes : TPascalCodeFoldBlockTypes = [ ] ; ANoFoldTypes : TPascalCodeFoldBlockTypes = [ ] )
        procedure DebugFoldInfo ( ALineIdx : Integer ; AFilter : TSynFoldActions ; Group : Integer = 0 )
        procedure DebugFoldInfo ( AFilter : TSynFoldActions ; Group : Integer = 0 )
        function FoldActionsToString ( AFoldActions : TSynFoldActions ) : String
        Procedure CheckPasFoldNodeInfo ( AName : String ; nd : TLazEditFoldNodeInfo ; ALine : TLineIdx ; AColumn , AAllColIndex : integer ; LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd : Integer ; FoldType , FoldTypeCompatible : TPascalCodeFoldBlockType ; FoldGroup : Integer ; FoldAction : TSynFoldActions )
        Procedure CheckPasFoldNodeInfo ( AName : String ; nd : TLazEditFoldNodeInfo ; ALine : TLineIdx ; AColumn : integer ; LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd : Integer ; FoldType , FoldTypeCompatible : TPascalCodeFoldBlockType ; FoldGroup : Integer ; FoldAction : TSynFoldActions )

    { TTestHighlighterPas }

    TTestHighlighterPas = class ( TTestBaseHighlighterPas ):
        protected
        FAttrProcName : TLazEditHighlighterAttributesModifier
        FCaseLabelAttri : TLazEditHighlighterAttributesModifier
        procedure ReCreateEdit; override;
        function TestTextFoldInfo1 : TStringArray
        function TestTextFoldInfo2 : TStringArray
        function TestTextFoldInfo3 : TStringArray
        function TestTextFoldInfo4 ( AIfCol : Integer ) : TStringArray
        function TestTextFoldInfo5 : TStringArray
        procedure CheckTokensForLine ( Name : String ; LineIdx : Integer ; ExpTokens : Array of TExpTokenInfo ); reintroduce;
        published
        procedure TestFoldInfo
        procedure TestExtendedKeywordsAndStrings
        procedure TestRaiseAt
        procedure TestContextForProcModifiers
        procedure TestContextForProcModifiers2
        procedure TestContextForProcModifiersName
        procedure TestContextForVarModifiers
        procedure TestContextForVarModifiers2
        procedure TestContextForProperties
        procedure TestContextForProcedure
        procedure TestContextForProcedureNameAttr
        procedure TestContextForInterface
        procedure TestContextForDeprecated
        procedure TestContextForClassObjRecHelp
        procedure TestContextForClassSection
        procedure TestContextForClassModifier
        // Sealed abstract
        procedure TestContextForClassOf
        procedure TestContextForClassProcModifier
        // virtual override final reintroduce
        procedure TestContextForClassHelper
        procedure TestContextForTypeHelper
        procedure TestContextForClassFunction
        // in class,object,record
        procedure TestContextForRecordHelper
        procedure TestContextForRecordCase
        procedure TestContextForStatic
        procedure TestContextForObjective
        procedure TestCaseLabel
        procedure TestStatementExpression_If
        procedure TestStatementExpression_Case
        procedure TestStatementExpression_Try
        procedure TestStatementExpression_Const
        procedure TestBreakKeyword
        procedure TestModifierAttributesForProcedure
        procedure TestModifierAttributesForProperty
        procedure TestModifierAttributesForVarConstType
        procedure TestModifierAttributesWithAnonProcedure
        procedure TestModifierAttributesForLabel
        procedure TestModifierAttributesForGenericObjFpc
        procedure TestModifierAttributesForGenericDelphi
        procedure TestCaretAsString
        procedure TestFrameColorComments
        procedure TestFoldNodeInfo
        procedure TestIsComment

implementation

const
    TK_Comma = tkSymbol
    _Comma = tkSymbol
    TK_Semi = tkSymbol
    _Semi = tkSymbol
    TK_Dot = tkSymbol
    _Dot = tkSymbol
    TK_Colon = tkSymbol
    _Col = tkSymbol
    TK_Equal = tkSymbol
    _Eq = tkSymbol
    TK_Assign = tkSymbol
    _ceq = tkSymbol
    TK_Bracket = tkSymbol
    _Open = tkSymbol
    _Close = tkSymbol
    TK_Angle = tkSymbol
    _Gt = tkSymbol
    _Lt = tkSymbol
    TK_String = tkString
    _Str = tkString
    _ = tkSpace
    _K = tkKey
    _I = tkIdentifier
    _M = tkModifier

type
    TNoMergedTokenAttriIndicator = ( PlainAttr )

operator := ( a : TtkTokenKind ) : TExpTokenInfo:
    result := default ( TExpTokenInfo )
    result . ExpKind := ord ( a )
    result . Flags := [ etiKind ]

operator + ( a : TtkTokenKind ; b : TLazEditTextAttribute ) : TExpTokenInfo:
    result := default ( TExpTokenInfo )
    result . ExpKind := ord ( a )
    result . ExpAttr := b
    result . Flags := [ etiKind , etiAttr ]

{ TTestBaseHighlighterPas }

function TTestBaseHighlighterPas . PasHighLighter : TSynPasSyn:
    Result := TSynPasSyn ( FTheHighLighter )

function TTestBaseHighlighterPas . CreateTheHighLighter : TSynCustomFoldHighlighter:
    Result := TSynPasSyn . Create ( nil )

procedure TTestBaseHighlighterPas . InitHighLighterAttr:
    inherited InitHighLighterAttr

    PasHighLighter . CommentAnsiAttri . Clear
    PasHighLighter . CommentCurlyAttri . Clear
    PasHighLighter . CommentSlashAttri . Clear

    if not FKeepGenericModifierAttribs then:
        PasHighLighter . GenericParamAttr . Clear
        PasHighLighter . GenericConstraintAttr . Clear
        PasHighLighter . SpecializeParamAttr . Clear

    if FKeepAllModifierAttribs then:
        exit

    PasHighLighter . PropertyNameAttr . Clear
    PasHighLighter . ProcedureHeaderParamAttr . Clear
    PasHighLighter . ProcedureHeaderTypeAttr . Clear
    PasHighLighter . ProcedureHeaderValueAttr . Clear
    PasHighLighter . ProcedureHeaderResultAttr . Clear
    PasHighLighter . DeclarationVarConstNameAttr . Clear
    PasHighLighter . DeclarationTypeNameAttr . Clear
    PasHighLighter . DeclarationTypeAttr . Clear
    PasHighLighter . DeclarationValueAttr . Clear
    PasHighLighter . GotoLabelAttr . Clear
    PasHighLighter . StructMemberAttr . Clear
    PasHighLighter . StringBacktickAttri . Clear
    PasHighLighter . StringSingleAttri . Clear
    PasHighLighter . StringCaretAttri . Clear
    PasHighLighter . StringHashAttri . Clear

procedure TTestBaseHighlighterPas . EnableFolds ( AnEnabledTypes : TPascalCodeFoldBlockTypes ; AHideTypes : TPascalCodeFoldBlockTypes ; ANoFoldTypes : TPascalCodeFoldBlockTypes ):
    var
        i : TPascalCodeFoldBlockType
    PasHighLighter . BeginUpdate
    for i := low ( TPascalCodeFoldBlockType ) to high ( TPascalCodeFoldBlockType ) do:
        PasHighLighter . FoldConfig [ ord ( i ) ] . Enabled := i in AnEnabledTypes
        if ( i in ANoFoldTypes ) then:
            PasHighLighter . FoldConfig [ ord ( i ) ] . Modes := [ ]
        else:
            PasHighLighter . FoldConfig [ ord ( i ) ] . Modes := [ fmFold ]
        if i in AHideTypes then:
            PasHighLighter . FoldConfig [ ord ( i ) ] . Modes := PasHighLighter . FoldConfig [ ord ( i ) ] . Modes + [ fmHide ]

        PasHighLighter . FoldConfig [ ord ( i ) ] . Modes := PasHighLighter . FoldConfig [ ord ( i ) ] . Modes + PasHighLighter . FoldConfig [ ord ( i ) ] . SupportedModes * [ fmMarkup ]
    PasHighLighter . EndUpdate

procedure TTestBaseHighlighterPas . DebugFoldInfo ( ALineIdx : Integer ; AFilter : TSynFoldActions ; Group : Integer = 0 ):
    var
        i , c : LongInt
        n : TLazEditFoldNodeInfo
        l : TLazEditFoldNodeInfoList
    l := PasHighLighter . FoldNodeInfo [ ALineIdx ]
    c := PasHighLighter . FoldNodeInfo [ ALineIdx ] . CountEx ( AFilter , Group )
    l . ClearFilter
    l . ActionFilter := AFilter
    l . GroupFilter := Group
    //' Nestcnt=',PasHighLighter.FoldNestCount(ALineIdx,1),
    debugln ( [ '### Foldinfo Line: ' , ALineIdx , ' Cnt=' , l . Count , ' CntEx=' , c , ' PasMinLvl=' , PasHighLighter . FoldBlockMinLevel ( ALineIdx , 1 ) , ' EndLvl=' , PasHighLighter . FoldBlockEndLevel ( ALineIdx , 1 ) , ' : ' , copy ( SynEdit . Lines [ ALineIdx ] , 1 , 40 ) ] )
    debugln ( 'Idx: LogXStart End FldLvlStart End NestLvlStart End FldType FldTypeCompat FldGroup FldAction' )
    for i := 0 to c - 1 do:
        n := l . NodeInfoEx ( i , AFilter , Group )
        if sfaInvalid in n . FoldAction then:
            debugln ( Format ( '%3d %9d %3d %11d %3d %12d %3d %7d %13d %8d %s' , [ i , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , FoldActionsToString ( n . FoldAction ) ] ) )
        else:
            debugln ( Format ( '%3d %9d %3d %11d %3d %12d %3d %7d %13d %8d %s // %s' , [ i , n . LogXStart , n . LogXEnd , n . FoldLvlStart , n . FoldLvlEnd , n . NestLvlStart , n . NestLvlEnd , PtrUInt ( n . FoldType ) , PtrUInt ( n . FoldTypeCompatible ) , n . FoldGroup , FoldActionsToString ( n . FoldAction ) , copy ( SynEdit . Lines [ ALineIdx ] , n . LogXStart , n . LogXEnd - n . LogXStart + 1 ) ] ) )

procedure TTestBaseHighlighterPas . DebugFoldInfo ( AFilter : TSynFoldActions ; Group : Integer = 0 ):
    var
        i : Integer
    for i := 0 to SynEdit . Lines . Count - 1 do:
        DebugFoldInfo ( i , AFilter , Group )

function TTestBaseHighlighterPas . FoldActionsToString ( AFoldActions : TSynFoldActions ) : String:
    var
        s : string
        i : TSynFoldAction
    Result := ''
    for i := low ( TSynFoldAction ) to high ( TSynFoldAction ) do:
        if i in AFoldActions then:
            WriteStr ( s , i )
            Result := Result + s + ','
    if Result <> '' then:
        SetLength ( Result , Length ( Result ) - 1 )

procedure TTestBaseHighlighterPas . CheckPasFoldNodeInfo ( AName : String ; nd : TLazEditFoldNodeInfo ; ALine : TLineIdx ; AColumn , AAllColIndex : integer ; LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd : Integer ; FoldType , FoldTypeCompatible : TPascalCodeFoldBlockType ; FoldGroup : Integer ; FoldAction : TSynFoldActions ):
    AName := BaseTestName + AName
    AssertEquals ( '%s (%d/%d) LineIndex' , [ AName , ALine , AColumn ] , ALine , nd . LineIndex )
    AssertEquals ( '%s (%d/%d) NodeIndex' , [ AName , ALine , AColumn ] , AColumn , nd . NodeIndex )
    if AAllColIndex >= 0 then:
        AssertEquals ( '%s (%d/%d) NodeIndex' , [ AName , ALine , AColumn ] , AAllColIndex , nd . AllNodeIndex )
    if not ( sfaInvalid in nd . FoldAction ) then:
        AssertEquals ( '%s (%d/%d) LogXStart' , [ AName , ALine , AColumn ] , LogXStart , nd . LogXStart )
        AssertEquals ( '%s (%d/%d) LogXEnd' , [ AName , ALine , AColumn ] , LogXEnd , nd . LogXEnd )
        if FoldLvlStart >= 0 then:
            AssertEquals ( '%s (%d/%d) FoldLvlStart' , [ AName , ALine , AColumn ] , FoldLvlStart , nd . FoldLvlStart )
        if FoldLvlEnd >= 0 then:
            AssertEquals ( '%s (%d/%d) FoldLvlEnd' , [ AName , ALine , AColumn ] , FoldLvlEnd , nd . FoldLvlEnd )
        AssertEquals ( '%s (%d/%d) NestLvlStart' , [ AName , ALine , AColumn ] , NestLvlStart , nd . NestLvlStart )
        AssertEquals ( '%s (%d/%d) NestLvlEnd' , [ AName , ALine , AColumn ] , NestLvlEnd , nd . NestLvlEnd )
        AssertEquals ( '%s (%d/%d) FoldType' , [ AName , ALine , AColumn ] , PtrInt ( FoldType ) , PtrInt ( nd . FoldType ) )
        AssertEquals ( '%s (%d/%d) FoldTypeCompatible' , [ AName , ALine , AColumn ] , PtrInt ( FoldTypeCompatible ) , PtrInt ( nd . FoldTypeCompatible ) )
        AssertEquals ( '%s (%d/%d) FoldGroup:' , [ AName , ALine , AColumn ] , FoldGroup , nd . FoldGroup )
    AssertEquals ( '%s (%d/%d) FoldAction' , [ AName , ALine , AColumn ] , FoldActionsToString ( FoldAction ) , FoldActionsToString ( nd . FoldAction - [ sfaOutline .. sfaOutlineForceIndent ] ) )

procedure TTestBaseHighlighterPas . CheckPasFoldNodeInfo ( AName : String ; nd : TLazEditFoldNodeInfo ; ALine : TLineIdx ; AColumn : integer ; LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd : Integer ; FoldType , FoldTypeCompatible : TPascalCodeFoldBlockType ; FoldGroup : Integer ; FoldAction : TSynFoldActions ):
    CheckPasFoldNodeInfo ( AName , nd , ALine , AColumn , - 1 , LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd , FoldType , FoldTypeCompatible , FoldGroup , FoldAction )

{ TTestHighlighterPas }

procedure TTestHighlighterPas . ReCreateEdit:
    inherited ReCreateEdit
    FAttrProcName := PasHighLighter . ProcedureHeaderName
    FCaseLabelAttri := PasHighLighter . CaseLabelAttri

function TTestHighlighterPas . TestTextFoldInfo1 : TStringArray:
    SetLength ( Result , 13 )
    Result [ 0 ] := 'program Foo;'
    Result [ 1 ] := 'procedure a;'
    Result [ 2 ] := '{$IFDEF A}'
    Result [ 3 ] := 'begin'
    Result [ 4 ] := '{$ENDIF}'
    Result [ 5 ] := ' {$IFDEF B} with a do begin {$ENDIF}'
    Result [ 6 ] := ' writeln()'
    Result [ 7 ] := ' end;'
    Result [ 8 ] := 'end;'
    Result [ 9 ] := 'begin'
    Result [ 10 ] := 'end.'
    Result [ 11 ] := '//'
    Result [ 12 ] := ''

function TTestHighlighterPas . TestTextFoldInfo2 : TStringArray:
    // mix folds and same-line-closing
    SetLength ( Result , 9 )
    Result [ 0 ] := 'program Foo;'
    Result [ 1 ] := 'procedure a;'
    Result [ 2 ] := '{$IFDEF A} begin {$IFDEF B} repeat a; {$ENDIF} until b; {$IFDEF c} try {$ELSE} //x'
    Result [ 3 ] := ' //foo'
    Result [ 4 ] := ' finally repeat x; {$ENDIF C} until y;'
    Result [ 5 ] := ' repeat m; until n; end; {$ENDIF A} // end finally'
    Result [ 6 ] := 'end'
    Result [ 7 ] := 'begin end.'
    Result [ 8 ] := ''

function TTestHighlighterPas . TestTextFoldInfo3 : TStringArray:
    SetLength ( Result , 12 )
    Result [ 0 ] := 'Unit Foo;'
    Result [ 1 ] := 'Interface'
    Result [ 2 ] := 'type a=Integer;'
    Result [ 3 ] := 'var'
    Result [ 4 ] := ' b:Integer'
    Result [ 5 ] := 'const'
    Result [ 6 ] := ' c = 1;'
    Result [ 7 ] := ' d = 2; {$IFDEF A}'
    Result [ 8 ] := 'Implementation'
    Result [ 9 ] := '//'
    Result [ 10 ] := 'end.'
    Result [ 11 ] := ''

function TTestHighlighterPas . TestTextFoldInfo4 ( AIfCol : Integer ) : TStringArray:
    // various mixed of pascal and ifdef blocks => actually a test for pascal highlighter
    SetLength ( Result , 8 )
    Result [ 0 ] := 'program p;'
    Result [ 1 ] := 'procedure A;'
    case AIfCol of:
        0:
            Result [ 2 ] := '{$IFDEF} begin with a do begin'
        1:
            Result [ 2 ] := 'begin {$IFDEF} with a do begin'
        2:
            Result [ 2 ] := 'begin with a do begin {$IFDEF}'
    Result [ 3 ] := ' end; // 2'
    Result [ 4 ] := 'end; // 1'
    Result [ 5 ] := '{$ENDIF}'
    Result [ 6 ] := '//'
    Result [ 7 ] := ''
    // program fold is open end

function TTestHighlighterPas . TestTextFoldInfo5 : TStringArray:
    SetLength ( Result , 13 )
    Result [ 0 ] := 'Unit Foo;'
    Result [ 1 ] := 'Interface'
    Result [ 2 ] := 'type'
    Result [ 3 ] := 'TFoo<T: class> = class(TBar<T>)'
    Result [ 4 ] := 'class procedure Proc;'
    Result [ 5 ] := 'end;'
    Result [ 6 ] := 'TFoo = record'
    Result [ 7 ] := 'class procedure Proc;'
    Result [ 8 ] := 'end;'
    Result [ 9 ] := 'Implementation'
    Result [ 10 ] := '//'
    Result [ 11 ] := 'end.'
    Result [ 12 ] := ''

procedure TTestHighlighterPas . CheckTokensForLine ( Name : String ; LineIdx : Integer ; ExpTokens : array of TExpTokenInfo ):
    var
        i : Integer
    for i := low ( ExpTokens ) to high ( ExpTokens ) do:
        if ExpTokens [ i ] . Flags * [ etiAttr , etiKind ] = [ etiKind ] then:
            case TtkTokenKind ( ExpTokens [ i ] . ExpKind ) of:
                tkIdentifier:
                    ExpTokens [ i ] . ExpAttr := PasHighLighter . IdentifierAttri
                tkKey:
                    ExpTokens [ i ] . ExpAttr := PasHighLighter . KeyAttri
                tkModifier:
                    ExpTokens [ i ] . ExpAttr := PasHighLighter . ModifierAttri
                tkSymbol:
                    ExpTokens [ i ] . ExpAttr := PasHighLighter . SymbolAttri
                tkString:
                    ExpTokens [ i ] . ExpAttr := PasHighLighter . StringAttri
                tkNumber:
                    ExpTokens [ i ] . ExpAttr := PasHighLighter . NumberAttri
                tkSpace:
                    ExpTokens [ i ] . ExpAttr := PasHighLighter . SpaceAttri
                tkComment:
                    ExpTokens [ i ] . ExpAttr := PasHighLighter . CommentAttri
                else:
                    ExpTokens [ i ] . ExpAttr := nil
            if ExpTokens [ i ] . ExpAttr <> nil then:
                ExpTokens [ i ] . Flags := ExpTokens [ i ] . Flags + [ etiAttr ]
    inherited CheckTokensForLine ( Name , LineIdx , ExpTokens )

procedure TTestHighlighterPas . TestFoldInfo:
    ReCreateEdit

    //  DebugFoldInfo([]);

    {%region}
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] )
    PushBaseName ( 'Text 1 all folds' )

    AssertEquals ( 'Len Prog' , 10 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Proc' , 7 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len IF A' , 2 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len Begin' , 5 , PasHighLighter . FoldLineLength ( 3 , 0 ) )
    AssertEquals ( 'Len if beg' , 2 , PasHighLighter . FoldLineLength ( 5 , 0 ) )
    AssertEquals ( 'Len PrgBeg' , 1 , PasHighLighter . FoldLineLength ( 9 , 0 ) )

    AssertEquals ( 'Len invalid' , - 1 , PasHighLighter . FoldLineLength ( 4 , 0 ) )
    // endif
    AssertEquals ( 'Len // (no hide)' , - 1 , PasHighLighter . FoldLineLength ( 11 , 0 ) )

    //                       Pg pc $I bg $E be w  e  e be  e  //
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 1 , 1 , 0 , 1 , 0 , 0 , 0 , 1 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold ] , [ 1 , 1 , 1 , 1 , 0 , 1 , 0 , 0 , 0 , 1 , 0 , 0 ] )

    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ cfbtSlashComment ] )
    AssertEquals ( 'Len // (with hide)' , 0 , PasHighLighter . FoldLineLength ( 11 , 0 ) )

    //                       Pg pc $I bg $E be w  e  e be  e  //
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 1 , 1 , 0 , 1 , 0 , 0 , 0 , 1 , 0 , 0 ] )
    // TODO: does not include the //
    // includes the //
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold ] , [ 1 , 1 , 1 , 1 , 0 , 1 , 0 , 0 , 0 , 1 , 0 , 1 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold , sfaFoldFold ] , [ 1 , 1 , 1 , 1 , 0 , 1 , 0 , 0 , 0 , 1 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaOneLineOpen , sfaFold , sfaFoldHide ] , [ 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 1 ] )
    {%endregion}

    {%region}
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtBeginEnd ] )
    PopPushBaseName ( 'Text 1 all folds, except cfbtBeginEnd' )

    AssertEquals ( 'Len Prog' , 10 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Proc' , 7 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len IF A' , 2 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len Begin' , 5 , PasHighLighter . FoldLineLength ( 3 , 0 ) )
    AssertEquals ( 'Len if beg (not avail)' , - 1 , PasHighLighter . FoldLineLength ( 5 , 0 ) )
    //AssertEquals('Len PrgBeg', 1, PasHighLighter.FoldLineLength(9,0));

    AssertEquals ( 'Len invalid' , - 1 , PasHighLighter . FoldLineLength ( 4 , 0 ) )
    // endif
    AssertEquals ( 'Len // (no hide)' , - 1 , PasHighLighter . FoldLineLength ( 11 , 0 ) )

    //                       Pg pc $I bg $E be w  e  e be  e  //
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 1 , 1 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 ] )
    {%endregion}

    {%region}
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtBeginEnd , cfbtTopBeginEnd ] )
    PopPushBaseName ( 'Text 1 all folds, except cfbtBeginEnd,cfbtTopBeginEnd' )

    AssertEquals ( 'Len Prog' , 10 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Proc' , 7 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len IF A' , 2 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len Begin (not avail)' , - 1 , PasHighLighter . FoldLineLength ( 3 , 0 ) )
    AssertEquals ( 'Len if beg (not avail)' , - 1 , PasHighLighter . FoldLineLength ( 5 , 0 ) )
    //AssertEquals('Len PrgBeg', 1, PasHighLighter.FoldLineLength(9,0));

    AssertEquals ( 'Len // (no hide)' , - 1 , PasHighLighter . FoldLineLength ( 11 , 0 ) )

    //                       Pg pc $I bg $E be w  e  e be  e  //
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 1 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 ] )
    {%endregion}

    {%region}
    SetLines ( TestTextFoldInfo2 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtRepeat ] , [ cfbtSlashComment ] )
    PopPushBaseName ( 'Text 2 all folds except repeat' )

    AssertEquals ( 'Len Prog' , 7 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Proc' , 5 , PasHighLighter . FoldLineLength ( 1 , 0 ) )

    AssertEquals ( 'Len IFDEF A' , 3 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len Begin' , 4 , PasHighLighter . FoldLineLength ( 2 , 1 ) )
    AssertEquals ( 'Len Try' , 3 , PasHighLighter . FoldLineLength ( 2 , 2 ) )
    AssertEquals ( 'Len ELSE C' , 2 , PasHighLighter . FoldLineLength ( 2 , 3 ) )

    AssertEquals ( 'Len //' , 0 , PasHighLighter . FoldLineLength ( 3 , 0 ) )
    AssertEquals ( 'Finally' , 1 , PasHighLighter . FoldLineLength ( 4 , 0 ) )

    AssertEquals ( 'Len invalid begin end' , - 1 , PasHighLighter . FoldLineLength ( 7 , 0 ) )

    //                       Pg pc 4  // fi e  e  be-
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 4 , 0 , 1 , 0 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold ] , [ 1 , 1 , 4 , 1 , 1 , 0 , 0 , 0 ] )
    {%endregion}

    {%region}
    SetLines ( TestTextFoldInfo3 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ cfbtSlashComment ] )
    PushBaseName ( 'Text 3 (end-last-line)' )

    AssertEquals ( 'Len Unit' , 10 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Intf' , 6 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len type(non)' , - 1 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len var' , 1 , PasHighLighter . FoldLineLength ( 3 , 0 ) )
    AssertEquals ( 'Len const' , 2 , PasHighLighter . FoldLineLength ( 5 , 0 ) )
    AssertEquals ( 'Len Impl' , 1 , PasHighLighter . FoldLineLength ( 8 , 0 ) )
    AssertEquals ( 'Len //' , 0 , PasHighLighter . FoldLineLength ( 9 , 0 ) )

    //                       Un If ty va -  co -  $  Im // e
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 1 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold ] , [ 1 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 1 , 1 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaCloseFold , sfaFold , sfaLastLineClose ] , [ 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 1 ] )
    CheckFoldInfoCounts ( '' , [ sfaLastLineClose ] , [ 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 1 ] )
    {%endregion}

    {%region}
    SetLines ( TestTextFoldInfo4 ( 0 ) )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ cfbtSlashComment ] )
    PushBaseName ( 'Text 4 (mixed group) 0' )

    AssertEquals ( 'Len Prog' , 6 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Proc' , 3 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len IF' , 3 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len beg 1' , 2 , PasHighLighter . FoldLineLength ( 2 , 1 ) )
    AssertEquals ( 'Len beg 2' , 1 , PasHighLighter . FoldLineLength ( 2 , 2 ) )
    AssertEquals ( 'Len //' , 0 , PasHighLighter . FoldLineLength ( 6 , 0 ) )

    //                       Pg Pc 3  e  e  $e //
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 3 , 0 , 0 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold ] , [ 1 , 1 , 3 , 0 , 0 , 0 , 1 ] )
    CheckFoldInfoCounts ( '' , [ sfaCloseFold , sfaFold , sfaLastLineClose ] , [ 0 , 0 , 0 , 0 , 0 , 0 , 2 ] )
    CheckFoldInfoCounts ( '' , [ sfaLastLineClose ] , [ 0 , 0 , 0 , 0 , 0 , 0 , 2 ] )

    SetLines ( TestTextFoldInfo4 ( 1 ) )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ cfbtSlashComment ] )
    PushBaseName ( 'Text 4 (mixed group) 1' )

    AssertEquals ( 'Len Prog' , 6 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Proc' , 3 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len IF' , 3 , PasHighLighter . FoldLineLength ( 2 , 1 ) )
    AssertEquals ( 'Len beg 1' , 2 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len beg 2' , 1 , PasHighLighter . FoldLineLength ( 2 , 2 ) )
    AssertEquals ( 'Len //' , 0 , PasHighLighter . FoldLineLength ( 6 , 0 ) )

    //                       Pg Pc 3  e  e  $e //
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 3 , 0 , 0 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold ] , [ 1 , 1 , 3 , 0 , 0 , 0 , 1 ] )

    SetLines ( TestTextFoldInfo4 ( 2 ) )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ cfbtSlashComment ] )
    PushBaseName ( 'Text 4 (mixed group) 1' )

    AssertEquals ( 'Len Prog' , 6 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Proc' , 3 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len IF' , 3 , PasHighLighter . FoldLineLength ( 2 , 2 ) )
    AssertEquals ( 'Len beg 1' , 2 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len beg 2' , 1 , PasHighLighter . FoldLineLength ( 2 , 1 ) )
    AssertEquals ( 'Len //' , 0 , PasHighLighter . FoldLineLength ( 6 , 0 ) )

    //                       Pg Pc 3  e  e  $e //
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 3 , 0 , 0 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold ] , [ 1 , 1 , 3 , 0 , 0 , 0 , 1 ] )
    {%endregion}

    {%region}
    SetLines ( TestTextFoldInfo5 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ cfbtSlashComment ] )
    PushBaseName ( 'Text 5 (class in generic type)' )

    AssertEquals ( 'Len Unit' , 11 , PasHighLighter . FoldLineLength ( 0 , 0 ) )
    AssertEquals ( 'Len Intf' , 7 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len type' , 6 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len class' , 2 , PasHighLighter . FoldLineLength ( 3 , 0 ) )
    AssertEquals ( 'Len record' , 2 , PasHighLighter . FoldLineLength ( 6 , 0 ) )
    AssertEquals ( 'Len Impl' , 1 , PasHighLighter . FoldLineLength ( 9 , 0 ) )
    AssertEquals ( 'Len //' , 0 , PasHighLighter . FoldLineLength ( 10 , 0 ) )

    //                       un in ty cl pr en re pr en im // en
    CheckFoldOpenCounts ( '' , [ 1 , 1 , 1 , 1 , 0 , 0 , 1 , 0 , 0 , 1 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaOpenFold , sfaFold ] , [ 1 , 1 , 1 , 1 , 0 , 0 , 1 , 0 , 0 , 1 , 1 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaCloseFold , sfaFold , sfaLastLineClose ] , [ 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 ] )
    CheckFoldInfoCounts ( '' , [ sfaLastLineClose ] , [ 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 ] )
    {%endregion}

procedure TTestHighlighterPas . TestExtendedKeywordsAndStrings:
    ReCreateEdit
    SetLines ( [ 'Program A;' , 'var' , ' Foo1: String;' , ' Foo2: AnsiString;' , ' Foo3: WideString;' , ' Foo4: Shortstring;' , ' Foo5: Integer;' , '' , 'Procedure b;' , 'begin' , ' while Foo1 <> '''' do' , ' continue;' , ' exit;' , 'end' , '' , 'begin' , 'end' , '' ] )

    PushBaseName ( 'spsmDefault' )
    PasHighLighter . StringKeywordMode := spsmDefault
    CheckTokensForLine ( 'String' , 2 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey , tkSymbol ] )
    CheckTokensForLine ( 'ansi' , 3 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey , tkSymbol ] )
    CheckTokensForLine ( 'wide' , 4 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey , tkSymbol ] )
    CheckTokensForLine ( 'short' , 5 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey , tkSymbol ] )
    CheckTokensForLine ( 'int' , 6 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    // selftest

    PopPushBaseName ( 'spsmStringOnly' )
    PasHighLighter . StringKeywordMode := spsmStringOnly
    CheckTokensForLine ( 'String' , 2 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey , tkSymbol ] )
    CheckTokensForLine ( 'ansi' , 3 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'wide' , 4 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'short' , 5 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'int' , 6 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    // selftest

    PopPushBaseName ( 'spsmNone' )
    PasHighLighter . StringKeywordMode := spsmNone
    CheckTokensForLine ( 'String' , 2 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'ansi' , 3 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'wide' , 4 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'short' , 5 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'int' , 6 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
    // selftest

    PopPushBaseName ( 'False' )
    PasHighLighter . ExtendedKeywordsMode := False
    CheckTokensForLine ( 'continue' , 11 , [ tkSpace , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'exit' , 12 , [ tkSpace , tkIdentifier , tkSymbol ] )

    PopPushBaseName ( 'True' )
    PasHighLighter . ExtendedKeywordsMode := True
    CheckTokensForLine ( 'continue' , 11 , [ tkSpace , tkKey , tkSymbol ] )
    CheckTokensForLine ( 'exit' , 12 , [ tkSpace , tkKey , tkSymbol ] )

procedure TTestHighlighterPas . TestRaiseAt:
    ReCreateEdit
    // 2
    // 4
    // 6
    SetLines ( [ 'program A;' , 'begin' , ' raise foo at 1;' , ' raise at AT at;' , ' raise at + at AT at.at;' , ' raise at.at at AT + at;' , ' raise at(at, at) AT at + at;' , ' raise at(at, at).at AT at + at;' , ' raise at(at, at) + at AT at + at;' , '' , 'end.' ] )

    {at}
    CheckTokensForLine ( 'foo at 1' , 2 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkNumber , TK_Semi ] )
    {at}
    CheckTokensForLine ( 'at AT at' , 3 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi ] )
    {at}
    CheckTokensForLine ( 'at + at AT at.at' , 4 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )
    {at}
    CheckTokensForLine ( 'at.at AT at + at' , 5 , [ tkSpace , tkKey , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , TK_Semi ] )
    {at}
    CheckTokensForLine ( 'at(at, at) AT at + at' , 6 , [ tkSpace , tkKey , tkSpace , tkIdentifier , TK_Bracket , tkIdentifier , TK_Comma , tkSpace , tkIdentifier , TK_Bracket , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , TK_Semi ] )
    {at}
    CheckTokensForLine ( 'at(at, at).at AT at + at' , 7 , [ tkSpace , tkKey , tkSpace , tkIdentifier , TK_Bracket , tkIdentifier , TK_Comma , tkSpace , tkIdentifier , TK_Bracket , TK_Dot , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , TK_Semi ] )
    {at}
    CheckTokensForLine ( 'at(at, at) + at AT at + at' , 8 , [ tkSpace , tkKey , tkSpace , tkIdentifier , TK_Bracket , tkIdentifier , TK_Comma , tkSpace , tkIdentifier , TK_Bracket , tkSpace , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , TK_Semi ] )

procedure TTestHighlighterPas . TestContextForProcModifiers:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    for i := 0 to $10 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]
        if ( i and $08 ) = 0 then:
            AFolds := AFolds - [ cfbtClassSection ]

        {%region message modifier for procedure}
        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type TFoo=class' , 'message: message;' , 'Procedure message(message: message); message 100;' , 'property message: message read message;' , 'end;' , 'var' , ' message: message;' , 'Procedure message(message: message);' ] )
        CheckTokensForLine ( 'class field' , 2 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        // "Procedure",  " ", "message", "("
        // "message",, ":", " ", "message"
        // ")", ";", " "
        // "message" as key
        CheckTokensForLine ( 'class, proc message' , 3 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkModifier , tkSpace , tkNumber , tkSymbol ] )
        CheckTokensForLine ( 'property' , 4 , [ tkKey , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier ] )

        CheckTokensForLine ( 'var' , 7 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        // "Procedure",  " ", "message", "("
        // "message",, ":", " ", "message"
        // ")", ";"
        CheckTokensForLine ( 'procedure' , 8 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol ] )

        {%endregion}

procedure TTestHighlighterPas . TestContextForProcModifiers2:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i , j : Integer
        n : String
    ReCreateEdit
    for i := 0 to $10 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]
        if ( i and $08 ) = 0 then:
            AFolds := AFolds - [ cfbtProcedure ]

        EnableFolds ( AFolds )
        // 0
        // 5
        // 9
        // after the FIRST semicolon => still modifier
        // 15
        // 20
        // 23
        // 26
        // 30
        // 34
        // 40
        // 45
        // 50
        // in []
        // 53
        // no semicolon
        // 56
        // not a modifire / not currently
        // anonym
        // 62
        SetLines ( [ 'Unit A; interface' , 'type' , 'cdecl=function(cdecl:cdecl):cdecl;cdecl;' , 'type' , 'Stdcall=class(cdecl)' , 'function Stdcall(Stdcall:Stdcall):Stdcall;Stdcall;deprecated;' , 'property cdecl:cdecl read cdecl;' , 'end;' , '' , 'TProc1 = procedure(deprecated: deprecated); experimental deprecated;' , 'deprecated = deprecated;' , 'TProc1 = procedure(deprecated: deprecated); deprecated '''' experimental;' , 'deprecated = deprecated;' , 'TProc2 = procedure(deprecated: deprecated) experimental deprecated;' , 'platform;' , 'TProc4 = procedure(deprecated: deprecated); cdecl; experimental deprecated;' , 'deprecated = deprecated;' , 'TProc3 = procedure(deprecated: deprecated) cdecl; experimental deprecated ''oue'' platform;' , 'deprecated = deprecated;' , 'TProc5 = procedure(deprecated: deprecated) of object; stdcall; experimental deprecated;' , 'deprecated = deprecated;' , '' , '' , 'deprecated = class(deprecated)' , 'TProc1 = procedure(deprecated: deprecated); experimental deprecated;' , 'deprecated = deprecated;' , 'TProc1 = procedure(deprecated: deprecated); deprecated '''' experimental;' , 'deprecated = deprecated;' , 'TProc2 = procedure(deprecated: deprecated) experimental deprecated;' , 'deprecated = deprecated;' , 'TProc4 = procedure(deprecated: deprecated); cdecl; experimental deprecated;' , 'deprecated = deprecated;' , 'TProc3 = procedure(deprecated: deprecated) cdecl; experimental deprecated ''oue'' platform;' , 'deprecated = deprecated;' , 'TProc5 = procedure(deprecated: deprecated) of object; stdcall; experimental deprecated;' , 'deprecated = deprecated;' , 'end deprecated ''ee'' experimental;' , '' , '' , 'cdecl=record' , 'function cdecl(cdecl:cdecl):cdecl;cdecl;deprecated;' , 'end;' , '' , 'var' , 'Stdcall:function(cdecl:cdecl):cdecl;cdecl;' , 'var' , 'cdecl:cdecl;' , '' , 'function Stdcall(cdecl:cdecl):cdecl;cdecl;' , 'var' , 'cdecl:cdecl deprecated;' , 'function Stdcall(cdecl:cdecl):cdecl;cdecl;deprecated;' , '' , 'function Stdcall:cdecl;[cdecl];' , 'procedure Stdcall; [cdecl];' , '' , 'function Stdcall:cdecl cdecl;' , 'function Stdcall():cdecl cdecl;' , 'procedure Stdcall cdecl;' , 'procedure Stdcall() cdecl;' , 'function Stdcall:cdecl [cdecl];' , '' , 'implementation' , 'procedure foo cdecl;' , 'begin' , ' procedure() cdecl begin end();' , ' procedure() [cdecl] begin end();' , 'end' , '' , '' ] )

        // cdecl=function
        // (cdecl:cdecl)
        // :cdecl;cdecl;
        CheckTokensForLine ( 'type cdecl' , 2 , [ tkIdentifier , TK_Equal , tkKey , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Semi , tkModifier , TK_Semi ] )

        // Stdcall=class
        // (cdecl)
        CheckTokensForLine ( 'StdCall=class' , 4 , [ tkIdentifier , TK_Equal , tkKey , TK_Bracket , tkIdentifier , TK_Bracket ] )

        // function cdecl
        // (cdecl:cdecl)
        // :cdecl;cdecl;
        //deprecated;
        CheckTokensForLine ( 'function/method cdecl' , 5 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Semi , tkModifier , TK_Semi , tkModifier , TK_Semi ] )

        CheckTokensForLine ( 'property' , 6 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi ] )

        CheckTokensForLine ( 'TProc1 = procedure(deprecated: deprecated); experimental deprecated;' , 9 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _Semi , _ , _M , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 10 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc1 = procedure(deprecated: deprecated); deprecated '''' experimental;' , 11 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _Semi , _ , _M , _ , _Str , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 12 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc2 = procedure(deprecated: deprecated) experimental deprecated;' , 13 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _ , _M , _ , _M , _Semi ] )
        CheckTokensForLine ( 'platform;' , 14 , [ tkModifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc4 = procedure(deprecated: deprecated); cdecl; experimental deprecated;' , 15 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 16 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc3 = procedure(deprecated: deprecated) cdecl; experimental deprecated ''oue'' platform;' , 17 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _ , _M , _Semi , _ , _M , _ , _M , _ , _Str , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 18 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc5 = procedure(deprecated: deprecated) of object; stdcall; experimental deprecated;' , 19 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _ , _K , _ , _K , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 20 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )

        CheckTokensForLine ( 'deprecated = class(deprecated)' , 23 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Close ] )
        CheckTokensForLine ( 'TProc1 = procedure(deprecated: deprecated); experimental deprecated;' , 9 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _Semi , _ , _M , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 10 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc1 = procedure(deprecated: deprecated); deprecated '''' experimental;' , 11 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _Semi , _ , _M , _ , _Str , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 12 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc2 = procedure(deprecated: deprecated) experimental deprecated;' , 13 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _ , _M , _ , _M , _Semi ] )
        CheckTokensForLine ( 'platform;' , 14 , [ tkModifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc4 = procedure(deprecated: deprecated); cdecl; experimental deprecated;' , 15 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 16 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc3 = procedure(deprecated: deprecated) cdecl; experimental deprecated ''oue'' platform;' , 17 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _ , _M , _Semi , _ , _M , _ , _M , _ , _Str , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 18 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'TProc5 = procedure(deprecated: deprecated) of object; stdcall; experimental deprecated;' , 19 , [ _I , _ , _Eq , _ , _K , _Open , _I , _Col , _ , _I , _Close , _ , _K , _ , _K , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _Semi ] )
        CheckTokensForLine ( 'deprecated = deprecated;' , 20 , [ tkIdentifier , _ , TK_Equal , _ , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'end deprecated ''ee'' experimental;' , 36 , [ _K , _ , _M , _ , _Str , _ , _M , _Semi ] )

        // Stdcall=record
        CheckTokensForLine ( 'StdCall=record' , 39 , [ tkIdentifier , TK_Equal , tkKey ] )

        // function cdecl
        // (cdecl:cdecl)
        // :cdecl;cdecl;
        //deprecated;
        CheckTokensForLine ( 'funciton in record' , 40 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Semi , tkModifier , TK_Semi , tkModifier , TK_Semi ] )

        // Stdcall:function
        // (cdecl:cdecl)
        // :cdecl;cdecl;
        CheckTokensForLine ( 'var cdecl function' , 44 , [ tkIdentifier , TK_Equal , tkKey , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Semi , tkModifier , TK_Semi ] )

        //cdecl:cdecl;
        CheckTokensForLine ( 'var cdecl:cdecl' , 46 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )

        // function StdCall
        // (cdecl:cdecl)
        // :cdecl;cdecl;
        CheckTokensForLine ( 'function' , 48 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Semi , tkModifier , TK_Semi ] )

        //cdecl:cdecl
        //deprecated;
        CheckTokensForLine ( 'var cdecl deprecated:cdecl' , 50 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi ] )

        // function StdCall
        // (cdecl:cdecl)
        // :cdecl;
        // cdecl;
        //deprecated;
        CheckTokensForLine ( 'function deprecated' , 51 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Semi , tkModifier , TK_Semi , tkModifier , TK_Semi ] )

        CheckTokensForLine ( 'function Stdcall:cdecl;[cdecl];' , 53 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , TK_Semi , TK_Bracket , tkModifier , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( 'procedure Stdcall; [cdecl];' , 54 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkSpace , TK_Bracket , tkModifier , TK_Bracket , TK_Semi ] )

        CheckTokensForLine ( 'function Stdcall:cdecl cdecl;' , 56 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi ] )
        CheckTokensForLine ( 'function Stdcall():cdecl cdecl;' , 57 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , TK_Bracket , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi ] )
        CheckTokensForLine ( 'procedure Stdcall cdecl;' , 58 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSpace , tkModifier , TK_Semi ] )
        CheckTokensForLine ( 'procedure Stdcall() cdecl;' , 59 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , TK_Bracket , tkSpace , tkModifier , TK_Semi ] )
        // not a modifire / not currently
        {maybe modifier in future fpc version?}
        CheckTokensForLine ( 'function Stdcall:cdecl [cdecl];' , 60 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , tkSpace , TK_Bracket , tkIdentifier , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( 'procedure foo cdecl;' , 63 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSpace , tkModifier , TK_Semi ] )

        CheckTokensForLine ( ' procedure() cdecl begin end();' , 65 , [ tkSpace , tkKey , TK_Bracket , TK_Bracket , tkSpace , tkModifier , tkSpace , tkKey , tkSpace , tkKey , TK_Bracket , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' procedure() [cdecl] begin end();' , 66 , [ tkSpace , tkKey , TK_Bracket , TK_Bracket , tkSpace , TK_Bracket , tkModifier , TK_Bracket , tkSpace , tkKey , tkSpace , tkKey , TK_Bracket , TK_Bracket , TK_Semi ] )

        for j := 0 to 6 do:
            case j of:
                0:
                    n := 'overload'
                1:
                    n := 'assembler'
                2:
                    n := 'alias'
                3:
                    n := 'inline'
                4:
                    n := 'weakexternal'
                5:
                    n := 'compilerproc'
                6:
                    n := 'forward'

            SetLines ( [ 'Unit A; interface' , 'var' , n + ':function:' + n + ';' + n + ':' + n + ';' , 'type' , n + '=function:' + n + ';' + n + ':' + n + ';' , 'function ' + n + ':' + n + ';' + n + ';' , 'type' , n + '=class(' + n + ') public' , n + ':function:' + n + ';' + n + ':' + n + ';' , 'function ' + n + ':' + n + ';' + n + ';' , 'end;' , '' ] )

            CheckTokensForLine ( n + ':function:' + n + ';' + n + ':' + n + ';' , 2 , [ tkIdentifier , TK_Colon , tkKey , TK_Colon , tkIdentifier , TK_Semi , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
            CheckTokensForLine ( n + '=function:' + n + ';' + n + ':' + n + ';' , 4 , [ tkIdentifier , TK_Colon , tkKey , TK_Colon , tkIdentifier , TK_Semi , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
            CheckTokensForLine ( 'function ' + n + ':' + n + ';' + n + ';' , 5 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , TK_Semi , tkModifier , TK_Semi ] )

            CheckTokensForLine ( n + ':function:' + n + ';' + n + ':' + n + ';' , 8 , [ tkIdentifier , TK_Colon , tkKey , TK_Colon , tkIdentifier , TK_Semi , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
            if j = 6 then:
                continue
            CheckTokensForLine ( 'function ' + n + ':' + n + ';' + n + ';' , 9 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , TK_Semi , tkModifier , TK_Semi ] )

procedure TTestHighlighterPas . TestContextForProcModifiersName:
    var
        p : TLazEditHighlighterAttributesModifier
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    ReCreateEdit
    p := FAttrProcName
    // 4
    // 8
    // just a public field
    // just a public field
    // 12
    // external keyword_NAME const_NAME
    // external foo keyword_NAME const_NAME
    SetLines ( [ 'Unit A; interface' , 'procedure name; external ''name'' name ''name'';' , 'procedure name; public name ''name'';' , ' begin end;' , 'function name: name; external ''name'' name ''name'';' , 'function name: name; public name ''name'';' , ' begin end;' , '' , 'type TFoo = class ' , 'procedure name; public name: name;' , 'function name: name; public name: name;' , 'end;' , '' , 'procedure name; external name name;' , 'procedure name; external foo name name;' , '' ] )

    for i := 0 to $3F do:
        AFolds := [ ]
        if ( i and $20 ) = 0 then:
            AFolds := [ cfbtBeginEnd .. cfbtNone ] - [ cfbtUnitSection , cfbtProcedure , cfbtVarBlock , cfbtClass , cfbtClassSection ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds + [ cfbtUnitSection ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds + [ cfbtProcedure ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds + [ cfbtVarBlock ]
        if ( i and $08 ) = 0 then:
            AFolds := AFolds + [ cfbtClass ]
        if ( i and $10 ) = 0 then:
            AFolds := AFolds + [ cfbtClassSection ]

        EnableFolds ( AFolds )

        CheckTokensForLine ( 'procedure name; external ''name'' name ''name'';' , 1 , [ tkKey , tkSpace , tkIdentifier + p , TK_Semi , tkSpace , tkModifier , tkSpace , tkString , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
        CheckTokensForLine ( 'procedure name; public name ''name'';' , 2 , [ tkKey , tkSpace , tkIdentifier + p , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )

        CheckTokensForLine ( 'function name: name; external ''name'' name ''name'';' , 4 , [ tkKey , tkSpace , tkIdentifier + p , TK_Colon , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkString , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
        CheckTokensForLine ( 'function name: name; public name ''name'';' , 5 , [ tkKey , tkSpace , tkIdentifier + p , TK_Colon , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )

        CheckTokensForLine ( 'CLASS: procedure name; public name: name;' , 9 , [ tkKey , tkSpace , tkIdentifier + p , TK_Semi , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( 'CLASS: function name: name; public name: name;' , 10 , [ tkKey , tkSpace , tkIdentifier + p , TK_Colon , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )

        CheckTokensForLine ( 'procedure name; external name name;' , 13 , [ tkKey , tkSpace , tkIdentifier + p , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )

        CheckTokensForLine ( 'procedure name; external foo name name;' , 14 , [ tkKey , tkSpace , tkIdentifier + p , TK_Semi , tkSpace , tkModifier , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )

procedure TTestHighlighterPas . TestContextForVarModifiers:
    var
        n , s : String
        AFolds : TPascalCodeFoldBlockTypes
        i , j , k : Integer
        se : TExpTokenInfo
    ReCreateEdit
    for k := 0 to 1 do:
        for i := 0 to 7 do:
            case i of:
                0:
                    n := 'name'
                1:
                    n := 'public'
                2:
                    n := 'external'
                3:
                    n := 'export'
                4:
                    n := 'cvar'
                5:
                    n := 'deprecated'
                6:
                    n := 'default'
                7:
                    n := 'absolute'
            case k of:
                0:
                    s := ';'
                    se := _Semi
                1:
                    s := '{}'
                    se := tkComment

            // Line 3:
            // Line 13:
            //n+':'+n+s+'cvar; external name ''name'';',
            //n+':'+n+s+'cvar; external ''name'' name ''name'';',
            // just another variable
            // Line 23:
            // var public: public = public + public; public;
            //n+':'+n+'=1; external;',
            //n+':'+n+'=1; external ''name'';',
            //n+':'+n+'=1; external name ''name'';',
            //n+':'+n+'=1; external ''name'' name ''name'';',
            // Line 33:
            // Line 43:
            // Line 48:
            // just another type
            // Line 50:
            // just another const
            // key CVAR
            // key CVAR
            // key public
            // key public name
            // NOT for "public"
            // Line 60:
            // just another field
            // just another public field
            // just another public field
            // just another type
            // just another const
            SetLines ( [ 'Unit A; interface' , '' , 'var ' , n + ':' + n + s + ' public;' , n + ':' + n + s + ' public name ''name'';' , n + ':' + n + s + ' external;' , n + ':' + n + s + ' external ''name'';' , n + ':' + n + s + ' external name ''name'';' , n + ':' + n + s + ' external ''name'' name ''name'';' , n + ':' + n + s + ' export;' , n + ':' + n + s + ' export name ''name'';' , '' , '' , n + ':' + n + s + 'cvar; public;' , n + ':' + n + s + 'cvar; public name ''name'';' , n + ':' + n + s + 'cvar; external;' , n + ':' + n + s + 'cvar; external ''name'';' , '' , '' , n + ':' + n + s + 'cvar; export;' , n + ':' + n + s + 'cvar; export name ''name'';' , n + ':' + n + s + 'cvar; cvar: cvar; name: name; var' , '' , n + ':' + n + '=' + n + '+' + n + '; public;' , n + ':' + n + '=1; public name ''name'';' , '' , '' , '' , '' , n + ':' + n + '=1; export;' , n + ':' + n + '=1; export name ''name'';' , '' , '' , n + ':' + n + ' deprecated; public;' , n + ':' + n + ' deprecated; public name ''name'';' , n + ':' + n + ' deprecated; external;' , n + ':' + n + ' deprecated; external ''name'';' , n + ':' + n + ' deprecated; external name ''name'';' , n + ':' + n + ' deprecated; external ''name'' name ''name'';' , n + ':' + n + ' deprecated; export;' , n + ':' + n + ' deprecated; export name ''name'';' , '' , '' , n + ':' + n + ' absolute ' + n + ';' , '' , '' , '' , 'type' , n + '=' + n + '; ' + n + '=' + n + ';' , 'const' , n + '=' + n + '; ' + n + '=' + n + ';' , n + ':' + n + '=' + n + '; cvar;' , n + ':' + n + '=' + n + '; cvar; public;' , n + ':' + n + '=' + n + '; public;' , n + ':' + n + '=' + n + '; public name ''name'';' , '' , '' , '' , '' , 'type TFoo = class ' , n + ':' + n + '; ' + n + ':' + n + '; public private' , n + ':' + n + '; public ' + n + ':' + n + '; public private' , 'var ' + n + ':' + n + '; public ' + n + ':' + n + '; public private' , 'type ' + n + ':' + n + '; ' + n + ':' + n + '; public private' , 'const ' + n + ':' + n + '=' + n + '; ' + n + ':' + n + '=' + n + '; public private' , '' , 'end;' , '' ] )

            for j := 0 to $1F do:
                AFolds := [ ]
                if ( j and $10 ) = 0 then:
                    AFolds := [ cfbtBeginEnd .. cfbtNone ] - [ cfbtUnitSection , cfbtVarBlock , cfbtClass , cfbtClassSection ]
                if ( j and $01 ) = 0 then:
                    AFolds := AFolds + [ cfbtUnitSection ]
                if ( j and $02 ) = 0 then:
                    AFolds := AFolds + [ cfbtVarBlock ]
                if ( j and $04 ) = 0 then:
                    AFolds := AFolds + [ cfbtClass ]
                if ( j and $08 ) = 0 then:
                    AFolds := AFolds + [ cfbtClassSection ]
                EnableFolds ( AFolds )

                CheckTokensForLine ( n + ':' + n + '; public;' , 3 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '; public name ''name'';' , 4 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '; external;' , 5 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '; external ''name'';' , 6 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '; external name ''name'';' , 7 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '; external ''name'' name ''name'';' , 8 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkSpace , tkModifier , tkSpace , tkString , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '; export;' , 9 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '; export name ''name'';' , 10 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )

                {cvar}
                CheckTokensForLine ( n + ':' + n + ';cvar; public;' , 13 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                {cvar}
                CheckTokensForLine ( n + ':' + n + ';cvar; public name ''name'';' , 14 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkModifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                {cvar}
                CheckTokensForLine ( n + ':' + n + ';cvar; external;' , 15 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                {cvar}
                CheckTokensForLine ( n + ':' + n + ';cvar; external ''name'';' , 16 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkModifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                //      CheckTokensForLine(n+':'+n+';cvar; external name ''name'';', 17,
                //        tkModifier, tkSpace, tkModifier, tkSpace, tkString, TK_Semi
                //       [tkIdentifier, TK_Colon, tkIdentifier, se, tkSpace,     tkModifier {cvar}, TK_Semi, tkSpace,
                //       ]);
                //      CheckTokensForLine(n+':'+n+';cvar; external ''name'' name ''name'';', 18,
                //       [tkIdentifier, TK_Colon, tkIdentifier, se, tkSpace,     tkModifier {cvar}, TK_Semi, tkSpace,
                //        tkModifier, tkSpace, tkString, tkSpace, tkModifier, tkSpace, tkString, TK_Semi
                //       ]);
                {cvar}
                CheckTokensForLine ( n + ':' + n + ';cvar; export;' , 19 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                {cvar}
                CheckTokensForLine ( n + ':' + n + ';cvar; export name ''name'';' , 20 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkModifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                // just another var:
                {cvar}
                CheckTokensForLine ( n + ':' + n + ';cvar; cvar: cvar; name: name; var' , 21 , [ tkIdentifier , TK_Colon , tkIdentifier , se , tkModifier , TK_Semi , tkSpace , tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkkey ] )

                (* TODO: deprecated and absolute
  var x: byte = deprecated + deprecated;       // const deprecated
  var x: byte = deprecated  deprecated 'old';  // actually deprecated
*)
                if not ( i in [ 5 , 7 ] ) then:
                    CheckTokensForLine ( n + ':' + n + '=n+n; public;' , 23 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkIdentifier , tkSymbol , tkIdentifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '=1; public name ''name'';' , 24 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkNumber , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                //      CheckTokensForLine(n+':'+n+'=1; external;', 25,
                //       [tkIdentifier, TK_Colon, tkIdentifier, TK_Equal, tkNumber, TK_Semi, tkSpace,
                //        tkModifier, TK_Semi
                //       ]);
                //      CheckTokensForLine(n+':'+n+'=1; external ''name'';', 26,
                //       [tkIdentifier, TK_Colon, tkIdentifier, TK_Equal, tkNumber, TK_Semi, tkSpace,
                //        tkModifier, tkSpace, tkString, TK_Semi
                //       ]);
                //      CheckTokensForLine(n+':'+n+'=1; external name ''name'';', 27,
                //       [tkIdentifier, TK_Colon, tkIdentifier, TK_Equal, tkNumber, TK_Semi, tkSpace,
                //        tkModifier, tkSpace, tkModifier, tkSpace, tkString, TK_Semi
                //       ]);
                //      CheckTokensForLine(n+':'+n+'=1; external ''name'' name ''name'';', 28,
                //       [tkIdentifier, TK_Colon, tkIdentifier, TK_Equal, tkNumber, TK_Semi, tkSpace,
                //        tkModifier, tkSpace, tkString, tkSpace, tkModifier, tkSpace, tkString, TK_Semi
                //       ]);
                CheckTokensForLine ( n + ':' + n + '=1; export;' , 29 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkNumber , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( n + ':' + n + '=1; export name ''name'';' , 30 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkNumber , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )

                {depr}
                CheckTokensForLine ( n + ':' + n + ' deprecated; public;' , 33 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                {depr}
                CheckTokensForLine ( n + ':' + n + ' deprecated; public name ''name'';' , 34 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                {depr}
                CheckTokensForLine ( n + ':' + n + ' deprecated; external;' , 35 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                {depr}
                CheckTokensForLine ( n + ':' + n + ' deprecated; external ''name'';' , 36 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                {depr}
                CheckTokensForLine ( n + ':' + n + ' deprecated; external name ''name'';' , 37 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                {depr}
                CheckTokensForLine ( n + ':' + n + ' deprecated; external ''name'' name ''name'';' , 38 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkString , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                {depr}
                CheckTokensForLine ( n + ':' + n + ' deprecated; export;' , 39 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                {depr}
                CheckTokensForLine ( n + ':' + n + ' deprecated; export name ''name'';' , 40 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )

                {absolute}
                CheckTokensForLine ( n + ':' + n + ' absolute ' + n + ';' , 43 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )

                //TYPE / just another type
                CheckTokensForLine ( n + '=' + n + '; ' + n + '=' + n + ';' , 48 , [ tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi ] )

                // const
                // just another const
                CheckTokensForLine ( n + '=' + n + '; ' + n + '=' + n + ';' , 50 , [ tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi ] )
                // key CVAR
                CheckTokensForLine ( n + ':' + n + '=' + n + '; cvar;' , 51 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )

                if ( strlicomp ( pchar ( n ) , pchar ( 'public' ) , 6 ) = 0 ) or ( strlicomp ( pchar ( n ) , pchar ( 'export' ) , 6 ) = 0 ) then:
                    continue
                // NOT for "public"
                // key CVAR
                CheckTokensForLine ( n + ':' + n + '=' + n + '; cvar; public;' , 52 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                // key public
                CheckTokensForLine ( n + ':' + n + '=' + n + '; public;' , 53 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                // key public name
                CheckTokensForLine ( n + ':' + n + '=' + n + '; public name ''name'';' , 54 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )

                // NOT for "public"
                {public}
                {private}
                CheckTokensForLine ( '#CLASS#' + n + ':' + n + '; ' + n + ':' + n + '; public private' , 60 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkSpace , tkKey , tkSpace , tkKey ] )
                {public}
                {public}
                {private}
                CheckTokensForLine ( '#CLASS#' + n + ':' + n + '; public ' + n + ':' + n + '; public private' , 61 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkSpace , tkKey , tkSpace , tkKey ] )
                {var}
                {public}
                {public}
                {private}
                CheckTokensForLine ( '#CLASS#' + 'var ' + n + ':' + n + '; public ' + n + ':' + n + '; public private' , 62 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkSpace , tkKey , tkSpace , tkKey ] )
                {type}
                {public}
                {private}
                CheckTokensForLine ( '#CLASS#' + 'type ' + n + '=' + n + '; ' + n + '=' + n + '; public private' , 63 , [ tkKey , tkSpace , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkKey , tkSpace , tkKey ] )
                // just another const
                {const}
                {public}
                {private}
                CheckTokensForLine ( '#CLASS#' + 'const ' + n + ':' + n + '=' + n + '; ' + n + ':' + n + '=' + n + '; public private' , 64 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkIdentifier , TK_Semi , tkSpace , tkKey , tkSpace , tkKey ] )

procedure TTestHighlighterPas . TestContextForVarModifiers2:
    FKeepAllModifierAttribs := False
    FKeepGenericModifierAttribs := False
    ReCreateEdit
    PasHighLighter . ProcedureHeaderName . Clear
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] )
    // external const_NAME keyword_NAME const_NAME
    // external const_NAME keyword_NAME const_NAME
    SetLines ( [ 'Unit A; interface' , 'var' , 'name: name; external name name;' , 'name: name; external foo name name;' , 'foo:function(cvar:cvar=cvar):cvar; cvar;' , '' ] )

    CheckTokensForLine ( 'name: name; external name name;' , 2 , [ tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )

    CheckTokensForLine ( 'name: name; external foo name name;' , 3 , [ tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkModifier , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )

    CheckTokensForLine ( 'foo:function(cvar:cvar=cvar):cvar; cvar;' , 4 , [ tkIdentifier , _Col , tkKey , _Open , tkIdentifier , _Col , tkIdentifier , _Eq , tkIdentifier , _Close , _Col , tkIdentifier , _Semi , _ , tkModifier , _Semi ] )

    (* The below all compiles / every cval, public, external, export is a modifier *)
    //0
    //2
    // 7
    // 12
    // 18
    // 23
    // the procedure name public is not modifier
    // 33
    // 38
    // 43
    // 49
    // 54
    // 61
    // 66
    // 71
    SetLines ( [ 'program project1; {$Mode objfpc}' , 'var' , 'a1: byte; public;' , 'a2: byte; public name ''a2'';' , 'a3: byte; cvar; public;' , 'a4: byte; cvar; public name ''a4'';' , '' , 'a5: byte public;' , 'a6: byte public name ''a6'';' , 'a7: byte cvar; public;' , 'a8: byte cvar; public name ''a8'';' , '' , 'a11: byte = 1; public;' , 'a12: byte = 1; public name ''a12'';' , 'a13: byte = 1; cvar; public;' , 'a14: byte = 1; cvar; public name ''a14'';' , '' , 'const' , 'c1: byte = 1; public;' , 'c2: byte = 1; public name ''c2'';' , 'c3: byte = 1; cvar; public;' , 'c4: byte = 1; cvar; public name ''c4'';' , '' , 'procedure p1; public;' , 'begin end;' , 'procedure p2; public name ''p2'';' , 'begin end;' , 'procedure p3 public;' , 'begin end;' , 'procedure p4 public name ''p4'';' , 'begin end;' , 'procedure public() public; begin end;' , 'var' , 'ea1: byte; export;' , 'ea2: byte; export name ''ea2'';' , 'ea3: byte; cvar; export;' , 'ea4: byte; cvar; export name ''ea4'';' , '' , 'e5: byte export;' , 'e6: byte export name ''ea6'';' , 'e7: byte cvar; export;' , 'e8: byte cvar; export name ''ea8'';' , '' , 'ea11: byte = 1; export;' , 'ea12: byte = 1; export name ''ea12'';' , 'ea13: byte = 1; cvar; export;' , 'ea14: byte = 1; cvar; export name ''ea14'';' , '' , 'const' , 'ec1: byte = 1; export;' , 'ec2: byte = 1; export name ''ec2'';' , 'ec3: byte = 1; cvar; export;' , 'ec4: byte = 1; cvar; export name ''ec4'';' , '' , 'procedure ep1; export;' , 'begin end;' , 'procedure ep3 export;' , 'begin end;' , '' , '' , 'var' , 'xa1: byte; external;' , 'xa2: byte; external name ''xa2'';' , 'xa3: byte; cvar; external;' , 'xa4: byte; cvar; external ''xa4'';' , '' , 'x5: byte external;' , 'x6: byte external name ''xa6'';' , 'x7: byte cvar; external;' , 'x8: byte cvar; external ''xa8'';' , '' , 'procedure xp1; external;' , 'procedure xp2; external name ''xp2'';' , 'procedure xp3 external;' , 'procedure xp4 external name ''xp4'';' , '' , 'begin end.' ] )
    // public
    //                         a   :        byte ;        pub/cvar
    CheckTokensForLine ( '' , 2 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 3 , [ _I , _Col , _ , _I , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 4 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 5 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    //                         a   :        byte          pub/cvar
    CheckTokensForLine ( '' , 7 , [ _I , _Col , _ , _I , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 8 , [ _I , _Col , _ , _I , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 9 , [ _I , _Col , _ , _I , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 10 , [ _I , _Col , _ , _I , _ , _M , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    //                         a   :        byte    =      1          ;        pub/cvar
    CheckTokensForLine ( '' , 12 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 13 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 14 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 15 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    //const
    CheckTokensForLine ( '' , 18 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 19 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 20 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 21 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    //                         proc   p1   ;        public
    CheckTokensForLine ( '' , 23 , [ _K , _ , _I , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 25 , [ _K , _ , _I , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 27 , [ _K , _ , _I , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 29 , [ _K , _ , _I , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 31 , [ _K , _ , _I , _Open , _Close , _ , _M , _Semi , _ , _K , _ , _K , _Semi ] )

    // export
    //                         a   :        byte ;        exp/cvar
    CheckTokensForLine ( '' , 33 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 34 , [ _I , _Col , _ , _I , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 35 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 36 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    //                         a   :        byte          exp/cvar
    CheckTokensForLine ( '' , 38 , [ _I , _Col , _ , _I , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 39 , [ _I , _Col , _ , _I , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 40 , [ _I , _Col , _ , _I , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 41 , [ _I , _Col , _ , _I , _ , _M , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    //                         a   :        byte    =      1          ;        pub/cvar
    CheckTokensForLine ( '' , 43 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 44 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 45 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 46 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    //const
    CheckTokensForLine ( '' , 49 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 50 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 51 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 52 , [ _I , _Col , _ , _I , _ , _Eq , _ , tkNumber , _Semi , _ , _M , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    //                         proc   p1   ;        export
    CheckTokensForLine ( '' , 54 , [ _K , _ , _I , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 56 , [ _K , _ , _I , _ , _M , _Semi ] )

    // external
    //                         a   :        byte ;        ext/cvar
    CheckTokensForLine ( '' , 61 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 62 , [ _I , _Col , _ , _I , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 63 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 64 , [ _I , _Col , _ , _I , _Semi , _ , _M , _Semi , _ , _M , _ , tkString , _Semi ] )
    //                         a   :        byte          ext/cvar
    CheckTokensForLine ( '' , 66 , [ _I , _Col , _ , _I , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 67 , [ _I , _Col , _ , _I , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 68 , [ _I , _Col , _ , _I , _ , _M , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 69 , [ _I , _Col , _ , _I , _ , _M , _Semi , _ , _M , _ , tkString , _Semi ] )
    //                         proc   p1   ;        external
    CheckTokensForLine ( '' , 71 , [ _K , _ , _I , _Semi , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 72 , [ _K , _ , _I , _Semi , _ , _M , _ , _M , _ , tkString , _Semi ] )
    CheckTokensForLine ( '' , 73 , [ _K , _ , _I , _ , _M , _Semi ] )
    CheckTokensForLine ( '' , 74 , [ _K , _ , _I , _ , _M , _ , _M , _ , tkString , _Semi ] )

procedure TTestHighlighterPas . TestContextForProperties:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    FKeepGenericModifierAttribs := False
    for i := 0 to $10 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]
        if ( i and $08 ) = 0 then:
            AFolds := AFolds - [ cfbtClassSection ]

        {%region property and index}
        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type TFoo = class' , 'property Index[Index: Integer]: Integer read GetIndex write SetIndex Index 3;' , '' ] )
        // "property",  " ", "Index", "["
        // "Index",, ":", " ", "Integer"
        // "]", ":", " ", "Integer"
        // " ", 'read', " ", "GetIndex"
        // " ", 'write', " ", "SetIndex"
        // '" ", "INDEX" (key), " ", "3"
        CheckTokensForLine ( 'property with index' , 2 , [ tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkNumber , tkSymbol ] )

        SetLines ( [ 'Unit A; interface' , 'type TFoo = class' , 'property AnIndex[Index: Index]: Index read Index write Index Index 3;' , '' ] )
        // "property",  " ", "AnIndex", "["
        // "Index",, ":", " ", "Index"
        // "]", ":", " ", "Index"
        // " ", 'read', " ", "Index"
        // " ", 'write', " ", "Index"
        // '" ", "INDEX" (key), " ", "3"
        CheckTokensForLine ( 'property with index 2' , 2 , [ tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkNumber , tkSymbol ] )

        SetLines ( [ 'Unit A; interface' , 'type' , 'Index = Integer;' , 'Foo = Index;' , '' , 'var' , 'Foo, Index: Index;' , 'Index: Index;' , '' ] )
        CheckTokensForLine ( 'index outside property' , 2 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'index outside property' , 3 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'index outside property' , 6 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'index outside property' , 7 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )

        {%endregion}

        {%region property and read/write}
        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type TFoo = class' , 'property read[read: read]: read read read write read;' , '' ] )
        // "property",  " ", "read", "["
        // "read",, ":", " ", "read"
        // "]", ":", " ", "read"
        // " ", 'READ', " ", "read"
        // " ", 'write', " ", "read"
        CheckTokensForLine ( 'property "read"' , 2 , [ tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol ] )

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type TFoo = class' , 'property write[write: write]: write read write write write;' , '' ] )
        // "property",  " ", "write", "["
        // "write",, ":", " ", "write"
        // "]", ":", " ", "write"
        // " ", 'read', " ", "write"
        // " ", 'write', " ", "write"
        CheckTokensForLine ( 'property "write"' , 2 , [ tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol ] )
        {%endregion}

        {%region property and default}
        ReCreateEdit
        EnableFolds ( AFolds )
        {8}
        {9}
        {10}
        {11}
        {12}
        // property could read a field inside an embedded record
        {13}
        {14}
        {15}
        {16}
        SetLines ( [ 'Unit A;{$mode objfpc} interface' , 'type TFoo = class' , 'default,default:default;' , 'private type' , 'default=integer;' , 'private' , 'a: default;' , 'default:default.default;' , 'function default(default:default):default;' , 'function default(default:default.default):default.default;' , 'property default[default:default]:default read default write default; default;' , 'property default:default read default default default;' , 'property default:default index default read default default default-default+default;' , 'property default:default.default index {C} default.default read {C} default.default {C} default default.default * default.default;' , 'property default: default index not default.default read default default -default.default;' , 'property default: default.default index specialize default<default, default>.default read default default default.default;' , 'property default: specialize default<default, default> index specialize default<default, default>.default read default default specialize default<default, default>.default;' , '' ] )

        // default , default
        // : default;
        CheckTokensForLine ( 'FIELD: default,default:default;' , 2 , [ tkIdentifier , TK_Comma , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )

        // default = integer ;
        CheckTokensForLine ( 'TYPE: default=integer;' , 4 , [ tkIdentifier , TK_Equal , tkIdentifier , TK_Semi ] )

        // default : default . default ;
        CheckTokensForLine ( 'FIELD: default:default.default;' , 7 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // function default
        // ( default : default )
        // : default;
        CheckTokensForLine ( 'function default(default:default):default;' , 8 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Semi ] )

        // function default
        // ( default :
        // default . default )
        // : default . default;
        CheckTokensForLine ( 'function default(default:default.default):default.default;' , 9 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // property default[default
        // :default]:default
        // read default
        // write default
        // ; default;
        CheckTokensForLine ( 'property default[default:default]:default read default write default; default;' , 10 , [ tkKey , tkSpace , tkIdentifier , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )

        //property default:default
        // read default
        // default default;
        CheckTokensForLine ( 'property default:default read default default default;' , 11 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi ] )

        // property default:default
        // index default
        // read default
        // default default
        // -default+default;
        CheckTokensForLine ( 'property default:default index default read default default default-default+default;' , 12 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , TK_Semi ] )

        // property default:default.default
        // index (C}
        // default.default
        // read (C}
        // default.default
        // (C}
        // default default.default
        // * default.default;
        CheckTokensForLine ( 'property default:default.default index {C} default.default read {C} default.default {C} default default.default * default.default;' , 13 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , tkSpace , tkKey , tkSpace , tkComment , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , tkSpace , tkKey , tkSpace , tkComment , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , tkSpace , tkComment , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // property default:default
        // index not default.default
        //read default
        // default -default.default;
        CheckTokensForLine ( 'property default: default index not default.default read default default -default.default;' , 14 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkSymbol , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // property default: default.default
        // index specialize
        //default<default, default>
        // .default
        // read default
        // default default.default;
        CheckTokensForLine ( 'property default: default.default index specialize default<default, default>.default read default default default.default;' , 15 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // property default:
        //specialize
        //default<default, default>
        // index specialize
        // default<default, default>
        // .default
        // read default
        // default specialize
        // default<default, default>
        // .default;
        CheckTokensForLine ( 'property default: specialize default<default, default> index specialize default<default, default>.default read default default specialize default<default, default>.default;' , 16 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , TK_Semi ] )

        {%endregion}

procedure TTestHighlighterPas . TestContextForProcedure:
    var
        AtP , AtI , AtK : TLazEditTextAttribute
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    ReCreateEdit
    AtP := PasHighLighter . ProcedureHeaderName
    AtI := PasHighLighter . IdentifierAttri
    AtK := PasHighLighter . KeyAttri

    {5}
    {10}
    // no folding // do not end var block
    // no folding // do not end var block
    {15}
    // no folding // do not end type block
    // no folding in interface
    {20}
    // no folding // do not end var block
    {25}
    // no folding // do not end type block
    // fold
    // no folding // do not end var block
    SetLines ( [ 'Unit A;' , 'interface' , '' , 'type' , ' IBar = interface' , ' procedure p1;' , ' procedure p2;' , ' end;' , '' , 'var' , ' Foo: Procedure of object;' , ' Foo: Procedure is nested;' , '' , 'type' , ' TBar= ' , ' Function(): Boolean;' , '' , 'Procedure a;' , '' , 'implementation' , '' , 'var' , ' Foo2: Procedure of object;' , '' , 'type' , ' TBar2: ' , ' Function(): Boolean;' , '' , 'Procedure a;' , 'var' , ' Foo3: Procedure of object;' , '' , 'begin end;' , '' , 'end.' , '' ] )

    for i := 0 to $20 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]
        if ( i and $08 ) = 0 then:
            AFolds := AFolds - [ cfbtClassSection ]
        if ( i and $10 ) = 0 then:
            AFolds := AFolds - [ cfbtProcedure ]
        EnableFolds ( AFolds )
        if i = $20 - 1 then:
            // fold depth / only for all folds enabled
            {type}
            {var}
            {type}
            {Proc}
            {impl}
            {var}
            {type}
            {proc}
            {var}
            CheckFoldOpenCounts ( '' , [ 1 , 1 , 0 , 1 , 1 , 0 , 0 , 0 , 0 , 1 , 0 , 0 , 0 , 1 , 0 , 0 , 0 , 0 , 0 , 1 , 0 , 1 , 0 , 0 , 1 , 0 , 0 , 0 , 1 , 1 , 0 , 0 , 0 , 0 , 0 ] )
            AssertEquals ( 'Len var 1 ' , 3 , PasHighLighter . FoldLineLength ( 9 , 0 ) )
            AssertEquals ( 'Len type 1 ' , 3 , PasHighLighter . FoldLineLength ( 13 , 0 ) )
            AssertEquals ( 'Len var 2 ' , 2 , PasHighLighter . FoldLineLength ( 21 , 0 ) )
            AssertEquals ( 'Len type 2 ' , 3 , PasHighLighter . FoldLineLength ( 24 , 0 ) )
            AssertEquals ( 'Len var 3 ' , 2 , PasHighLighter . FoldLineLength ( 29 , 0 ) )

        CheckTokensForLine ( 'IBar.p1' , 5 , [ tkSpace , tkKey + AtK , tkSpace , tkIdentifier + AtP , tkSymbol ] )
        CheckTokensForLine ( 'IBar.p2' , 6 , [ tkSpace , tkKey + AtK , tkSpace , tkIdentifier + AtP , tkSymbol ] )
        {of}
        CheckTokensForLine ( 'foo p of' , 10 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey + AtK , tkSpace , tkKey + AtK , tkSpace , tkKey , tkSymbol ] )
        {of}
        CheckTokensForLine ( 'foo p is nested' , 11 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey + AtK , tkSpace , tkKey + AtK , tkSpace , tkKey , tkSymbol ] )
        CheckTokensForLine ( 'TBar' , 15 , [ tkSpace , tkKey + AtK , tkSymbol , tkSymbol , tkSymbol , tkSpace , tkIdentifier + AtI , tkSymbol ] )

procedure TTestHighlighterPas . TestContextForProcedureNameAttr:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    ReCreateEdit
    { 1}
    {  }
    {  }
    { 4}
    { 5}
    { 6}
    {  }
    {  }
    { 9}
    {10}
    {11}
    {  }
    {  }
    {14}
    {  }
    {16}
    {  }
    {18}
    {  }
    {20}
    {  }
    {22}
    {  }
    {24}
    {  }
    {  }
    {  }
    {28}
    // deprecated is not the name
    {29}
    {30}
    {  }
    {  }
    SetLines ( [ 'Unit A;' , 'interface' , '' , 'TFoo=class' , 'Procedure Bar;' , 'function Bar:boolean;' , 'function Bar(a:t.x):t.x;' , 'end' , '' , 'Procedure Bar;' , 'function Bar:boolean;' , 'function Bar(a:t.x):t.x;' , '' , 'implementation' , 'Procedure TFoo.Bar;' , 'begin end;' , 'function TFoo.Bar:boolean;' , 'begin end;' , 'function TFoo.Bar(a:t.x):t.x;' , 'begin end;' , 'Procedure Bar;' , 'begin end;' , 'function Bar:boolean;' , 'begin end;' , 'function Bar(a:t.x):t.x;' , 'begin end;' , '' , 'var' , 'p1:procedure deprecated;' , 'p2:procedure(a:int64) deprecated;' , 'f1:function:int64 deprecated;' , '' , 'end.' , '' ] )

    for i := 0 to $20 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]
        if ( i and $08 ) = 0 then:
            AFolds := AFolds - [ cfbtClassSection ]
        if ( i and $10 ) = 0 then:
            AFolds := AFolds - [ cfbtProcedure ]
        EnableFolds ( AFolds )

        // Procedure Bar;
        CheckTokensForLine ( 'procedure Bar in class' , 4 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Semi ] )

        // function Bar
        //: boolean;
        CheckTokensForLine ( 'function Bar:boolean in class' , 5 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , TK_Semi ] )

        // function Bar
        // (a:t.x)
        // :t.x;
        CheckTokensForLine ( 'function Bar(a:t.x):boolean in class' , 6 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // Procedure Bar;
        CheckTokensForLine ( 'procedure Bar' , 9 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Semi ] )

        // function Bar
        //: boolean;
        CheckTokensForLine ( 'function Bar:boolean' , 10 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , TK_Semi ] )

        // function Bar
        // (a:t.x)
        // :t.x;
        CheckTokensForLine ( 'function Bar(a:t.x):boolean' , 11 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // Procedure TFoo.Bar;
        CheckTokensForLine ( 'procedure TFoo.Bar' , 14 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Dot + FAttrProcName , tkIdentifier + FAttrProcName , TK_Semi ] )

        // function TFoo.Bar
        //: boolean;
        CheckTokensForLine ( 'function TFoo.Bar:boolean' , 16 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Dot + FAttrProcName , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , TK_Semi ] )

        // function TFoo.Bar
        // (a:t.x)
        // :t.x;
        CheckTokensForLine ( 'function TFoo.Bar(a:t.x):boolean' , 18 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Dot + FAttrProcName , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // Procedure TFoo.Bar;
        CheckTokensForLine ( 'procedure Bar' , 20 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Semi ] )

        // function TFoo.Bar
        //: boolean;
        CheckTokensForLine ( 'function Bar:boolean' , 22 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Colon , tkIdentifier , TK_Semi ] )

        // function TFoo.Bar
        // (a:t.x)
        // :t.x;
        CheckTokensForLine ( 'function Bar(a:t.x):boolean' , 24 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , TK_Dot , tkIdentifier , TK_Semi ] )

        // p1:procedure deprecated;
        CheckTokensForLine ( 'var p1:procedure deprecated;' , 28 , [ tkIdentifier , TK_Colon , tkKey , tkSpace , tkModifier , TK_Semi ] )

        // p2:procedure
        // (a:int64)
        //deprecated;
        CheckTokensForLine ( 'var p2:procedure(a:int64) deprecated;' , 29 , [ tkIdentifier , TK_Colon , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , tkSpace , tkModifier , TK_Semi ] )

        // f1:function
        // :int64 deprecated;
        CheckTokensForLine ( 'var f1:function:int64 deprecated;' , 30 , [ tkIdentifier , TK_Colon , tkKey , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi ] )

procedure TTestHighlighterPas . TestContextForInterface:
    var
        AtP , AtI , AtK : TLazEditHighlighterAttributes
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    ReCreateEdit
    AtK := PasHighLighter . KeyAttri

    // not allowed "anonymous class"
    SetLines ( [ 'Unit A;' , 'interface' , '' , 'type' , ' IBar = interface' , ' procedure p1;' , ' procedure p2;' , ' end;' , '' , 'var' , ' IBar2: interface' , ' procedure p1;' , ' procedure p2;' , '' , 'implementation' , '' ] )

    for i := 0 to $08 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]
        EnableFolds ( AFolds )
        if i = $08 - 1 then:
            {type}
            {var}
            // implementation
            CheckFoldOpenCounts ( '' , [ 1 , 1 , 0 , 1 , 1 , 0 , 0 , 0 , 0 , 1 , 0 , 0 , 0 , 0 , 0 ] )
            AssertEquals ( 'Len type ' , 5 , PasHighLighter . FoldLineLength ( 3 , 0 ) )
            AssertEquals ( 'Len intf ' , 3 , PasHighLighter . FoldLineLength ( 4 , 0 ) )
            AssertEquals ( 'Len var ' , 1 , PasHighLighter . FoldLineLength ( 9 , 0 ) )
            // ends at next procedure

        CheckTokensForLine ( 'unit "interface"' , 1 , [ tkKey + AtK ] )
        CheckTokensForLine ( 'type "interface"' , 4 , [ tkSpace , tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey + AtK ] )
        CheckTokensForLine ( 'var "interface"' , 10 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkKey + AtK ] )
        // not allowed, still a keyword

procedure TTestHighlighterPas . TestContextForDeprecated:
    procedure SubTest ( s : String ; AnEnabledTypes : TPascalCodeFoldBlockTypes ; AHideTypes : TPascalCodeFoldBlockTypes = [ ] ; ANoFoldTypes : TPascalCodeFoldBlockTypes = [ ] ):

        procedure SubTest2 ( struct : String ):
            // nameDEPRECATED: typeDEPRECATED deprecated;
            // nameDEPRECATED=array of typeDEPRECATED deprecated;
            // nameDEPRECATED=array of typeDEPRECATED deprecated;
            // nameDEPRECATED=set of typeDEPRECATED deprecated;
            // nameDEPRECATED=class of typeDEPRECATED deprecated;
            // nameDEPRECATED=packed record deprecated;
            // nameDEPRECATED=packed record deprecated;
            SetLines ( [ 'Unit A; interface {$ModeSwitch nestedprocvars}' , 'type' , 'TFoo=' + struct , s + ': ' + s + ' ' + s + ';' , s + ': array of ' + s + ' ' + s + ';' , s + ': array [1..2] of ' + s + ' ' + s + ';' , s + ': set of ' + s + ' ' + s + ';' , s + ': class of ' + s + ' ' + s + ';' , s + ': procedure ' + s + ';' , s + ': procedure of object ' + s + ';' , s + ': procedure(a:' + s + ') ' + s + ';' , s + ': procedure(a:' + s + ') of object ' + s + ';' , s + ': function:' + s + ' ' + s + ';' , s + ': function:' + s + ' of object ' + s + ';' , s + ': function(a:' + s + '):' + s + ' ' + s + ';' , s + ': function(a:' + s + '):' + s + ' of object ' + s + ';' , s + ': record end ' + s + ';' , s + ': packed record end ' + s + ';' , 'foo, ' + s + ', bar: Integer ' + s + ';' , 'procedure ' + s + '(' + s + ': ' + s + '); ' + s + ';' , 'end' , '' ] )
            //TODO: is nested

            {the one and only}
            CheckTokensForLine ( 'member in class' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'array of' , 4 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'array [1..2] of' , 5 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkSymbol , tkNumber , tkSymbol , tkNumber , tkSymbol , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'set of' , 6 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'class of' , 7 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {the one and only}
            CheckTokensForLine ( 'procedure ' , 8 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'procedure of object ' , 9 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {the one and only}
            CheckTokensForLine ( 'procedure(a:s) ' , 10 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'procedure(a:s) of object ' , 11 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {the one and only}
            CheckTokensForLine ( 'function' , 12 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Colon , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'function of object ' , 13 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {the one and only}
            CheckTokensForLine ( 'function(a:s)' , 14 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'function(a:s) of object ' , 15 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {"end"}
            {the one and only}
            CheckTokensForLine ( 'record end' , 16 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {"end"}
            {the one and only}
            CheckTokensForLine ( 'packed record end' , 17 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            // ... ":"
            {the one and only}
            CheckTokensForLine ( 'multi member in class' , 18 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )

            if copy ( struct , 1 , 11 ) = 'record case' then:
                // procedure not allowed in record-case
                exit
            { ( }
            { : }
            { ) }
            {the one and only}
            CheckTokensForLine ( 'procedure in class' , 19 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkModifier , tkSymbol ] )

            if struct = 'byte;var' then:
                struct := 'byte;'

            // NOT in record-case / no type allowed
            // nameDEPRECATED= typeDEPRECATED deprecated;
            // nameDEPRECATED=array of typeDEPRECATED deprecated;
            // nameDEPRECATED=array of typeDEPRECATED deprecated;
            // nameDEPRECATED=set of typeDEPRECATED deprecated;
            // nameDEPRECATED=class of typeDEPRECATED deprecated;
            // 8
            // 9
            // 10
            // nameDEPRECATED=packed record deprecated;
            // nameDEPRECATED=packed record deprecated;
            SetLines ( [ 'Unit A; interface {$modeswitch advancedrecords}{$ModeSwitch nestedprocvars}' , 'type' , 'TFoo=' + struct + ' type' , s + '= ' + s + ' ' + s + ';' , s + '= array of ' + s + ' ' + s + ';' , s + '= array [1..2] of ' + s + ' ' + s + ';' , s + '= set of ' + s + ' ' + s + ';' , s + '= class of ' + s + ' ' + s + ';' , s + '= procedure ' + s + ';' , 'f= procedure; ' + s + ';' , 'f= procedure ' + s + ';' + s + ';' , 'f= procedure of object ' + s + ';' , 'f= procedure(a:' + s + ') ' + s + ';' , 'f= procedure(a:' + s + ') of object ' + s + ';' , 'f= function:' + s + ' ' + s + ';' , 'f= function:' + s + ' of object ' + s + ';' , 'f= function(a:' + s + '):' + s + ' ' + s + ';' , 'f= function(a:' + s + '):' + s + ' of object ' + s + ';' , 'f= record end ' + s + ';' , s + '= packed record end ' + s + ';' , 'end' , '' ] )

            {the one and only}
            CheckTokensForLine ( 'member in class' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'array of' , 4 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'array [1..2] of' , 5 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkSymbol , tkNumber , tkSymbol , tkNumber , tkSymbol , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'set of' , 6 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'class of' , 7 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )

            {the one and only}
            CheckTokensForLine ( 'procedure ' , 8 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {the one and only}
            CheckTokensForLine ( 'procedure ' , 9 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Semi , tkSpace , tkModifier , tkSymbol ] )
            CheckTokensForLine ( 'procedure ' , 10 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkModifier , TK_Semi , tkModifier , tkSymbol ] )

            {"of"}
            {the one and only}
            CheckTokensForLine ( 'procedure of object ' , 11 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {the one and only}
            CheckTokensForLine ( 'procedure(a:s) ' , 12 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'procedure(a:s) of object ' , 13 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {the one and only}
            CheckTokensForLine ( 'function' , 14 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Colon , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'function of object ' , 15 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {the one and only}
            CheckTokensForLine ( 'function(a:s)' , 16 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            {"of"}
            {the one and only}
            CheckTokensForLine ( 'function(a:s) of object ' , 17 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {"end"}
            {the one and only}
            CheckTokensForLine ( 'record end' , 18 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )
            {"end"}
            {the one and only}
            CheckTokensForLine ( 'packed record end' , 19 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSymbol ] )

            if ( struct = 'record' ) or ( struct = 'byte;' ) then:
                exit

            // nameDEPRECATED: typeDEPRECATED deprecated;
            // nameDEPRECATED: typeDEPRECATED deprecated;
            SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo=' + struct , s + ': ' + s + ' ' + s + ';' , 'foo, ' + s + ', bar: Integer ' + s + ';' , 'procedure ' + s + '(' + s + ': ' + s + '); ' + s + ';' , 'private' , s + ': ' + s + ' ' + s + ';' , 'foo, ' + s + ', bar: Integer ' + s + ';' , 'property ' + s + ': ' + s + ' read ' + s + '; ' + s + ';' , 'procedure ' + s + '(' + s + ': ' + s + '); ' + s + ';' , 'end' , '' ] )

            {the one and only}
            CheckTokensForLine ( 'member in class' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            // ... ":"
            {the one and only}
            CheckTokensForLine ( 'multi member in class' , 4 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            { ( }
            { : }
            { ) }
            {the one and only}
            CheckTokensForLine ( 'procedure in class' , 5 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkModifier , tkSymbol ] )

            {the one and only}
            CheckTokensForLine ( 'member in class-sect' , 7 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            // ... ":"
            {the one and only}
            CheckTokensForLine ( 'multi member in class-sect' , 8 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
            { : }
            { read }
            { ; }
            {the one and only}
            CheckTokensForLine ( 'property in class-sect' , 9 , [ tkKey , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
            { ( }
            { : }
            { ) }
            {the one and only}
            CheckTokensForLine ( 'procedure in class-sect' , 10 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkModifier , tkSymbol ] )

        PushBaseName ( 'test for ' + s )
        ReCreateEdit
        EnableFolds ( AnEnabledTypes , AHideTypes , ANoFoldTypes )
        // nameDEPRECATED: typeDEPRECATED deprecated;
        // nameDEPRECATED = typeDEPRECATED deprecated;
        // nameDEPRECATED = type typeDEPRECATED deprecated;
        // 12
        SetLines ( [ 'Unit A; interface' , 'var' , s + ': ' + s + ' ' + s + ';' , 'foo, ' + s + ', bar: Integer ' + s + ';' , 'type' , s + ' = ' + s + ' ' + s + ';' , s + ' =type ' + s + ' ' + s + ';' , 'procedure ' + s + '(' + s + ': ' + s + '); ' + s + ';' , 'var' , s + ':procedure ' + s + ';' , '' , 'type tfoo = class' , 'procedure bar; message 1; ' + s + ';' , 'procedure bar; message A; ' + s + ';' , 'procedure bar; message ''x''; ' + s + ';' , 'procedure bar; message #01; ' + s + ';' , 'end;' , '' ] )
        {the one and only}
        CheckTokensForLine ( 'var' , 2 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
        // ... ":"
        {the one and only}
        CheckTokensForLine ( 'multi var' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
        {the one and only}
        CheckTokensForLine ( 'type' , 5 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
        {the one and only}
        CheckTokensForLine ( 'type' , 6 , [ tkIdentifier , tkSpace , tkSymbol , tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
        { ( }
        { : }
        { ) }
        {the one and only}
        CheckTokensForLine ( 'procedure' , 7 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        {the one and only}
        CheckTokensForLine ( 'var a:procedure DEPRECATED;' , 9 , [ tkIdentifier , TK_Colon , tkKey , tkSpace , tkModifier , TK_Semi ] )

        CheckTokensForLine ( 'procedure bar; message 1; DEPRECATED;' , 12 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Semi , tkSpace , tkModifier , tkSpace , tkNumber , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
        CheckTokensForLine ( 'procedure bar; message A; DEPRECATED;' , 13 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Semi , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
        CheckTokensForLine ( 'procedure bar; message ''X''; DEPRECATED;' , 14 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Semi , tkSpace , tkModifier , tkSpace , tkString , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
        CheckTokensForLine ( 'procedure bar; message ''X''; DEPRECATED;' , 15 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , TK_Semi , tkSpace , tkModifier , tkSpace , tkString , TK_Semi , tkSpace , tkModifier , TK_Semi ] )

        PushBaseName ( 'class' )
        SubTest2 ( 'class' )
        PushBaseName ( 'class public' )
        SubTest2 ( 'class public' )
        PopPushBaseName ( 'object' )
        SubTest2 ( 'object' )
        PopPushBaseName ( 'object public' )
        SubTest2 ( 'object public' )
        PopPushBaseName ( 'record' )
        SubTest2 ( 'record' )
        PopPushBaseName ( 'record public' )
        SubTest2 ( 'record public' )

        PopPushBaseName ( 'record case integer of 1:(' )
        SubTest2 ( 'record case integer of 1:(' )
        PopPushBaseName ( 'record case integer of 1:( B:record case integer of 2:(' )
        SubTest2 ( 'record case integer of 1:( B:record case integer of 2:(' )
        PopPushBaseName ( 'var/type' )
        SubTest2 ( 'byte;var' )
        PopBaseName

        // nameDEPRECATED: typeDEPRECATED deprecated;
        SetLines ( [ 'Program a' , 'procedure ' + s + '(' + s + ': ' + s + ');' , 'var' , s + ': ' + s + ' ' + s + ';' , 'foo, ' + s + ', bar: Integer ' + s + ';' , 'begin end;' , '' ] )

        { ( }
        { : }
        { ) }
        CheckTokensForLine ( 'procedure in implement' , 1 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol ] )
        {the one and only}
        CheckTokensForLine ( 'var in procedure' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
        // ... ":"
        {the one and only}
        CheckTokensForLine ( 'multi var in procedure' , 4 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )

        // after class declaration
        SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo=class' , 'foo: Integer;' , 'end ' + s + ';' , '' ] )
        CheckTokensForLine ( 'after class declaration' , 4 , [ tkKey , tkSpace , tkModifier , tkSymbol ] )

        // after unit declaration
        // check wrong word - must not be key
        SetLines ( [ 'Unit A nonkey;' , 'interface uses foo;' , '' ] )
        CheckTokensForLine ( 'dummy word after unit' , 0 , [ tkKey , tkSpace , tkIdentifier , tkSpace , tkIdentifier , tkSymbol ] )

        // must not be key
        SetLines ( [ 'Unit A;' + s + ';' , 'interface uses foo;' , '' ] )
        CheckTokensForLine ( 'after unit, but after semicolon' , 0 , [ tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol ] )

        SetLines ( [ 'Unit A ' + s + ';' , 'interface uses foo;' , '' ] )
        CheckTokensForLine ( 'after unit' , 0 , [ tkKey , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
        CheckTokensForLine ( 'after unit - next line' , 1 , [ tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol ] )

        SetLines ( [ 'Unit A.B ' + s + ';' , 'interface uses foo;' , '' ] )
        CheckTokensForLine ( 'after dotted unit' , 0 , [ tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSpace , tkModifier , tkSymbol ] )
        CheckTokensForLine ( 'after unit - next line' , 1 , [ tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol ] )

        PopBaseName

    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    for i := 0 to $40 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtVarBlock , cfbtLocalVarBlock ]
        if ( i and $08 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]
        if ( i and $10 ) = 0 then:
            AFolds := AFolds - [ cfbtClassSection ]
        if ( i and $20 ) = 0 then:
            AFolds := AFolds - [ cfbtProcedure ]
        //if (i and $40) = 0 then AFolds := AFolds - [cfbtAnonymousProcedure];
        SubTest ( 'deprecated' , AFolds )
        SubTest ( 'unimplemented' , AFolds )
        SubTest ( 'experimental' , AFolds )
        SubTest ( 'platform' , AFolds )
    SubTest ( 'deprecated' , [ ] )
    SubTest ( 'unimplemented' , [ ] )
    SubTest ( 'experimental' , [ ] )
    SubTest ( 'platform' , [ ] )

procedure TTestHighlighterPas . TestContextForClassObjRecHelp:
    var
        i0 , i1 , i2 , i3 , i4 : Integer
        s0 , s1 , s2 : String
    FKeepGenericModifierAttribs := False
    ReCreateEdit
    EnableFolds ( [ cfbtClass , cfbtRecord ] , [ ] )

    for i0 := 0 to 9 do:
        for i1 := 0 to 5 do:
            for i2 := 0 to 1 do:
                for i3 := 0 to 1 do:
                    for i4 := 0 to 3 do:
                        if ( i1 = 3 ) and ( i2 = 1 ) then:
                            // type type helper
                            continue

                        case i0 of:
                            0:
                                s0 := ''
                            1:
                                s0 := 'TSome = class type'
                            2:
                                s0 := 'TSome = class public type'
                            3:
                                s0 := 'TSome = class var a: integer; type'
                            4:
                                s0 := 'TSome = object type'
                            5:
                                s0 := 'TSome = object public type'
                            6:
                                s0 := 'TSome = object var a: integer; type'
                            7:
                                s0 := 'TSome = record type'
                            8:
                                s0 := 'TSome = record public type'
                            9:
                                s0 := 'TSome = record var a: integer; type'
                            // TODO: nested in record-case
                            //10: s0 := 'TSome = record case integer of 1: ( a: record b: integer; type'; // BracketNestLevel inside record-case

                        case i4 of:
                            0:
                                s1 := 'TFoo = '
                            1:
                                s1 := 'TFoo='
                            2:
                                s1 := 'generic TFoo<A> = '
                            3:
                                s1 := 'generic TFoo<A>='

                        case i1 of:
                            0:
                                s2 := 'class'
                            1:
                                s2 := 'record'
                            2:
                                s2 := 'object'
                            3:
                                s2 := 'type helper for integer'
                            4:
                                s2 := 'class helper for TFoo'
                            5:
                                s2 := 'record helper for TBar'
                        if i2 = 1 then:
                            s2 := 'type ' + s2
                        if i3 = 1 then:
                            s2 := ' ' + s2
                        // leading space

                        // 0
                        // 5
                        SetLines ( [ 'Unit A; interface {$modeswitch advancedrecords}{$modeswitch typehelpers}' , 'type' , s0 , '' , s1 , s2 , 'public' , 'end;' , '' ] )

                        AssertEquals ( 1 , FTheHighLighter . FoldOpenCount ( 5 ) )
                        // fold opens for class/record/...
                        AssertEquals ( 7 , FTheHighLighter . FoldEndLine ( 5 , 0 ) )
                        // fold end for class/record/...

    for i2 := 0 to 1 do:
        for i3 := 0 to 1 do:
            for i4 := 0 to 1 do:

                case i4 of:
                    0:
                        s1 := 'TFoo : '
                    1:
                        s1 := 'TFoo:'

                s2 := 'record'
                if i2 = 1 then:
                    s2 := 'type ' + s2
                if i3 = 1 then:
                    s2 := ' ' + s2
                // leading space
                // 0
                // 5
                SetLines ( [ 'Unit A; interface {$modeswitch advancedrecords}{$modeswitch typehelpers}' , 'var' , '' , '' , s1 , s2 , 'public' , 'end;' , '' ] )

                AssertEquals ( 1 , FTheHighLighter . FoldOpenCount ( 5 ) )
                // fold opens for class/record/...
                AssertEquals ( 7 , FTheHighLighter . FoldEndLine ( 5 , 0 ) )
                // fold end for class/record/...

procedure TTestHighlighterPas . TestContextForClassSection:
    var
        ty , rc , rc1 , hlp , lead1 , lead2 , cm , s1 , s2 , v , v_t : string
        strict1 , strict2 : Boolean
        cmod , sp1 , sp2 : Integer
    ReCreateEdit
    for ty in [ ' ' , 'type ' ] do:
        for rc1 in [ 'class ' , 'object' , 'record' ] do:
            for hlp in [ ' ' , ' helper for c ' , ' helper(b) for c ' ] do:
                for lead1 in [ '' , ' ' ] do:
                    for lead2 in [ '' , ' ' ] do:
                        for cm in [ ' ' , ' sealed abstract' , ' sealed ' , ' abstract ' ] do:
                            for s1 in [ 'strict private ' , 'strict protected' , 'private ' , 'protected ' , 'public ' , 'published ' ] do:
                                for s2 in [ 'strict private ' , 'strict protected' , 'private ' , 'protected ' , 'public ' , 'published ' ] do:
                                    for v in [ 'private ' , 'protected ' , 'public ' , 'published ' ] do:
                                        rc := rc1
                                        sp1 := ord ( tkSpace )
                                        if lead1 = '' then:
                                            sp1 := TK_SKIP
                                        sp2 := ord ( tkSpace )
                                        if lead2 = '' then:
                                            sp2 := TK_SKIP

                                        strict1 := s1 [ 1 ] = 's'
                                        strict2 := s2 [ 1 ] = 's'
                                        cmod := 0
                                        if cm [ 2 ] <> ' ' then:
                                            case cm [ 9 ] of:
                                                ' ':
                                                    cmod := 1
                                                // sealed
                                                'a':
                                                    cmod := 2
                                                // sealed abstract
                                                't':
                                                    cmod := 1
                                                // abstract

                                        if ( hlp [ 2 ] <> ' ' ) and ( ( ty [ 1 ] <> ' ' ) or ( cm [ 2 ] <> ' ' ) ) then:
                                            continue

                                        if ( hlp [ 2 ] <> ' ' ) and ( rc = 'object' ) then:
                                            // no "object helper" // make it "type helper"
                                            rc := 'type'

                                        if ( rc <> 'class ' ) and ( ( cmod <> 0 ) or strict1 or strict2 ) then:
                                            continue

                                        //ReCreateEdit;
                                        v_t := trim ( v )
                                        // 0
                                        // 2  class sealed abstract
                                        // 5
                                        // 8
                                        //10
                                        // 12
                                        // 15
                                        SetLines ( [ 'Unit A; interface {$mode objfpc} {$modeswitch typehelpers} {$modeswitch advancedrecords}' , 'type' , 'TFoo=' + ty + rc + hlp + cm , lead1 + trim ( s1 ) , lead2 + trim ( s2 ) , 'a,' + v_t + ':' + v_t + ';' , lead1 + trim ( s2 ) , lead2 + trim ( s1 ) , 'function ' + v_t + '(' + v_t + ':' + v_t + ';' + v_t + ',' + v_t + ':' + v_t + '):' + v_t + ';' , lead1 + trim ( s1 ) , lead2 + trim ( s2 ) , 'end;' , lead1 + v_t + '=' + v_t + ';' , lead2 + v_t + '=' + v_t + ';' , 'var' , lead1 + v_t + ':' + v_t + ';' , lead2 + v_t + ':' + v_t + ';' , '' ] )

                                        if hlp [ 2 ] = ' ' then:
                                            // not a helper
                                            if ty [ 1 ] = ' ' then:
                                                case cmod of:
                                                    0:
                                                        CheckTokensForLine ( 'TFoo=class' , 2 , [ tkIdentifier , tkSymbol , tkSpace , tkKey ] )
                                                    1:
                                                        CheckTokensForLine ( 'TFoo=class' , 2 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkModifier , tkSpace ] )
                                                    2:
                                                        CheckTokensForLine ( 'TFoo=class' , 2 , [ tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkModifier , tkSpace , tkModifier ] )
                                            else:
                                                case cmod of:
                                                    0:
                                                        CheckTokensForLine ( 'TFoo=class' , 2 , [ tkIdentifier , tkSymbol , tkKey , tkSpace , tkKey ] )
                                                    1:
                                                        CheckTokensForLine ( 'TFoo=class' , 2 , [ tkIdentifier , tkSymbol , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSpace ] )
                                                    2:
                                                        CheckTokensForLine ( 'TFoo=class' , 2 , [ tkIdentifier , tkSymbol , tkKey , tkSpace , tkKey , tkSpace , tkModifier , tkSpace , tkModifier ] )

                                        case strict1 of:
                                            False:
                                                CheckTokensForLine ( 'public' , 3 , [ sp1 , tkKey ] )
                                            True:
                                                CheckTokensForLine ( 'strict private' , 3 , [ sp1 , tkKey , tkSpace , tkKey ] )
                                        case strict2 of:
                                            False:
                                                CheckTokensForLine ( 'public' , 4 , [ sp2 , tkKey ] )
                                            True:
                                                CheckTokensForLine ( 'strict private' , 4 , [ sp2 , tkKey , tkSpace , tkKey ] )

                                        {a}
                                        {,}
                                        {public}
                                        {:}
                                        {;}
                                        CheckTokensForLine ( 'a,public:public;' , 5 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol ] )

                                        case strict2 of:
                                            False:
                                                CheckTokensForLine ( 'public' , 6 , [ sp1 , tkKey ] )
                                            True:
                                                CheckTokensForLine ( 'strict private' , 6 , [ sp1 , tkKey , tkSpace , tkKey ] )
                                        case strict1 of:
                                            False:
                                                CheckTokensForLine ( 'public' , 7 , [ sp2 , tkKey ] )
                                            True:
                                                CheckTokensForLine ( 'strict private' , 7 , [ sp2 , tkKey , tkSpace , tkKey ] )

                                        {function}
                                        {public}
                                        {(}
                                        {public}
                                        {:}
                                        {;}
                                        {public}
                                        {,}
                                        {public}
                                        {:}
                                        {;}
                                        {)}
                                        {;}
                                        CheckTokensForLine ( 'function ...' , 8 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkSymbol ] )

                                        case strict1 of:
                                            False:
                                                CheckTokensForLine ( 'public' , 9 , [ sp1 , tkKey ] )
                                            True:
                                                CheckTokensForLine ( 'strict private' , 9 , [ sp1 , tkKey , tkSpace , tkKey ] )
                                        case strict2 of:
                                            False:
                                                CheckTokensForLine ( 'public' , 10 , [ sp2 , tkKey ] )
                                            True:
                                                CheckTokensForLine ( 'strict private' , 10 , [ sp2 , tkKey , tkSpace , tkKey ] )

                                        CheckTokensForLine ( 'end' , 11 , [ tkKey , tkSymbol ] )

                                        {public}
                                        {=}
                                        {;}
                                        CheckTokensForLine ( 'public=public;' , 12 , [ sp1 , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol ] )
                                        {public}
                                        {=}
                                        {;}
                                        CheckTokensForLine ( 'public=public;' , 13 , [ sp2 , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol ] )

                                        CheckTokensForLine ( 'var' , 14 , [ tkKey ] )

                                        {public}
                                        {:}
                                        {;}
                                        CheckTokensForLine ( 'public:public;' , 15 , [ sp1 , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol ] )
                                        // public would be modifier
                                        if trim ( v ) <> 'public' then:
                                            {public}
                                            {:}
                                            {;}
                                            CheckTokensForLine ( 'public:public;' , 16 , [ sp2 , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol ] )

procedure TTestHighlighterPas . TestContextForClassModifier:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    for i := 0 to $08 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo = class sealed abstract' , 'a, sealed, abstract: Integer;' , 'procedure Foo; abstract;' , 'end;' , '' ] )

        {class}
        {sealed}
        {abstract}
        CheckTokensForLine ( 'class declaration"' , 2 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkModifier , tkSpace , tkModifier ] )
        CheckTokensForLine ( 'var in class "' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'procedure in class "' , 4 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkSpace , tkModifier , tkSymbol ] )

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo = class {} sealed abstract' , 'a, sealed, abstract: Integer;' , 'procedure Foo; abstract;' , 'end;' , '' ] )

        {class}
        {sealed}
        {abstract}
        CheckTokensForLine ( 'class declaration"' , 2 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkComment , tkSpace , tkModifier , tkSpace , tkModifier ] )
        CheckTokensForLine ( 'var in class "' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'procedure in class "' , 4 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkSpace , tkModifier , tkSymbol ] )

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo = class {}' , ' sealed abstract' , 'helper, sealed, abstract: Integer;' , 'procedure Foo; abstract;' , 'end;' , '' ] )

        {class}
        CheckTokensForLine ( 'class declaration"' , 2 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkComment ] )
        {sealed}
        {abstract}
        CheckTokensForLine ( 'class declaration"' , 3 , [ tkSpace , tkModifier , tkSpace , tkModifier ] )
        CheckTokensForLine ( 'var in class "' , 4 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'procedure in class "' , 5 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkSpace , tkModifier , tkSymbol ] )

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo = class sealed abstract(sealed)' , 'helper, sealed, abstract: Integer;' , 'procedure Foo; abstract;' , 'end;' , '' ] )

        {class}
        {sealed}
        {abstract}
        CheckTokensForLine ( 'class declaration"' , 2 , [ tkIdentifier , tkSpace , TK_Equal , tkSpace , tkKey , tkSpace , tkModifier , tkSpace , tkModifier , tkSymbol , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'var in class "' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'procedure in class "' , 4 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkSpace , tkModifier , tkSymbol ] )

procedure TTestHighlighterPas . TestContextForClassOf:
    procedure SetClassOfText ( s : String ; s2 : String = '' ):
        if s2 = '' then:
            s2 := 'FInt1: String;'
        // 2
        // 3
        // 4
        // 5
        SetLines ( [ 'Unit A; interface' , 'type' , s , s2 , 'FInt: String;' , 'private' , 'procedure Foo; abstract;' , 'end;' , '' ] )
    procedure CheckClassOfField ( ALine : Integer ):
        CheckTokensForLine ( 'Fint: integer; ' + IntToStr ( ALine ) , ALine , [ tkIdentifier , TK_Colon , tkSpace , tkKey , TK_Semi ] )
        AssertEquals ( 'no Fold-OpenCount %d' , [ ALine ] , 0 , FTheHighLighter . FoldOpenCount ( ALine ) )
    procedure CheckClassOfFold ( ALine : Integer ; AFold : Boolean ):
        AssertEquals ( 'Fold-OpenCount 2' , 1 , FTheHighLighter . FoldOpenCount ( 2 ) )
        // currently always

        if AFold then:
            CheckTokensForLine ( 'private ' + IntToStr ( ALine ) , ALine , [ tkKey ] )
            AssertEquals ( 'Fold-OpenCount %d' , [ ALine ] , 1 , FTheHighLighter . FoldOpenCount ( ALine ) )
        else:
            CheckTokensForLine ( 'private ' + IntToStr ( ALine ) , ALine , [ tkIdentifier ] )
            AssertEquals ( 'no Fold-OpenCount %d' , [ ALine ] , 0 , FTheHighLighter . FoldOpenCount ( ALine ) )
    ReCreateEdit
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] )

    SetClassOfText ( 'TFoo=class' )
    CheckClassOfField ( 3 )
    CheckClassOfFold ( 5 , True )

    SetClassOfText ( 'TFoo=class(TFoo)' )
    CheckClassOfField ( 3 )
    CheckClassOfFold ( 5 , True )

    SetClassOfText ( 'TFoo=class()' )
    CheckClassOfField ( 3 )
    CheckClassOfFold ( 5 , True )

    SetClassOfText ( 'TFoo=class()' , 'private' )
    // incomplete
    CheckClassOfFold ( 3 , True )
    CheckClassOfField ( 4 )
    CheckClassOfFold ( 5 , True )

    SetClassOfText ( 'TFoo=class of' )
    CheckClassOfField ( 3 )
    CheckClassOfFold ( 5 , False )

    SetClassOfText ( 'TFoo=class {bar} of' )
    CheckClassOfField ( 3 )
    CheckClassOfFold ( 5 , False )

    SetClassOfText ( 'TFoo=class of' , 'private' )
    CheckClassOfFold ( 3 , False )
    CheckClassOfField ( 4 )
    CheckClassOfFold ( 5 , False )

    SetClassOfText ( 'TFoo = class sealed (TBar) of' )
    CheckClassOfField ( 3 )
    CheckClassOfFold ( 5 , True )

    SetClassOfText ( 'TFoo = class sealed of' )
    CheckClassOfField ( 3 )
    CheckClassOfFold ( 5 , True )

procedure TTestHighlighterPas . TestContextForClassProcModifier:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i , j , k : Integer
        n , s , s2 : String
        h : TLazEditHighlighterAttributesModifier
        _e1 , _e2 : TtkTokenKindEx
    ReCreateEdit
    h := FAttrProcName
    for k := 0 to 3 do:
        for i := 0 to 9 do:
            if ( k > 0 ) and ( i in [ 6 ] ) then:
                Continue

            case k of:
                0 , 1:
                    s2 := ';'
                    _e2 := _Semi
                2 , 3:
                    s2 := '{}'
                    _e2 := tkComment
            case k of:
                0 , 2:
                    s := ';'
                    _e1 := _Semi
                1 , 3:
                    s := '{}'
                    _e1 := tkComment
                //virtual/override/message/enumerator can be without semicolon
            case i of:
                0:
                    n := 'virtual'
                1:
                    n := 'dynamic'
                2:
                    n := 'override'
                3:
                    n := 'abstract'
                4:
                    n := 'final'
                5:
                    n := 'reintroduce'
                6:
                    n := 'platform'
                // needs semicolon
                7:
                    n := 'overload'
                8:
                    n := 'inline'
                9:
                    n := 'noinline'

            // 3
            // 2 fields
            // 5
            // 3 fields
            // 7
            //
            //
            // 11
            // deprecated before virtual: ONLY mode delphi
            // 17
            // 25
            // 30
            // 34
            // 38
            // 41
            // property must have semicolon before enumerator
            // 44
            SetLines ( [ 'Unit A; interface {$mode delphi}' , 'type' , 'TFoo = class public' , n + ':' + n + ';' + n + ':' + n + ';' , 'public' , n + ':' + n + ' deprecated;' + n + ',' + n + ':' + n + ';' , 'public' , n + ':procedure;' + n + ':' + n + ';' , n + ':procedure deprecated;' + n + ':' + n + ';' , '' , '' , 'procedure ' + n + s + n + ';' , 'procedure ' + n + ';deprecated; ' + n + ';' , 'procedure ' + n + s + n + '; deprecated;' , 'procedure ' + n + s + 'overload' + s2 + n + ';' , 'procedure ' + n + s + n + s2 + 'overload;' , 'function ' + n + ':' + n + s + n + ';' , 'procedure ' + n + s + ' override' + s2 + ' final;' , 'procedure ' + n + s + ' virtual' + s2 + ' final;' , 'procedure ' + n + s + ' reintroduce' + s2 + ' virtual;' , 'procedure ' + n + s + ' reintroduce' + s + ' virtual' + s2 + ' final;' , 'procedure ' + n + s + ' overload' + s + ' reintroduce' + s2 + ' virtual' + s + ' final;' , 'procedure ' + n + s + ' reintroduce' + s + ' virtual' + s2 + ' final' + s + ' overload;' , 'procedure ' + n + s + ' reintroduce' + s + ' virtual' + s2 + ' final; deprecated;' , '' , 'procedure ' + n + s + ' message A' + s2 + ' ' + n + ';' , 'procedure ' + n + s + ' message 1' + s2 + ' ' + n + ';' , 'procedure ' + n + s + ' message ''x''' + s2 + ' ' + n + ';' , 'procedure ' + n + s + ' message #01' + s2 + ' ' + n + ';' , 'procedure ' + n + s + ' message ' + n + '' + s2 + ' ' + n + ';' , 'procedure ' + n + s + ' ' + n + s2 + ' message A;' , 'procedure ' + n + s + ' ' + n + s2 + ' message 1;' , 'procedure ' + n + s + ' ' + n + s2 + ' message ''x'';' , 'procedure ' + n + s + ' ' + n + s2 + ' message ' + n + ';' , 'procedure ' + n + s + ' override' + s2 + ' message A' + s + 'final;' , 'procedure ' + n + s2 + ' override' + s2 + ' message 1' + s + 'final;' , 'procedure ' + n + s + ' override' + s2 + ' message ''x''' + s + 'final;' , 'procedure ' + n + s2 + ' override' + s2 + ' message ' + n + '' + s + 'final;' , 'procedure ' + n + '(' + n + ':' + n + ')' + s + n + ';' , 'function ' + n + ':' + n + s + n + ';' , 'function ' + n + '(' + n + ':' + n + '):' + n + s + n + ';' , 'function ' + n + '(' + n + ':' + n + '):' + n + s + 'enumerator MoveNext' + s2 + n + ';' , 'property ' + n + ':' + n + ' read ' + n + ';enumerator Current;deprecated;' , '' , 'procedure ' + n + ';[' + n + '];' , '' , '' , '' , '' , '' , 'end;' , '' ] )

            for j := 0 to $0F do:
                AFolds := [ ]
                if ( j and $08 ) = 0 then:
                    AFolds := [ cfbtBeginEnd .. cfbtNone ] - [ cfbtClass , cfbtClassSection , cfbtProcedure ]
                if ( j and $01 ) = 0 then:
                    AFolds := AFolds + [ cfbtClass ]
                if ( j and $02 ) = 0 then:
                    AFolds := AFolds + [ cfbtClassSection ]
                if ( j and $04 ) = 0 then:
                    AFolds := AFolds + [ cfbtProcedure ]

                EnableFolds ( AFolds )

                CheckTokensForLine ( n + ':' + n + ';' + n + ':' + n + ';' , 3 , [ tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
                CheckTokensForLine ( 'public' , 4 , [ tkKey ] )
                // 5
                CheckTokensForLine ( n + ':' + n + ' deprecated;' + n + ',' + n + ':' + n + ';' , 5 , [ tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkModifier , TK_Semi , tkIdentifier , TK_Comma , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
                CheckTokensForLine ( 'public' , 6 , [ tkKey ] )
                // 7
                CheckTokensForLine ( n + ':procedure;' + n + ':' + n + ';' , 7 , [ tkIdentifier , TK_Colon , tkKey , TK_Semi , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
                CheckTokensForLine ( n + ':procedure deprecated;' + n + ':' + n + ';' , 8 , [ tkIdentifier , TK_Colon , tkKey , tkSpace , tkModifier , TK_Semi , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
                // 11
                CheckTokensForLine ( 'procedure ' + n + ';' + n + ';' , 11 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkModifier , TK_Semi ] )
                // deprecated before virtual: ONLY mode delphi
                CheckTokensForLine ( 'procedure ' + n + ';deprecated; ' + n + ';' , 12 , [ tkKey , tkSpace , tkIdentifier + h , TK_Semi , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + '; ' + n + '; deprecated;' , 13 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + ';overload; ' + n + ';' , 14 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkModifier , _e2 , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + '; ' + n + '; overload;' , 15 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkModifier , _e2 , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'function ' + n + ': n; ' + n + '; ' , 16 , [ tkKey , tkSpace , tkIdentifier + h , _Col , _I , _e1 , _M , _Semi ] )
                // 17
                CheckTokensForLine ( 'procedure ' + n + '; override; final;' , 17 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + '; virtual; final;' , 18 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + '; reintroduce; virtual;' , 19 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + '; reintroduce; virtual; final;' , 20 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + '; overload; reintroduce; virtual; final;' , 21 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , _e1 , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + '; reintroduce; virtual; final; overload;' , 22 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , _e1 , tkSpace , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'procedure ' + n + '; reintroduce; virtual; final; deprecated;' , 23 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , TK_Semi , tkSpace , tkModifier , TK_Semi ] )
                if ( k = 0 ) then:
                    // TODO: message takes an argument (number or const) / the HL only supports the next token after a ";"
                    // 25
                    CheckTokensForLine ( 'procedure ' + n + '; message A; ' + n + ';' , 25 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , tkSpace , tkIdentifier , _e2 , tkSpace , tkModifier , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; message 1; ' + n + ';' , 26 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , tkSpace , tkNumber , _e2 , tkSpace , tkModifier , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; message ''x''; ' + n + ';' , 27 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , tkSpace , tkString , _e2 , tkSpace , tkModifier , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; message #01; ' + n + ';' , 28 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , tkSpace , tkString , _e2 , tkSpace , tkModifier , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; message ' + n + '; ' + n + ';' , 29 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , tkSpace , tkIdentifier , _e2 , tkSpace , tkModifier , TK_Semi ] )
                    // 30
                    CheckTokensForLine ( 'procedure ' + n + '; ' + n + '; message A;' , 30 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; ' + n + '; message 1;' , 31 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , tkSpace , tkNumber , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; ' + n + '; message ''x'';' , 32 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , tkSpace , tkString , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; ' + n + '; message ' + n + ';' , 33 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )
                    // 34
                    CheckTokensForLine ( 'procedure ' + n + '; override; message A;final;' , 34 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , tkSpace , tkIdentifier , _e1 , tkModifier , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; override; message 1;final;' , 35 , [ tkKey , tkSpace , tkIdentifier + h , _e2 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , tkSpace , tkNumber , _e1 , tkModifier , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; override; message ''x'';final;' , 36 , [ tkKey , tkSpace , tkIdentifier + h , _e1 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , tkSpace , tkString , _e1 , tkModifier , TK_Semi ] )
                    CheckTokensForLine ( 'procedure ' + n + '; override; message ' + n + ';final;' , 37 , [ tkKey , tkSpace , tkIdentifier + h , _e2 , tkSpace , tkModifier , _e2 , tkSpace , tkModifier , tkSpace , tkIdentifier , _e1 , tkModifier , TK_Semi ] )
                // 38
                CheckTokensForLine ( 'procedure ' + n + '(' + n + ':' + n + ');' + n + ';' , 38 , [ tkKey , tkSpace , tkIdentifier + h , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , _e1 , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'function ' + n + ':' + n + ';' + n + ';' , 39 , [ tkKey , tkSpace , tkIdentifier + h , TK_Colon , tkIdentifier , _e1 , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'function ' + n + '(' + n + ':' + n + '):' + n + ';' + n + ';' , 40 , [ tkKey , tkSpace , tkIdentifier + h , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , _e1 , tkModifier , TK_Semi ] )
                // 41
                CheckTokensForLine ( 'function ' + n + '(' + n + ':' + n + '):' + n + ';enumerator MoveNext;' + n + ';' , 41 , [ tkKey , tkSpace , tkIdentifier + h , TK_Bracket , tkIdentifier , TK_Comma , tkIdentifier , TK_Bracket , TK_Colon , tkIdentifier , _e1 , tkModifier , tkSpace , tkIdentifier , _e2 , tkModifier , TK_Semi ] )
                CheckTokensForLine ( 'property ' + n + ':' + n + ' read ' + n + ';enumerator Current;deprecated;' , 42 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi , tkModifier , tkSpace , tkIdentifier , TK_Semi , tkModifier , TK_Semi ] )

                if i <> 6 then:
                    // not for: platform
                    CheckTokensForLine ( 'procedure ' + n + ';[' + n + '];' , 44 , [ tkKey , tkSpace , tkIdentifier + h , _Semi , _Open , _M , _Close , _Semi ] )

procedure TTestHighlighterPas . TestContextForClassHelper:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    for i := 0 to $08 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo = class helper for TBar' , 'helper, sealed, abstract, public: Integer;' , 'procedure Foo; abstract;' , 'end;' , 'TFoo = class helper for TBar' , 'protected' , 'end;' , '' ] )
        {class}
        {helper}
        {for}
        CheckTokensForLine ( 'class declaration"' , 2 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier ] )
        CheckTokensForLine ( 'var in class "' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'procedure in class "' , 4 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        CheckTokensForLine ( 'end' , 5 , [ tkKey , tkSymbol ] )
        {class}
        {helper}
        {for}
        CheckTokensForLine ( 'class declaration"' , 6 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier ] )
        CheckTokensForLine ( 'class section' , 7 , [ tkKey ] )

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo = class helper(helper) for helper' , 'helper, sealed, abstract: Integer;' , 'procedure Foo; abstract;' , 'end;' , 'TFoo = class helper(helper) for helper' , 'protected' , '' ] )
        {class}
        {helper}
        {for}
        CheckTokensForLine ( 'class declaration"' , 2 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkIdentifier ] )
        CheckTokensForLine ( 'var in class "' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'procedure in class "' , 4 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        CheckTokensForLine ( 'class section' , 7 , [ tkKey ] )

procedure TTestHighlighterPas . TestContextForTypeHelper:
    procedure DoChecksHelperOn ( AWithFold : Boolean = false ):
        {type}
        {helper}
        {for}
        CheckTokensForLine ( 'a helper' , 3 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSymbol ] )
        AssertEquals ( 'a helper / no fold' , 0 , PasHighLighter . FoldOpenCount ( 3 ) )

        {type}
        {helper}
        {for}
        CheckTokensForLine ( 'helper' , 4 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier ] )
        CheckTokensForLine ( 'procedure in helper' , 5 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        if AWithFold then:
            AssertEquals ( 'helper type / fold' , 1 , PasHighLighter . FoldOpenCount ( 4 ) )

        {type}
        CheckTokensForLine ( 'uniq type' , 7 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol ] )
        AssertEquals ( 'uniq type / no fold' , 0 , PasHighLighter . FoldOpenCount ( 7 ) )

        {type}
        {helper}
        {for}
        CheckTokensForLine ( 'helper' , 9 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier ] )
        CheckTokensForLine ( 'class section' , 10 , [ tkKey ] )

    procedure DoChecksHelperOff:
        {type}
        {helper}
        {for}
        CheckTokensForLine ( 'not a helper' , 3 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSymbol ] )
        AssertEquals ( 'not a helper / no fold' , 0 , PasHighLighter . FoldOpenCount ( 3 ) )

        {type}
        CheckTokensForLine ( 'uniq type' , 7 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol ] )
        AssertEquals ( 'uniq type / no fold' , 0 , PasHighLighter . FoldOpenCount ( 7 ) )

        CheckTokensForLine ( 'NOT class section' , 10 , [ tkIdentifier ] )

    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    for i := 0 to $08 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]

        ReCreateEdit
        EnableFolds ( AFolds )

        // 3: single line
        // 4:
        // 7:
        // 9:
        SetLines ( [ 'Unit A; {$mode objfpc} interface {$modeswitch typehelpers-}' , '{$modeswitch typehelpers}' , 'type' , 'helper = type helper for helper end;' , 'helper = type helper for helper' , 'procedure Foo; static;' , 'end;' , 'helper = type integer;' , 'type' , 'helper = type helper for helper' , 'protected' , 'end;' , '' ] )

        DoChecksHelperOn ( cfbtClass in AFolds )
        PasHighLighter . FoldConfig [ ord ( cfbtClass ) ] . Enabled := False
        DoChecksHelperOn

        SynEdit . TestTypeText ( 2 , 2 , ' ' )
        DoChecksHelperOff
        // modeswitch off rescan

        PasHighLighter . FoldConfig [ ord ( cfbtClass ) ] . Enabled := True
        // 3: single line
        // 4:
        // 7:
        // 9:
        SetLines ( [ 'Unit A; {$mode objfpc} interface {$modeswitch typehelpers}' , '{$modeswitch typehelpers-}' , 'type' , 'helper = type helper for helper end;' , 'helper = type helper for helper' , 'procedure Foo; static;' , 'end;' , 'helper = type integer;' , 'type' , 'helper = type helper for helper' , 'protected' , 'end;' , '' ] )

        DoChecksHelperOff
        SynEdit . TestTypeText ( 2 , 2 , ' ' )
        DoChecksHelperOn ( True )
        // modeswitch on rescan

procedure TTestHighlighterPas . TestContextForClassFunction:
    var
        i , j : Integer
        AFolds : TPascalCodeFoldBlockTypes
    const
        t : array [ 0 .. 2 ] of string = ( 'class' , 'object' , 'record' )
    for i := 0 to $08 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]

        for j := 0 to 2 do:
            ReCreateEdit
            EnableFolds ( AFolds )

            SetLines ( [ 'Unit A; interface' , 'type' , 'TFoo = ' + t [ j ] , 'class function f1: boolean;' , 'class procedure p1(v: boolean);' , 'end;' , '' ] )
            //   unit/iface,  type,  record, -,-
            if i = $08 - 1 then:
                CheckFoldOpenCounts ( '' , [ 2 , 1 , 1 , 0 , 0 ] )

            CheckTokensForLine ( 'class function' , 3 , [ tkKey , tkSpace , tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
            CheckTokensForLine ( 'class procedure' , 4 , [ tkKey , tkSpace , tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSymbol ] )

procedure TTestHighlighterPas . TestContextForRecordHelper:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    for i := 0 to $08 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface {$mode delphi}' , 'type' , 'TFoo = record helper for TBar' , 'helper, sealed, abstract: Integer;' , 'end;' , 'TFoo = record helper for TBar' , 'protected;' , 'end;' , '' ] )
        {class}
        {helper}
        {for}
        CheckTokensForLine ( 'record declaration"' , 2 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier ] )
        CheckTokensForLine ( 'var in class "' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'class section' , 6 , [ tkKey ] )

        ReCreateEdit
        EnableFolds ( AFolds )
        SetLines ( [ 'Unit A; interface {$mode delphi}' , 'type' , 'TFoo = record helper(helper) for helper' , 'helper, sealed, abstract: Integer;' , 'end;' , '' ] )
        {class}
        {helper}
        {for}
        CheckTokensForLine ( 'record declaration"' , 2 , [ tkIdentifier , tkSpace , tkSymbol , tkSpace , tkKey , tkSpace , tkKey , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkKey , tkSpace , tkIdentifier ] )
        CheckTokensForLine ( 'var in class "' , 3 , [ tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol ] )

procedure TTestHighlighterPas . TestContextForRecordCase:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    for i := 0 to $1F do:
        AFolds := [ ]
        if ( i and $10 ) = 0 then:
            AFolds := [ cfbtBeginEnd .. cfbtNone ] - [ cfbtVarBlock , cfbtRecord , cfbtRecordCase , cfbtRecordCaseSection ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds + [ cfbtVarBlock ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds + [ cfbtRecord ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds + [ cfbtRecordCase ]
        if ( i and $08 ) = 0 then:
            AFolds := AFolds + [ cfbtRecordCaseSection ]

        ReCreateEdit
        SetLines ( [ 'Unit A; interface' , 'type' , ' TFoo = record' , ' A:byte;' , ' case integer of' , ' 1: (' , ' B: record' , ' case integer of' , ' 3: (' , ' );' , ' 4: (' , ' C: packed record' , ' A:byte;' , ' case integer of' , ' 5: (' , ' B: record end;' , ' );' , ' 6: (' , ' X:byte;' , ' case integer of' , ' 8: (' , ' );' , ' 9: (' , ' );' , ' );' , ' end;' , ' );' , ' end;' , ' );' , ' 2: (' , ' );' , ' end;' , '' , 'var' , '' ] )

        EnableFolds ( AFolds )

        CheckTokensForLine ( ' TFoo = record' , 2 , [ tkSpace , tkIdentifier , tkSpace , TK_Equal , tkSpace , tkKey ] )
        CheckTokensForLine ( ' A:byte;' , 3 , [ tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( ' case integer of' , 4 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey ] )
        CheckTokensForLine ( ' 1: (' , 5 , [ tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , TK_Bracket ] )
        CheckTokensForLine ( ' B: record' , 6 , [ tkSpace , tkIdentifier , TK_Colon , tkSpace , tkKey ] )
        CheckTokensForLine ( ' case integer of' , 7 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey ] )
        CheckTokensForLine ( ' 3: (' , 8 , [ tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , TK_Bracket ] )
        CheckTokensForLine ( ' );' , 9 , [ tkSpace , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' 4: (' , 10 , [ tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , TK_Bracket ] )
        CheckTokensForLine ( ' C: packed record' , 11 , [ tkSpace , tkIdentifier , TK_Colon , tkSpace , tkKey , tkSpace , tkKey ] )
        CheckTokensForLine ( ' A:byte;' , 12 , [ tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( ' case integer of' , 13 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey ] )
        CheckTokensForLine ( ' 5: (' , 14 , [ tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , TK_Bracket ] )
        CheckTokensForLine ( ' B: record end;' , 15 , [ tkSpace , tkIdentifier , TK_Colon , tkSpace , tkKey , tkSpace , tkKey , TK_Semi ] )
        CheckTokensForLine ( ' );' , 16 , [ tkSpace , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' 6: (' , 17 , [ tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , TK_Bracket ] )
        CheckTokensForLine ( ' X:byte;' , 18 , [ tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi ] )
        CheckTokensForLine ( ' case integer of' , 19 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey ] )
        CheckTokensForLine ( ' 8: (' , 20 , [ tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , TK_Bracket ] )
        CheckTokensForLine ( ' );' , 21 , [ tkSpace , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' 9: (' , 22 , [ tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , TK_Bracket ] )
        CheckTokensForLine ( ' );' , 23 , [ tkSpace , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' );' , 24 , [ tkSpace , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' end;' , 25 , [ tkSpace , tkKey , TK_Semi ] )
        CheckTokensForLine ( ' );' , 26 , [ tkSpace , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' end;' , 27 , [ tkSpace , tkKey , TK_Semi ] )
        CheckTokensForLine ( ' );' , 28 , [ tkSpace , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' 2: (' , 29 , [ tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , TK_Bracket ] )
        CheckTokensForLine ( ' );' , 30 , [ tkSpace , TK_Bracket , TK_Semi ] )
        CheckTokensForLine ( ' end;' , 31 , [ tkSpace , tkKey , TK_Semi ] )

        if cfbtVarBlock in AFolds then:
            AssertEquals ( 'Fold-Len type (1) ' , 31 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
        if cfbtRecord in AFolds then:
            AssertEquals ( 'Fold-Len record (2) ' , 29 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
        if cfbtRecordCase in AFolds then:
            AssertEquals ( 'Fold-Len case (4) ' , 27 , PasHighLighter . FoldLineLength ( 4 , 0 ) )
            AssertEquals ( 'Fold-Len case (7) ' , 20 , PasHighLighter . FoldLineLength ( 7 , 0 ) )
            AssertEquals ( 'Fold-Len case (13) ' , 12 , PasHighLighter . FoldLineLength ( 13 , 0 ) )
            AssertEquals ( 'Fold-Len case (19) ' , 5 , PasHighLighter . FoldLineLength ( 19 , 0 ) )
            // closed by ")" of surrounding case-section
        if cfbtRecordCaseSection in AFolds then:
            AssertEquals ( 'Fold-Len section (5) ' , 23 , PasHighLighter . FoldLineLength ( 5 , 0 ) )
            AssertEquals ( 'Fold-Len section ( 8) ' , 1 , PasHighLighter . FoldLineLength ( 8 , 0 ) )
            AssertEquals ( 'Fold-Len section (10) ' , 16 , PasHighLighter . FoldLineLength ( 10 , 0 ) )
            AssertEquals ( 'Fold-Len section (14) ' , 2 , PasHighLighter . FoldLineLength ( 14 , 0 ) )
            AssertEquals ( 'Fold-Len section (17) ' , 7 , PasHighLighter . FoldLineLength ( 17 , 0 ) )
            AssertEquals ( 'Fold-Len section (20) ' , 1 , PasHighLighter . FoldLineLength ( 20 , 0 ) )
            AssertEquals ( 'Fold-Len section (22) ' , 1 , PasHighLighter . FoldLineLength ( 22 , 0 ) )
            AssertEquals ( 'Fold-Len section (29) ' , 1 , PasHighLighter . FoldLineLength ( 29 , 0 ) )

procedure TTestHighlighterPas . TestContextForStatic:
    var
        AFolds : TPascalCodeFoldBlockTypes
        i : Integer
    ReCreateEdit
    // static as var-name can be first in list, IF previous was static modifier
    // line 8
    // static as var-name can be first in list, IF previous was static modifier
    // line 15
    SetLines ( [ 'Unit A; interface {$ModeSwitch advancedrecords}' , 'type' , 'static=class end;' , 'TFoo=class(static)' , ' Ffoo,static: static; static;' , ' static: static; static;' , ' function static(static:static): static; static;' , ' property static[static:static]: static read static write static;' , 'public' , ' Ffoo,static: static; static;' , ' static: static; static;' , ' function static(static:static): static; static;' , ' function static(static:static): static; static; inline;' , ' function static(static:static): static; inline; static; inline;' , ' property static[static:static]: static read static write static;' , 'end;' , 'TFoo = record;' , ' function static(static:static): static; inline; static; inline;' , 'end;' , '' ] )

    for i := 0 to $08 - 1 do:
        AFolds := [ cfbtBeginEnd .. cfbtNone ]
        if ( i and $01 ) = 0 then:
            AFolds := AFolds - [ cfbtProgram , cfbtUnit ]
        if ( i and $02 ) = 0 then:
            AFolds := AFolds - [ cfbtUnitSection ]
        if ( i and $04 ) = 0 then:
            AFolds := AFolds - [ cfbtClass , cfbtRecord ]
        EnableFolds ( AFolds )

        CheckTokensForLine ( 'static = class' , 2 , [ tkIdentifier , tkSymbol , tkKey , tkSpace , tkKey , tkSymbol ] )
        CheckTokensForLine ( 'Tfoo=class(static)' , 3 , [ tkIdentifier , tkSymbol , tkKey , tkSymbol , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'fields' , 4 , [ tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        CheckTokensForLine ( 'fields 2' , 5 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        // : #32 static ;
        // #32 static ;
        CheckTokensForLine ( 'function' , 6 , [ tkSpace , tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        // : #32 static
        // #32 read static
        // #32 write static
        // ;
        CheckTokensForLine ( 'property' , 7 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol ] )
        CheckTokensForLine ( 'pup fields' , 9 , [ tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        CheckTokensForLine ( 'pup fields 2' , 10 , [ tkSpace , tkIdentifier , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        // : #32 static ;
        // #32 static ;
        CheckTokensForLine ( 'pup function' , 11 , [ tkSpace , tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        // : #32 static ;
        // #32 static ;
        // #32 inline ;
        CheckTokensForLine ( 'pup function static; inline' , 12 , [ tkSpace , tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        // : #32 static ;
        // #32 inline ;
        // #32 static ;
        CheckTokensForLine ( 'pup function static; inline' , 13 , [ tkSpace , tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )
        // : #32 static
        // #32 read static
        // #32 write static
        // ;
        CheckTokensForLine ( 'pup property' , 14 , [ tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkIdentifier , tkSymbol ] )

        // : #32 static ;
        // #32 static ;
        // #32 inline ;
        CheckTokensForLine ( 'recurd function static; inline' , 17 , [ tkSpace , tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkSpace , tkIdentifier , tkSymbol , tkSpace , tkModifier , tkSymbol , tkSpace , tkModifier , tkSymbol ] )

procedure TTestHighlighterPas . TestContextForObjective:
    ReCreateEdit
    SetLines ( [ 'program Project1;{$Mode objfpc}{$modeswitch objectivec1}' , 'type' , 'TFoo = objcclass external(NSObject)' , 'end;' ] )

    CheckTokensForLine ( 'TFoo = objcclass external(NSObject)' , 2 , [ _I , _ , _Eq , _ , _K , _ , _M , _Open , _I , _Close ] )

procedure TTestHighlighterPas . TestCaseLabel:
    ReCreateEdit
    // 0
    // 2
    // 7
    SetLines ( [ 'program a; begin' , 'case b of' , '1: foo;' , 'bar: bar;' , 'else foo;' , 'end;' , 'case b of' , '''123'': bar;' , 'bar: bar;' , 'otherwise foo;' , 'end;' , 'end;' , '' ] )

    PasHighLighter . CaseLabelAttriMatchesElseOtherwise := True
    CheckTokensForLine ( '1: foo;' , 2 , [ tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'bar: bar;' , 3 , [ tkIdentifier + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'else foo;' , 4 , [ tkKey + FCaseLabelAttri , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'end;' , 5 , [ tkKey , TK_Semi ] )

    CheckTokensForLine ( '''123'': foo;' , 7 , [ tkString + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'bar: bar;' , 8 , [ tkIdentifier + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'else foo;' , 9 , [ tkKey + FCaseLabelAttri , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'end;' , 10 , [ tkKey , TK_Semi ] )

    PasHighLighter . CaseLabelAttriMatchesElseOtherwise := False
    CheckTokensForLine ( '1: foo;' , 2 , [ tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'bar: bar;' , 3 , [ tkIdentifier + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'else foo;' , 4 , [ tkKey , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'end;' , 5 , [ tkKey , TK_Semi ] )

    CheckTokensForLine ( '''123'': foo;' , 7 , [ tkString + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'bar: bar;' , 8 , [ tkIdentifier + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'else foo;' , 9 , [ tkKey , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'end;' , 10 , [ tkKey , TK_Semi ] )

    PasHighLighter . CustomTokenCount := 1
    PasHighLighter . CustomTokens [ 0 ] . Markup . Foreground := 999
    PasHighLighter . CustomTokens [ 0 ] . MatchTokenKinds := [ tkString ]
    PasHighLighter . CustomTokens [ 0 ] . Tokens . Add ( '''' )
    // 3 times string, one extra for each matchesd '
    CheckTokensForLine ( '''123'': foo;' , 7 , [ tkString + FCaseLabelAttri , tkString + FCaseLabelAttri , tkString + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )

    PasHighLighter . CustomTokenCount := 0

    FCaseLabelAttri . Clear
    FCaseLabelAttri := nil
    PasHighLighter . CaseLabelAttriMatchesElseOtherwise := True
    CheckTokensForLine ( '1: foo;' , 2 , [ tkNumber , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'bar: bar;' , 3 , [ tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'else foo;' , 4 , [ tkKey , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'end;' , 5 , [ tkKey , TK_Semi ] )

    CheckTokensForLine ( '''123'': foo;' , 7 , [ tkString , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'bar: bar;' , 8 , [ tkIdentifier , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'else foo;' , 9 , [ tkKey , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( 'end;' , 10 , [ tkKey , TK_Semi ] )

procedure TTestHighlighterPas . TestStatementExpression_If:
    ReCreateEdit
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ ] )
    // 2
    // 4
    SetLines ( [ 'program a;' , 'begin' , 'x := foo(if a then 1 else 2,' , 'if b then 3 else 4);' , 'if c then' , 'begin' , 'end;' , 'end.' , '' ] )

    // if, then (close+open), else (close+open), and closed by "," / ")"
    AssertEquals ( 'if-expr closed by comma' , 3 , PasHighLighter . FoldNodeInfo [ 2 ] . CountEx ( [ sfaClose ] , 0 ) )
    AssertEquals ( 'if-expr closed by bracket' , 3 , PasHighLighter . FoldNodeInfo [ 3 ] . CountEx ( [ sfaClose ] , 0 ) )

    CheckTokensForLine ( 'x := foo(if a then 1 else 2,' , 2 , [ tkIdentifier , tkSpace , TK_Assign , tkSpace , tkIdentifier , TK_Bracket , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkNumber , tkSpace , tkKey , tkSpace , tkNumber , TK_Comma ] )

    AssertEquals ( 'Len begin' , 6 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len begin after if' , 1 , PasHighLighter . FoldLineLength ( 5 , 0 ) )

procedure TTestHighlighterPas . TestStatementExpression_Case:
    ReCreateEdit
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ ] )
    PasHighLighter . CaseLabelAttriMatchesElseOtherwise := True
    // 2
    // 4
    // 6
    // 9
    SetLines ( [ 'program a;' , 'begin' , 'x := case b of' , '1: foo;' , '2, 3: if c then 1 else 2;' , 'else bar' , 'end;' , 'case b of' , '1: foo;' , 'end;' , 'end.' , '' ] )

    AssertEquals ( 'Len begin' , 9 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    AssertEquals ( 'Len case-expr' , 4 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len case' , 2 , PasHighLighter . FoldLineLength ( 7 , 0 ) )

    CheckTokensForLine ( 'x := case b of' , 2 , [ tkIdentifier , tkSpace , TK_Assign , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey ] )
    CheckTokensForLine ( '1: foo;' , 3 , [ tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )
    CheckTokensForLine ( '2, 3: if c then 1 else 2;' , 4 , [ tkNumber + FCaseLabelAttri , TK_Comma , tkSpace , tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , tkKey , tkSpace , tkIdentifier , tkSpace , tkKey , tkSpace , tkNumber , tkSpace , tkKey , tkSpace , tkNumber , TK_Semi ] )
    CheckTokensForLine ( 'else bar' , 5 , [ tkKey + FCaseLabelAttri , tkSpace , tkIdentifier ] )
    CheckTokensForLine ( 'end;' , 6 , [ tkKey , TK_Semi ] )
    CheckTokensForLine ( '1: foo;' , 8 , [ tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )

procedure TTestHighlighterPas . TestStatementExpression_Try:
    ReCreateEdit
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ ] )
    // 2
    // 4
    // 7
    // 10
    SetLines ( [ 'program a;' , 'begin' , 'x := foo(try' , 'bar(1)' , 'except' , 'on E: Exception do 0;' , 'else 1' , 'end, case b of' , '1: 2;' , 'else 3 end);' , 'case b of' , '1: foo;' , 'end;' , 'end.' , '' ] )

    AssertEquals ( 'Len begin' , 12 , PasHighLighter . FoldLineLength ( 1 , 0 ) )
    // line 7 "end, case" opens a new fold => the try/except folds end one line earlier
    AssertEquals ( 'Len try-expr' , 4 , PasHighLighter . FoldLineLength ( 2 , 0 ) )
    AssertEquals ( 'Len except-expr' , 2 , PasHighLighter . FoldLineLength ( 4 , 0 ) )
    AssertEquals ( 'Len case-expr' , 2 , PasHighLighter . FoldLineLength ( 7 , 0 ) )
    AssertEquals ( 'Len case' , 2 , PasHighLighter . FoldLineLength ( 10 , 0 ) )

    CheckTokensForLine ( '1: 2;' , 8 , [ tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , tkNumber , TK_Semi ] )
    CheckTokensForLine ( '1: foo;' , 11 , [ tkNumber + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier , TK_Semi ] )

procedure TTestHighlighterPas . TestStatementExpression_Const:
    ReCreateEdit
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ ] )
    // 5
    // 9
    SetLines ( [ 'unit a; interface' , 'const' , 'c1 = if d then 1 else 2;' , 'c2 = case d of 1: 2; else 3 end;' , 'type' , 'TFoo = class' , 'const' , 'c3 = case d of 1: 2; else 3 end;' , 'procedure Bar;' , 'end;' , 'implementation' , 'end.' , '' ] )

    AssertEquals ( 'Len class' , 4 , PasHighLighter . FoldLineLength ( 5 , 0 ) )

procedure TTestHighlighterPas . TestBreakKeyword:
    FKeepAllModifierAttribs := false
    FKeepGenericModifierAttribs := False
    ReCreateEdit
    // 0
    // 3
    // 5
    // 10
    // 15
    // 21
    // 24
    SetLines ( [ 'Unit A; interface implementation' , 'procedure Foo;' , 'label abc1, abc2;' , 'begin' , ' while true do begin' , ' break; exit;' , ' system.break; system.exit;' , 'abc1: break;' , 'abc2: exit;' , ' case 1 of' , ' 1: break;' , ' 2: exit;' , ' end;' , ' end;' , 'end;' , 'procedure Bar;' , 'label break, exit;' , 'begin' , 'break: bar;' , 'exit: bar;' , 'end;' , 'procedure abc;' , 'var exit, break, a: byte;' , 'begin' , ' while exit=1 do' , ' a := exit;' , ' a := break;' , ' case break of' , ' 2: abc;' , ' end;' , 'end;' , '' ] )

    PasHighLighter . ExtendedKeywordsMode := True

    CheckTokensForLine ( '5: break; exit;' , 5 , [ _ , tkKey , _Semi , _ , tkKey , _Semi ] )
    CheckTokensForLine ( '6: system.break; system.exit;' , 6 , [ _ , tkIdentifier , _Dot , tkKey , _Semi , _ , tkIdentifier , _Dot , tkKey , _Semi ] )
    CheckTokensForLine ( '7: abc1; break;' , 7 , [ tkIdentifier , _Col , _ , tkKey , _Semi ] )
    CheckTokensForLine ( '8: abc1; exit;' , 8 , [ tkIdentifier , _Col , _ , tkKey , _Semi ] )

    CheckTokensForLine ( '10: 1: exit;' , 10 , [ _ , tkNumber + FCaseLabelAttri , _Col , _ , tkKey , _Semi ] )
    CheckTokensForLine ( '11: 2: break;' , 11 , [ _ , tkNumber + FCaseLabelAttri , _Col , _ , tkKey , _Semi ] )

    CheckTokensForLine ( '16: label break, exit;' , 16 , [ tkKey , _ , tkIdentifier , _Comma , _ , tkIdentifier , _Semi ] )
    CheckTokensForLine ( '18: break: bar;' , 18 , [ tkIdentifier , _Col , _ , tkIdentifier , _Semi ] )
    CheckTokensForLine ( '19: exit: bar;' , 19 , [ tkIdentifier , _Col , _ , tkIdentifier , _Semi ] )

    CheckTokensForLine ( '22: var break, exit, a: byte;' , 22 , [ tkKey , _ , tkIdentifier , _Comma , _ , tkIdentifier , _Comma , _ , tkIdentifier , _Col , _ , tkIdentifier , _Semi ] )
    //CheckTokensForLine('24: while exit=1 do',  24, [tkKey, _, tkIdentifier, _Eq, tkNumber, _, tkKey]);
    //CheckTokensForLine('25: a := exit;',  25, [tkIdentifier, _, _ceq, _, tkIdentifier, _Semi]);
    //CheckTokensForLine('26: a := break;', 26, [tkIdentifier, _, _ceq, _, tkIdentifier, _Semi]);
    //CheckTokensForLine('27: case break of', 27, [tkKey, _, tkIdentifier, _, tkKey]);

procedure TTestHighlighterPas . TestModifierAttributesForProcedure:
    var
        ProcName , ProcParam , ProcType , ProcVal , ProcRes : TLazEditHighlighterAttributesModifier
        t : Integer
        s1 : String
    FKeepAllModifierAttribs := True
    FKeepGenericModifierAttribs := False
    ReCreateEdit
    for t := 0 to 6 do:
        ReCreateEdit
        case t of:
            0:
                s1 := 'unit A; interface'
            1:
                s1 := 'unit A; interface implementation'
            2:
                s1 := 'program A;'
            3:
                s1 := 'unit A; {$ModeSwitch advancedrecords} interface type TClass = record'
            4:
                s1 := 'unit A; interface type TClass = class'
            5:
                s1 := 'unit A; interface type TClass = class public'
            6:
                s1 := 'unit A; {$ModeSwitch functionreferences} interface type TClass = record'
        //'Unit A; interface',  // 0
        //5
        // 7
        // external const_NAME keyword_NAME const_NAME
        // external const_FOO keyword_NAME const_NAME
        // external keyword_NAME const_NAME
        SetLines ( [ s1 , 'function Foo: integer;' , 'function Foo: string;' , 'function Foo(var a:byte;b, b2:string;c:array of boolean): integer;' , 'function Foo(d:word=2-x;e:boolean=(1=y*2);f:qword=default(qword); g:MySet=[a1..a2]): integer;' , 'procedure Foo(a:byte;' , 'b, b2:word);' , '' , 'procedure name; external &name name name;' , 'procedure name; external foo name name;' , 'procedure name; external name name;' , '' ] )

        ProcName := PasHighLighter . ProcedureHeaderName
        ProcParam := PasHighLighter . ProcedureHeaderParamAttr
        ProcType := PasHighLighter . ProcedureHeaderTypeAttr
        ProcVal := PasHighLighter . ProcedureHeaderValueAttr
        ProcRes := PasHighLighter . ProcedureHeaderResultAttr

        PasHighLighter . DeclaredTypeAttributeMode := tamIdentifierOnly
        PasHighLighter . DeclaredValueAttributeMode := tamIdentifierOnly
        PasHighLighter . DeclaredValueAttributeMachesStringNum := False

        CheckTokensForLine ( '2: function Foo: integer' , 1 , [ tkKey , tkSpace , tkIdentifier + ProcName , TK_Colon , tkSpace , tkIdentifier + ProcRes , TK_Semi ] )

        CheckTokensForLine ( '3: function Foo: string' , 2 , [ tkKey , tkSpace , tkIdentifier + ProcName , TK_Colon , tkSpace , tkKey , TK_Semi ] )

        CheckTokensForLine ( '4: function Foo(var a:byte;b, b2:string;c:array of boolean): integer;' , 3 , [ tkKey , tkSpace , tkIdentifier + ProcName , TK_Bracket , tkKey , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkIdentifier + ProcParam , TK_Comma , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkKey , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkKey , tkSpace , tkKey , tkSpace , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , TK_Semi ] )

        CheckTokensForLine ( '4: function Foo(d:word=2-x;e:boolean=(1=y*2);f:qword=default(qword); g:MySet=[a1..a2]): integer;' , 4 , [ tkKey , tkSpace , tkIdentifier + ProcName , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Equal , tkNumber , tkSymbol , tkIdentifier + ProcVal , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Equal , TK_Bracket , tkNumber , tkSymbol , tkIdentifier + ProcVal , tkSymbol , tkNumber , TK_Bracket , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Equal , tkIdentifier + ProcVal , TK_Bracket , tkIdentifier + ProcVal , TK_Bracket , TK_Semi , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Equal , TK_Bracket , tkIdentifier + ProcVal , tkSymbol , tkIdentifier + ProcVal , TK_Bracket , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , TK_Semi ] )

        CheckTokensForLine ( '6: procedure Foo(a:byte;' , 5 , [ tkKey , tkSpace , tkIdentifier + ProcName , TK_Bracket , tkIdentifier + ProcParam , TK_Semi ] )

        if t >= 3 then:
            // no external in class
            continue
        CheckTokensForLine ( '7: b, b2:word);' , 6 , [ tkIdentifier + ProcParam , TK_Comma , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Bracket , TK_Semi ] )

        CheckTokensForLine ( 'procedure name; external name name name;' , 8 , [ tkKey , tkSpace , tkIdentifier + ProcName , TK_Semi , tkSpace , tkModifier , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )

        //PropName.Clear;
        //PasHighLighter.DeclaredTypeAttributeMode := tamIdentifierOnly;
        //PasHighLighter.DeclaredValueAttributeMode := tamIdentifierOnly;
        //PasHighLighter.DeclaredValueAttributeMachesStringNum := False;

    // for t

procedure TTestHighlighterPas . TestModifierAttributesForProperty:
    var
        PropName , ProcParam , ProcType , ProcRes : TLazEditHighlighterAttributesModifier
        t : Integer
        s1 : String
    FKeepAllModifierAttribs := True
    FKeepGenericModifierAttribs := False
    for t := 0 to 6 do:
        ReCreateEdit
        case t of:
            0:
                s1 := 'unit A; interface'
            1:
                s1 := 'unit A; interface implementation'
            2:
                s1 := 'program A;'
            3:
                s1 := 'unit A; {$ModeSwitch advancedrecords} interface type TClass = record'
            4:
                s1 := 'unit A; interface type TClass = class'
            5:
                s1 := 'unit A; interface type TClass = class public'
            6:
                s1 := 'unit A; {$ModeSwitch functionreferences} interface type TClass = record'
        //'Unit A; interface',  // 0
        SetLines ( [ s1 , 'property Foo: integer read Foo;' , 'property Foo[a:byte;b:string;c:unit2.word]: unit2.integer read Foo;' , '' ] )

        PropName := PasHighLighter . PropertyNameAttr
        ProcParam := PasHighLighter . ProcedureHeaderParamAttr
        ProcType := PasHighLighter . ProcedureHeaderTypeAttr
        ProcRes := PasHighLighter . ProcedureHeaderResultAttr

        PasHighLighter . DeclaredTypeAttributeMode := tamIdentifierOnly
        PasHighLighter . DeclaredValueAttributeMode := tamIdentifierOnly
        PasHighLighter . DeclaredValueAttributeMachesStringNum := False

        CheckTokensForLine ( '2:property Foo: integer read Foo;' , 1 , [ tkKey , tkSpace , tkIdentifier + PropName , TK_Colon , tkSpace , tkIdentifier + ProcRes , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi ] )

        CheckTokensForLine ( '3:property Foo[a:byte;b:string;c:unit2.word]: unit2.integer read Foo;' , 2 , [ tkKey , tkSpace , tkIdentifier + PropName , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkKey , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Dot , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , TK_Dot , tkIdentifier + ProcRes , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi ] )

        PasHighLighter . DeclaredTypeAttributeMode := tamPredefinedNames
        CheckTokensForLine ( '3:property Foo[a:byte;b;string;c:unit2.word]: unit2.integer read Foo;' , 2 , [ tkKey , tkSpace , tkIdentifier + PropName , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkKey + ProcType , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Dot , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , TK_Dot , tkIdentifier + ProcRes , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi ] )

        PasHighLighter . DeclaredTypeAttributeMode := tamKeywordsAndSymbols
        {for space....}
        CheckTokensForLine ( '3:property Foo[a:byte;b;string;c:unit2.word]: unit2.integer read Foo;' , 2 , [ tkKey , tkSpace , tkIdentifier + PropName , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkKey + ProcType , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Dot + ProcType , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , TK_Dot + ProcRes , tkIdentifier + ProcRes , tkSpace + ProcRes , tkKey , tkSpace , tkIdentifier , TK_Semi ] )

        PropName . Clear
        PasHighLighter . DeclaredTypeAttributeMode := tamIdentifierOnly
        PasHighLighter . DeclaredValueAttributeMode := tamIdentifierOnly
        PasHighLighter . DeclaredValueAttributeMachesStringNum := False

        CheckTokensForLine ( '2:property Foo: integer read Foo;' , 1 , [ tkKey , tkSpace , tkIdentifier , TK_Colon , tkSpace , tkIdentifier + ProcRes , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi ] )

        CheckTokensForLine ( '3:property Foo[a:byte;b;string;c:unit2.word]: unit2.integer read Foo;' , 2 , [ tkKey , tkSpace , tkIdentifier , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkKey , TK_Semi , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Dot , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , TK_Dot , tkIdentifier + ProcRes , tkSpace , tkKey , tkSpace , tkIdentifier , TK_Semi ] )

    // for t

procedure TTestHighlighterPas . TestModifierAttributesForVarConstType:
    var
        DeclVarName , DeclTypeName , DeclType , DeclVal , ProcName , ProcParam , ProcType , ProcVal , ProcRes : TLazEditHighlighterAttributesModifier
        t , i : Integer
        s1 , s2 , s3 , s4 : String
    FKeepAllModifierAttribs := True
    FKeepGenericModifierAttribs := False
    ReCreateEdit
    for t := 0 to 7 do:
        s2 := ''
        s3 := 'var'
        s4 := 'var'
        case t of:
            0:
                s1 := 'unit A; {$ModeSwitch functionreferences} interface'
            1:
                s1 := 'unit A; {$ModeSwitch functionreferences} interface implementation'
            2:
                s1 := 'unit A; {$ModeSwitch functionreferences} interface implementation procedure Wrap;'
            3:
                s1 := 'program A; {$ModeSwitch functionreferences} '
            4:
                s1 := 'unit A; {$ModeSwitch functionreferences} interface type TClass = class'
                s2 := 'public '
                s3 := ''
                s4 := 'public'
            5:
                s1 := 'unit A; {$ModeSwitch functionreferences} interface type TClass = class '
                s2 := 'public '
                s3 := 'public'
                s4 := 'public'
            6:
                s1 := 'unit A; {$ModeSwitch advancedrecords} {$ModeSwitch functionreferences} interface type TClass = record'
                s2 := 'public '
                s3 := ''
                s4 := 'public'
            7:
                s1 := 'unit A; {$ModeSwitch advancedrecords} {$ModeSwitch functionreferences} interface type TClass = record case byte of 1:('
                s2 := 'public '
                s3 := ''
                s4 := 'public'
        //'Unit A; interface',  // 0
        //'var',
        //2
        // 6
        // 7
        //9
        // 13
        //'var',
        // 16
        // 20
        // external keyword_NAME const_NAME
        // external foo keyword_NAME const_NAME
        //23
        SetLines ( [ s1 , s3 , 'Foo: word deprecated;' , 'Foo: word = val deprecated;' , s2 + 'type' , 'Foo= word deprecated;' , s2 + 'const' , 'x:function (a:word; b:byte): integer = nil;' , s2 + 'type' , 'x=function (): integer deprecated;' , 'x=function (a:word): integer deprecated;' , 'x=function (a:word=b): integer deprecated;' , 'x=function (a:word; b:byte): integer deprecated;' , 'x=reference to function(a:byte):byte;' , '' , s4 , 'a:record' , 'b:byte;' , 'c:array of word;' , 'end;' , '' , 'name: name; external name name;' , 'name: name; external foo name name;' , 'x:function(a:word;b:word):integer;' , '' ] )

        DeclVarName := PasHighLighter . DeclarationVarConstNameAttr
        DeclTypeName := PasHighLighter . DeclarationTypeNameAttr
        DeclType := PasHighLighter . DeclarationTypeAttr
        DeclVal := PasHighLighter . DeclarationValueAttr

        ProcName := PasHighLighter . ProcedureHeaderName
        ProcParam := PasHighLighter . ProcedureHeaderParamAttr
        ProcType := PasHighLighter . ProcedureHeaderTypeAttr
        ProcVal := PasHighLighter . ProcedureHeaderValueAttr
        ProcRes := PasHighLighter . ProcedureHeaderResultAttr

        PasHighLighter . DeclaredTypeAttributeMode := tamKeywords
        PasHighLighter . DeclaredValueAttributeMode := tamKeywords
        PasHighLighter . DeclaredValueAttributeMachesStringNum := False

        if t < 7 then:
            // inside the function, use the proc-attr
            // a:word
            // b:byte
            // ):
            // integer
            CheckTokensForLine ( '7:x:function (a:word; b:byte): integer = nil;' , 7 , [ tkIdentifier + DeclVarName , TK_Colon , tkKey + DeclType , tkSpace , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , tkSpace , TK_Equal , tkSpace , tkKey + DeclVal , TK_Semi ] )
            //type
            // x=function (
            // ):
            // integer
            // deprecated
            CheckTokensForLine ( '9:x=function (a:word): integer deprecated;' , 9 , [ tkIdentifier + DeclTypeName , TK_Colon , tkKey + DeclType , tkSpace , TK_Bracket , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , tkSpace , tkModifier , TK_Semi ] )
            // x=function (
            // a:word
            // ):
            // integer
            // deprecated
            CheckTokensForLine ( '10:x=function (a:word): integer deprecated;' , 10 , [ tkIdentifier + DeclTypeName , TK_Colon , tkKey + DeclType , tkSpace , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , tkSpace , tkModifier , TK_Semi ] )
            // x=function (
            // a:word
            // =b
            // ):
            // integer
            // deprecated
            CheckTokensForLine ( '11:x=function (a:word=b): integer deprecated;' , 11 , [ tkIdentifier + DeclTypeName , TK_Colon , tkKey + DeclType , tkSpace , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Equal , tkIdentifier + ProcVal , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , tkSpace , tkModifier , TK_Semi ] )
            // x=function (
            // a:word
            // b:byte
            // ):
            // integer
            // deprecated
            CheckTokensForLine ( '12:x=function (a:word; b:byte): integer deprecated;' , 12 , [ tkIdentifier + DeclTypeName , TK_Colon , tkKey + DeclType , tkSpace , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkSpace , tkIdentifier + ProcRes , tkSpace , tkModifier , TK_Semi ] )
            // reference to
            // function (
            CheckTokensForLine ( '13: x=reference to function(a:byte):byte;' , 13 , [ tkIdentifier + DeclTypeName , _Eq , tkKey + DeclType , _ , tkKey + DeclType , _ , tkKey + DeclType , _Open , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , _Close , _Col , tkIdentifier + ProcRes , _Semi ] )

            // inside the record, use decl-attr according to record
            // TODO: record and end are not DeclType, because cfbtVarConstTypeExt is missing
            //CheckTokensForLine('16: a:record', 16,
            //  [tkIdentifier+DeclVarName, TK_Colon,tkKey+DeclType]);
            CheckTokensForLine ( '17: b:byte' , 17 , [ tkIdentifier + DeclVarName , TK_Colon , tkIdentifier + DeclType ] )
            CheckTokensForLine ( '18: c:array of word' , 18 , [ tkIdentifier + DeclVarName , TK_Colon , tkKey + DeclType , tkSpace , tkKey + DeclType , tkSpace , tkIdentifier + DeclType , TK_Semi ] )
            //CheckTokensForLine('19: end', 19,
            //  [tkKey+DeclType, TK_Semi]);

            if t < 4 then:
                CheckTokensForLine ( '21: name: name; external name name;' , 21 , [ tkIdentifier + DeclVarName , TK_Colon , tkSpace , tkIdentifier + DeclType , TK_Semi , tkSpace , tkModifier , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )

                CheckTokensForLine ( '22: name: name; external foo name name;' , 22 , [ tkIdentifier + DeclVarName , TK_Colon , tkSpace , tkIdentifier + DeclType , TK_Semi , tkSpace , tkModifier , tkSpace , tkIdentifier , tkSpace , tkModifier , tkSpace , tkIdentifier , TK_Semi ] )
        // if t < 7

        for i := 0 to 1 do:
            case i of:
                0:
                    PasHighLighter . DeclaredTypeAttributeMode := tamIdentifierOnly
                    PasHighLighter . DeclaredValueAttributeMode := tamIdentifierOnly
                    PasHighLighter . DeclaredValueAttributeMachesStringNum := False
                1:
                    PasHighLighter . DeclaredTypeAttributeMode := tamKeywords
                    PasHighLighter . DeclaredValueAttributeMode := tamKeywords
                    PasHighLighter . DeclaredValueAttributeMachesStringNum := True

            CheckTokensForLine ( '2: Foo: word; deprecated;' , 2 , [ tkIdentifier + DeclVarName , TK_Colon , tkSpace , tkIdentifier + DeclType , tkSpace , tkModifier , TK_Semi ] )

            CheckTokensForLine ( '2: Foo: word = val; deprecated;' , 3 , [ tkIdentifier + DeclVarName , TK_Colon , tkSpace , tkIdentifier + DeclType , tkSpace , TK_Equal , tkSpace , tkIdentifier + DeclVal , tkSpace , tkModifier , TK_Semi ] )

            if t = 7 then:
                continue
            // not in record case section

            CheckTokensForLine ( '6: Foo= word; deprecated;' , 5 , [ tkIdentifier + DeclTypeName , TK_Equal , tkSpace , tkIdentifier + DeclType , tkSpace , tkModifier , TK_Semi ] )

            case i of:
                0:
                    // x=function (
                    // a:word
                    // a:word
                    // ):
                    // integer
                    // deprecated
                    CheckTokensForLine ( '23:x:function(a:word;b:word): integer;' , 23 , [ tkIdentifier + DeclVarName , TK_Colon , tkKey , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , _Semi , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkIdentifier + ProcRes , TK_Semi ] )
                1:
                    // x=function (
                    // a:word
                    // a:word
                    // ):
                    // integer
                    // deprecated
                    CheckTokensForLine ( '23:x:function(a:word;b:word): integer;' , 23 , [ tkIdentifier + DeclVarName , TK_Colon , tkKey + DeclType , TK_Bracket , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , _Semi , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Bracket , TK_Colon , tkIdentifier + ProcRes , TK_Semi ] )
    // for t

procedure TTestHighlighterPas . TestModifierAttributesWithAnonProcedure:
    var
        DeclVarName , DeclTypeName , DeclType , DeclVal , ProcName , ProcParam , ProcType , ProcVal , ProcRes : TLazEditHighlighterAttributesModifier
        x : String
    x := 'end; procedure test; begin'
    // in case the anon function closed the named function
    FKeepAllModifierAttribs := True
    FKeepGenericModifierAttribs := False
    ReCreateEdit
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] )
    // 4
    // 7
    // 13
    // 16
    // 22
    // 25
    // 32
    // 35
    // 42
    // 46
    // 52
    // 56
    SetLines ( [ 'program foo;{$mode objfpc}{$modeswitch anonymousfunctions}{$modeswitch functionreferences}' , 'type t= reference to procedure;' , 'var a: t; procedure test;' , 'begin' , 'a :=(' , 'procedure' , 'var' , ' n: word;' , 'begin' , ' n := 1;' , 'end' , ');' , x + '' , 'a :=' , 'procedure' , 'var' , ' n: word;' , 'begin' , ' n := 1;' , 'end;' , '' , x + '' , 'a :=(' , 'procedure(var t:byte; var t2:byte)' , 'var' , ' n: word;' , 'begin' , ' n := 1;' , 'end' , ');' , '' , x + '' , 'a :=' , 'procedure(var t:byte; var t2:byte)' , 'var' , ' n: word;' , 'begin' , ' n := 1;' , 'end;' , '' , '' , x + '' , 'a :=(' , 'procedure' , '(var t:byte; var t2:byte)' , 'var' , ' n: word;' , 'begin' , ' n := 1;' , 'end' , ');' , x + '' , 'a :=' , 'procedure' , '(var t:byte; var t2:byte)' , 'var' , ' n: word;' , 'begin' , ' n := 1;' , 'end;' , '' , x + '' , 'end.' ] )

    // NOT extra attribs...
    AssertEquals ( 'Len procedure' , 5 , PasHighLighter . FoldLineLength ( 5 , 0 ) )
    AssertEquals ( 'Len var' , 1 , PasHighLighter . FoldLineLength ( 6 , 0 ) )
    AssertEquals ( 'Len begin' , 2 , PasHighLighter . FoldLineLength ( 8 , 0 ) )
    AssertEquals ( 'Len procedure' , 5 , PasHighLighter . FoldLineLength ( 14 , 0 ) )
    AssertEquals ( 'Len var' , 1 , PasHighLighter . FoldLineLength ( 15 , 0 ) )
    AssertEquals ( 'Len begin' , 2 , PasHighLighter . FoldLineLength ( 17 , 0 ) )
    AssertEquals ( 'Len procedure' , 5 , PasHighLighter . FoldLineLength ( 23 , 0 ) )
    AssertEquals ( 'Len var' , 1 , PasHighLighter . FoldLineLength ( 24 , 0 ) )
    AssertEquals ( 'Len begin' , 2 , PasHighLighter . FoldLineLength ( 26 , 0 ) )
    AssertEquals ( 'Len procedure' , 5 , PasHighLighter . FoldLineLength ( 33 , 0 ) )
    AssertEquals ( 'Len var' , 1 , PasHighLighter . FoldLineLength ( 34 , 0 ) )
    AssertEquals ( 'Len begin' , 2 , PasHighLighter . FoldLineLength ( 36 , 0 ) )
    AssertEquals ( 'Len procedure' , 6 , PasHighLighter . FoldLineLength ( 43 , 0 ) )
    AssertEquals ( 'Len var' , 1 , PasHighLighter . FoldLineLength ( 45 , 0 ) )
    AssertEquals ( 'Len begin' , 2 , PasHighLighter . FoldLineLength ( 47 , 0 ) )
    AssertEquals ( 'Len procedure' , 6 , PasHighLighter . FoldLineLength ( 53 , 0 ) )
    AssertEquals ( 'Len var' , 1 , PasHighLighter . FoldLineLength ( 55 , 0 ) )
    AssertEquals ( 'Len begin' , 2 , PasHighLighter . FoldLineLength ( 57 , 0 ) )

    DeclVarName := PasHighLighter . DeclarationVarConstNameAttr
    DeclTypeName := PasHighLighter . DeclarationTypeNameAttr
    DeclType := PasHighLighter . DeclarationTypeAttr
    DeclVal := PasHighLighter . DeclarationValueAttr

    ProcName := PasHighLighter . ProcedureHeaderName
    ProcParam := PasHighLighter . ProcedureHeaderParamAttr
    ProcType := PasHighLighter . ProcedureHeaderTypeAttr
    ProcVal := PasHighLighter . ProcedureHeaderValueAttr
    ProcRes := PasHighLighter . ProcedureHeaderResultAttr

    CheckTokensForLine ( 'procedure' , 5 , [ tkKey ] )
    CheckTokensForLine ( 'var' , 6 , [ tkKey ] )
    CheckTokensForLine ( ' n: word;' , 7 , [ tkSpace , tkIdentifier + DeclVarName , TK_Colon , tkSpace , tkIdentifier + DeclType , TK_Semi ] )

    CheckTokensForLine ( 'procedure' , 14 , [ tkKey ] )
    CheckTokensForLine ( 'var' , 15 , [ tkKey ] )
    CheckTokensForLine ( ' n: word;' , 16 , [ tkSpace , tkIdentifier + DeclVarName , TK_Colon , tkSpace , tkIdentifier + DeclType , TK_Semi ] )

    CheckTokensForLine ( 'procedure(var t:byte; var t2:byte)' , 23 , [ tkKey , TK_Bracket , tkKey , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkSpace , tkKey , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Bracket ] )
    CheckTokensForLine ( 'var' , 24 , [ tkKey ] )
    CheckTokensForLine ( ' n: word;' , 25 , [ tkSpace , tkIdentifier + DeclVarName , TK_Colon , tkSpace , tkIdentifier + DeclType , TK_Semi ] )

    CheckTokensForLine ( 'procedure(var t:byte; var t2:byte)' , 33 , [ tkKey , TK_Bracket , tkKey , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Semi , tkSpace , tkKey , tkSpace , tkIdentifier + ProcParam , TK_Colon , tkIdentifier + ProcType , TK_Bracket ] )
    CheckTokensForLine ( 'var' , 34 , [ tkKey ] )
    CheckTokensForLine ( ' n: word;' , 35 , [ tkSpace , tkIdentifier + DeclVarName , TK_Colon , tkSpace , tkIdentifier + DeclType , TK_Semi ] )

procedure TTestHighlighterPas . TestModifierAttributesForLabel:
    var
        GotoLbl : TLazEditHighlighterAttributes
    FKeepAllModifierAttribs := True
    FKeepGenericModifierAttribs := False
    ReCreateEdit
    // 0
    // 4
    // 7
    // 11
    // 15
    // 18
    // 21
    SetLines ( [ 'Unit A; interface' , 'label lbl1,' , 'lbl2' , ', lbl3 ;' , 'procedure foo;' , 'label lbl4;' , 'begin' , 'lbl1:' , ' lbl2:' , 'foo:=1;' , 'lbl3:' , 'if true then' , 'lbl3:' , 'case x of' , 'abc: ;' , 'def: lbla: lblb: {} lblc: i:=1;' , 'xyz: ;' , 'else ;' , '; lbl: ;' , 'end;' , 'end;' , 'repeat' , 'lbl:' , 'until false;' , '' ] )

    GotoLbl := PasHighLighter . GotoLabelAttr

    CheckTokensForLine ( '2: label lbl1,' , 1 , [ tkKey , tkSpace , tkIdentifier + GotoLbl , TK_Comma ] )

    CheckTokensForLine ( '3: lbl2' , 2 , [ tkIdentifier + GotoLbl ] )

    CheckTokensForLine ( '4: , lbl3 ;' , 3 , [ TK_Comma , tkSpace , tkIdentifier + GotoLbl , tkSpace , TK_Semi ] )

    CheckTokensForLine ( '6: label lbl4;' , 5 , [ tkKey , tkSpace , tkIdentifier + GotoLbl , TK_Semi ] )

    CheckTokensForLine ( '8: lbl1:' , 7 , [ tkIdentifier + GotoLbl , TK_Colon ] )

    CheckTokensForLine ( '9: lbl2:' , 8 , [ tkSpace , tkIdentifier + GotoLbl , TK_Colon ] )

    CheckTokensForLine ( '10: foo:=1;' , 9 , [ tkIdentifier , tkSymbol , tkNumber , TK_Semi ] )

    CheckTokensForLine ( '11: lbl3:' , 10 , [ tkIdentifier + GotoLbl , TK_Colon ] )

    CheckTokensForLine ( '13: lbl3:' , 12 , [ tkIdentifier + GotoLbl , TK_Colon ] )

    CheckTokensForLine ( '15: abc: ;' , 14 , [ tkIdentifier + FCaseLabelAttri , TK_Colon , tkSpace , TK_Semi ] )

    CheckTokensForLine ( '16: def: lbla: lblb: {} lblc: i:=1;' , 15 , [ tkIdentifier + FCaseLabelAttri , TK_Colon , tkSpace , tkIdentifier + GotoLbl , TK_Colon , tkSpace , tkIdentifier + GotoLbl , TK_Colon , tkSpace , tkComment , tkSpace , tkIdentifier + GotoLbl , TK_Colon , tkSpace , tkIdentifier , tkSymbol , tkNumber , TK_Semi ] )

    CheckTokensForLine ( '17: xyz: ;' , 16 , [ tkIdentifier + FCaseLabelAttri , TK_Colon , tkSpace , TK_Semi ] )

    CheckTokensForLine ( '18: else ;' , 17 , [ tkKey + FCaseLabelAttri , tkSpace , TK_Semi ] )

    CheckTokensForLine ( '19: ; lbl: ;' , 18 , [ TK_Semi , tkSpace , tkIdentifier + GotoLbl , TK_Colon , tkSpace , TK_Semi ] )

    CheckTokensForLine ( '23: lbl:' , 22 , [ tkIdentifier + GotoLbl , TK_Colon ] )

procedure TTestHighlighterPas . TestModifierAttributesForGenericObjFpc:
    var
        pam1 , pam2 : TProcNameAttrbuteModes
        GP , GC , SP , ProcName , ProcParam , ProcType , ProcVal , ProcRes : TLazEditHighlighterAttributesModifier
        __O , __C : TExpTokenInfo
        __gP , __gC , __gCK , __sP , __sPK : TExpTokenInfo
        __pN , __pd , __pG , __pC , __pCK , __pB , __ps , __p_ : TExpTokenInfo
        i : Integer
    FKeepGenericModifierAttribs := True
    ReCreateEdit
    GP := PasHighLighter . GenericParamAttr
    GC := PasHighLighter . GenericConstraintAttr
    SP := PasHighLighter . SpecializeParamAttr
    ProcName := PasHighLighter . ProcedureHeaderName
    ProcParam := PasHighLighter . ProcedureHeaderParamAttr
    ProcType := PasHighLighter . ProcedureHeaderTypeAttr
    ProcVal := PasHighLighter . ProcedureHeaderValueAttr
    ProcRes := PasHighLighter . ProcedureHeaderResultAttr

    // 0
    // 4
    // 7
    // 12
    // 15
    // 18
    // 22
    // 27
    // 29
    // 34
    // 37
    SetLines ( [ 'Unit A; {$mode objfpc} ' , 'interface' , 'type' , '' , 'generic TGen<P1> = class end;' , 'generic TFoo<P1,P2; P3: class; P4: TObject> = class' , 'procedure Abc;' , 'end;' , 'generic TFoo2<P1: specialize TFoo<byte,byte,TObject,TObject>; P2> = class end;' , 'generic TFoo3<P1: specialize TGen<byte>> = class end;' , '' , 'TObj = TObject;' , '' , 'TBar = class(specialize TFoo<byte, byte, specialize TGen<word>, Unit1.TObj>)' , 'generic procedure Bcd<P1:TObj; P2; P3: class; P4>(p: pointer);' , 'public type' , 'T = specialize TFoo<byte, byte, Unit1.TBar, specialize TGen<word>>;' , 'end;' , '' , 'T1 = specialize TFoo<byte, byte, specialize TGen<word>, Unit1.TObj>;' , 'T2 = specialize TFoo<byte, byte, Unit1.TObj, specialize TGen<word>>;' , '' , 'generic procedure Abc<P1:TBar; P2; P3: class; P4>(p: pointer);' , '' , '' , 'implementation' , '' , 'procedure TFoo.Abc;' , 'type' , 'T = specialize TFoo<byte, byte, specialize TGen<word>, Unit1.TObj>;' , 'begin' , 'specialize TFoo<byte, byte, specialize TGen<word>, Unit1.TObj>.Create;' , 'end;' , '' , 'generic procedure TBar.Bcd<P1; P2; P3; P4>(p: pointer);' , 'begin {} end;' , '' , 'generic procedure Abc<P1; P2; P3; P4>(p: pointer);' , 'begin {} end;' ] )

    for i := 0 to 15 do:
        case i and 7 of:
            0:
                pam1 := [ ]
                pam2 := pam1
            1:
                pam1 := [ pamDots ]
                pam2 := pam1
            2:
                pam1 := [ pamSupressGenParamAttr ]
                pam2 := [ pamGenParamIdent , pamSupressGenParamAttr ]
            3:
                pam1 := [ pamGenParamIdent , pamSupressGenParamAttr ]
                pam2 := [ pamSupressGenParamAttr ]
            4:
                pam1 := [ pamGenParamKeyword , pamSupressGenParamAttr ]
                pam2 := pam1
            5:
                pam1 := [ pamDots , pamGenParamSeparator ]
                pam2 := pam1
            // TODO: spaces don't work becaues FLastTokenTypeDeclExtraAttrib does reset it to eaNone
            //6: begin pam1 := [pamDots, pamGenParamSeparator, pamGenParamSym]; pam2 := pam1; end;
            //7: begin pam1 := [pamGenParamKeyword, pamGenParamSym, pamSupressGenParamAttr];    pam2 := pam1; end;
            else:
                continue
        PasHighLighter . ProcNameIntfAttributeMode := pam1
        PasHighLighter . ProcNameImplAttributeMode := pam2

        case i and 8 of:
            0:
                PasHighLighter . SpecializeParamAttributeMode := tamIdentifierOnly
                PasHighLighter . GenericConstraintAttributeMode := tamIdentifierOnly
            8:
                PasHighLighter . SpecializeParamAttributeMode := tamKeywords
                PasHighLighter . GenericConstraintAttributeMode := tamKeywords

        __O := _Open
        __C := _Close
        // Gen/Spec elemens in type decl / depending on tamKeywords;
        __gP := _I + GP
        // gen param
        __gC := _I + GC
        // gen constraint
        __gCK := _K
        if ( i and 8 ) <> 0 then:
            __gCK := _K + GC
        // Keyword as gen constraint
        __sP := _I + SP
        // specialize param
        __sPK := _K
        if ( i and 8 ) <> 0 then:
            __spK := _K + SP
        // Keyword as specialize param

        // Procname
        __pN := _I + ProcName
        // Ident, always
        __pd := _Dot
        if pamDots in pam1 then:
            __pd := _Dot + ProcName
        // gen param
        __pG := __gP
        if pamSupressGenParamAttr in pam1 then:
            __pG := _I
        // gen param in proc
        if pamGenParamIdent in pam1 then:
            __pG := _I + ProcName
        if pamGenParamKeyword in pam1 then:
            __pG := _I + ProcName
        // kwd includes indent
        __pC := __gC
        if pamSupressGenParamAttr in pam1 then:
            __pC := _I
        // gen param in proc
        if pamGenParamIdent in pam1 then:
            __pC := _I + ProcName
        if pamGenParamKeyword in pam1 then:
            __pC := _I + ProcName
        // kwd includes indent
        __pCK := __gCK
        if pamSupressGenParamAttr in pam1 then:
            __pCK := _K
        // gen param in proc
        if pamGenParamKeyword in pam1 then:
            __pCK := _K + ProcName
        __pB := _Open
        if pamGenParamSeparator in pam1 then:
            __pB := _Open + ProcName
        // <> Bracket
        __ps := _Comma
        if pamGenParamSeparator in pam1 then:
            __ps := _Comma + ProcName
        // :,
        __p_ := _
        if pamGenParamSym in pam1 then:
            __p_ := _ + ProcName
        // space

        CheckTokensForLine ( 'generic TGen<P1> = class end;' , 4 , [ _K , _ , _I , __O , __gP , __C , _ , _Eq , _ , _K , _ , _K , _Semi ] )
        CheckTokensForLine ( 'generic TFoo<P1,P2; P3: class; P4: TObject> = class' , 5 , [ _K , _ , _I , __O , __gP , _Comma , __gP , _Semi , _ , __gP , _Col , _ , __gcK , _Semi , _ , __gP , _Col , _ , __gC , __C , _ , _Eq , _ , _K ] )
        CheckTokensForLine ( 'procedure Abc;' , 6 , [ _K , _ , __pN , _Semi ] )
        // specialize as constraint
        CheckTokensForLine ( 'generic TFoo2<P1: specialize TFoo<byte,byte,TObject,TObject>; P2> = class end;' , 8 , [ _K , _ , _I , __O , __gp , _Col , _ , __gCK , _ , __gC , __O , __sp , _Comma , __sp , _Comma , __sp , _Comma , __sp , __C , _Semi , _ , __gP , __C , _ , _Eq , _ , _K , _ , _K , _Semi ] )
        // specialize as constraint
        CheckTokensForLine ( 'generic TFoo3<P1: specialize TGen<byte>> = class end;' , 9 , [ _K , _ , _I , __O , __gp , _Col , _ , __gCK , _ , __gC , __O , __sp , __C , __C , _ , _Eq , _ , _K , _ , _K , _Semi ] )
        // specialze
        // nested specialze
        CheckTokensForLine ( 'TBar = class(specialize TFoo<byte, byte, specialize TGen<word>, Unit1.TObj>)' , 13 , [ _I , _ , _Eq , _ , _K , _Open , _K , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sPK , _ , __sp , __O , __sP , __C , _Comma , _ , __sP , _Dot , __sP , __C , _Close ] )
        {P1}
        {P2}
        // <...
        {P3}
        {P4}
        // ...>
        CheckTokensForLine ( 'generic procedure Bcd<P1:TObj; P2; P3: class; P4>(p: pointer);' , 14 , [ _K , _ , _K , _ , __pN , __pB , __pG , __ps , __pC , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pCK , __ps , __p_ , __pG , __pB , _Open , _I , _Col , _ , _I , _Close , _Semi ] )
        CheckTokensForLine ( 'T = specialize TFoo<byte, byte, Unit1.TBar, specialize TGen<word>>;' , 16 , [ _I , _ , _Eq , _ , _K , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sP , _Dot , __sP , _Comma , _ , __sPK , _ , __sP , __O , __sP , __C , __C , _Semi ] )
        CheckTokensForLine ( 'T1 = specialize TFoo<byte, byte, specialize TGen<word>, Unit1.TObj>;' , 19 , [ _I , _ , _Eq , _ , _K , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sPK , _ , __sP , __O , __sP , __C , _Comma , _ , __sP , _Dot , __sP , __C , _Semi ] )
        CheckTokensForLine ( 'T2 = specialize TFoo<byte, byte, Unit1.TObj, specialize TGen<word>>;' , 20 , [ _I , _ , _Eq , _ , _K , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sP , _Dot , __sP , _Comma , _ , __sPK , _ , __sP , __O , __sP , __C , __C , _Semi ] )
        {P1}
        {P2}
        {P3}
        {P4}
        CheckTokensForLine ( 'generic procedure Abc<P1:TBar; P2; P3: class; P4>(p: pointer);' , 22 , [ _K , _ , _K , _ , __pN , __pB , __pG , __ps , __pC , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pCK , __ps , __p_ , __pG , __pB , _Open , _I , _Col , _ , _I , _Close , _Semi ] )

        // implementation
        // Procname
        __pN := _I + ProcName
        // Ident, always
        __pd := _Dot
        if pamDots in pam2 then:
            __pd := _Dot + ProcName
        // gen param
        __pG := __gP
        if pamSupressGenParamAttr in pam2 then:
            __pG := _I
        // gen param in proc
        if pamGenParamIdent in pam2 then:
            __pG := _I + ProcName
        if pamGenParamKeyword in pam2 then:
            __pG := _I + ProcName
        // kwd includes indent
        __pC := __gC
        if pamSupressGenParamAttr in pam2 then:
            __pC := _I
        // gen param in proc
        if pamGenParamIdent in pam2 then:
            __pC := _I + ProcName
        if pamGenParamKeyword in pam2 then:
            __pC := _I + ProcName
        // kwd includes indent
        __pCK := __gCK
        if pamSupressGenParamAttr in pam2 then:
            __pCK := _K
        // gen param in proc
        if pamGenParamKeyword in pam2 then:
            __pCK := _K + ProcName
        __pB := _Open
        if pamGenParamSeparator in pam2 then:
            __pB := _Open + ProcName
        // <> Bracket
        __ps := _Comma
        if pamGenParamSeparator in pam2 then:
            __ps := _Comma + ProcName
        // :,
        __p_ := _
        if pamGenParamSym in pam2 then:
            __p_ := _ + ProcName
        // space

        CheckTokensForLine ( 'procedure TFoo.Abc;' , 27 , [ _K , _ , __pN , __pd , __pN , _Semi ] )
        CheckTokensForLine ( 'T = specialize TFoo<byte, byte, specialize TGen<word>, Unit1.TObj>;' , 29 , [ _I , _ , _Eq , _ , _K , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sPK , _ , __sP , __O , __sP , __C , _Comma , _ , __sP , _Dot , __sP , __C , _Semi ] )
        CheckTokensForLine ( 'specialize TFoo<byte, byte, specialize TGen<word>, Unit1.TObj>.Create;' , 31 , [ _K , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sPK , _ , __sP , __O , __sP , __C , _Comma , _ , __sP , _Dot , __sP , __C , _Dot , _I , _Semi ] )
        CheckTokensForLine ( 'generic procedure TBar.Bcd<P1; P2; P3; P4>(p: pointer);' , 34 , [ _K , _ , _K , _ , __pN , __pd , __pN , __pB , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __pB , _Open , _I , _Col , _ , _I , _Close , _Semi ] )
        CheckTokensForLine ( 'generic procedure Abc<P1; P2; P3; P4>(p: pointer);' , 37 , [ _K , _ , _K , _ , __pN , __pB , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __pB , _Open , _I , _Col , _ , _I , _Close , _Semi ] )

procedure TTestHighlighterPas . TestModifierAttributesForGenericDelphi:
    var
        pam1 , pam2 : TProcNameAttrbuteModes
        GP , GC , SP , ProcName , ProcParam , ProcType , ProcVal , ProcRes : TLazEditHighlighterAttributesModifier
        __O , __C : TExpTokenInfo
        __gP , __gC , __gCK , __sP , __sPK : TExpTokenInfo
        __pN , __pd , __pG , __pC , __pCK , __pB , __ps , __p_ : TExpTokenInfo
        i : Integer
    FKeepGenericModifierAttribs := True
    ReCreateEdit
    GP := PasHighLighter . GenericParamAttr
    GC := PasHighLighter . GenericConstraintAttr
    SP := PasHighLighter . SpecializeParamAttr
    ProcName := PasHighLighter . ProcedureHeaderName
    ProcParam := PasHighLighter . ProcedureHeaderParamAttr
    ProcType := PasHighLighter . ProcedureHeaderTypeAttr
    ProcVal := PasHighLighter . ProcedureHeaderValueAttr
    ProcRes := PasHighLighter . ProcedureHeaderResultAttr

    // 0
    // 4
    // 11
    // 27
    SetLines ( [ 'Unit A; {$mode objfpc} ' , 'interface' , 'type' , '' , 'TGen<P1> = class end;' , 'TFoo<P1,P2; P3: class; P4: TObject> = class' , 'procedure Abc;' , 'end;' , 'TFoo2<P1: TFoo<byte,byte,TObject,TObject>; P2> = class end;' , 'TFoo3<P1: TGen<byte>> = class end;' , '' , 'TObj = TObject;' , '' , 'TBar = class(TFoo<byte, byte, TGen<word>, Unit1.TObj>)' , 'procedure Bcd<P1:TObj; P2; P3: class; P4>(p: pointer);' , 'public type' , 'T = TFoo<byte, byte, Unit1.TBar, TGen<word>>;' , 'end;' , '' , 'T1 = TFoo<byte, byte, TGen<word>, Unit1.TObj>;' , 'T2 = TFoo<byte, byte, Unit1.TObj, TGen<word>>;' , '' , 'procedure Abc<P1:TBar; P2; P3: class; P4>(p: pointer);' , '' , '' , 'implementation' , '' , 'procedure TFoo<P1, P2, P3, P4>.Abc;' , 'begin {} end;' , '' , 'procedure TBar.Bcd<P1; P2; P3; P4>(p: pointer);' , 'begin {} end;' , '' , 'procedure Abc<P1; P2; P3; P4>(p: pointer);' , 'begin {} end;' , '' ] )

    for i := 0 to 15 do:
        case i and 7 of:
            0:
                pam1 := [ ]
                pam2 := pam1
            1:
                pam1 := [ pamDots ]
                pam2 := pam1
            2:
                pam1 := [ pamSupressGenParamAttr ]
                pam2 := [ pamGenParamIdent , pamSupressGenParamAttr ]
            3:
                pam1 := [ pamGenParamIdent , pamSupressGenParamAttr ]
                pam2 := [ pamSupressGenParamAttr ]
            4:
                pam1 := [ pamGenParamKeyword , pamSupressGenParamAttr ]
                pam2 := pam1
            5:
                pam1 := [ pamDots , pamGenParamSeparator ]
                pam2 := pam1
            // TODO: spaces don't work becaues FLastTokenTypeDeclExtraAttrib does reset it to eaNone
            //6: begin pam1 := [pamDots, pamGenParamSeparator, pamGenParamSym]; pam2 := pam1; end;
            //7: begin pam1 := [pamGenParamKeyword, pamGenParamSym, pamSupressGenParamAttr];    pam2 := pam1; end;
            else:
                continue
        PasHighLighter . ProcNameIntfAttributeMode := pam1
        PasHighLighter . ProcNameImplAttributeMode := pam2

        case i and 8 of:
            0:
                PasHighLighter . SpecializeParamAttributeMode := tamIdentifierOnly
                PasHighLighter . GenericConstraintAttributeMode := tamIdentifierOnly
            8:
                PasHighLighter . SpecializeParamAttributeMode := tamKeywords
                PasHighLighter . GenericConstraintAttributeMode := tamKeywords

        __O := _Open
        __C := _Close
        // Gen/Spec elemens in type decl / depending on tamKeywords;
        __gP := _I + GP
        // gen param
        __gC := _I + GC
        // gen constraint
        __gCK := _K
        if ( i and 8 ) <> 0 then:
            __gCK := _K + GC
        // Keyword as gen constraint
        __sP := _I + SP
        // specialize param
        __sPK := _K
        if ( i and 8 ) <> 0 then:
            __spK := _K + SP
        // Keyword as specialize param

        // Procname
        __pN := _I + ProcName
        // Ident, always
        __pd := _Dot
        if pamDots in pam1 then:
            __pd := _Dot + ProcName
        // gen param
        __pG := __gP
        if pamSupressGenParamAttr in pam1 then:
            __pG := _I
        // gen param in proc
        if pamGenParamIdent in pam1 then:
            __pG := _I + ProcName
        if pamGenParamKeyword in pam1 then:
            __pG := _I + ProcName
        // kwd includes indent
        __pC := __gC
        if pamSupressGenParamAttr in pam1 then:
            __pC := _I
        // gen param in proc
        if pamGenParamIdent in pam1 then:
            __pC := _I + ProcName
        if pamGenParamKeyword in pam1 then:
            __pC := _I + ProcName
        // kwd includes indent
        __pCK := __gCK
        if pamSupressGenParamAttr in pam1 then:
            __pCK := _K
        // gen param in proc
        if pamGenParamKeyword in pam1 then:
            __pCK := _K + ProcName
        __pB := _Open
        if pamGenParamSeparator in pam1 then:
            __pB := _Open + ProcName
        // <> Bracket
        __ps := _Comma
        if pamGenParamSeparator in pam1 then:
            __ps := _Comma + ProcName
        // :,
        __p_ := _
        if pamGenParamSym in pam1 then:
            __p_ := _ + ProcName
        // space

        CheckTokensForLine ( ' TGen<P1> = class end;' , 4 , [ _I , __O , __gP , __C , _ , _Eq , _ , _K , _ , _K , _Semi ] )
        CheckTokensForLine ( ' TFoo<P1,P2; P3: class; P4: TObject> = class' , 5 , [ _I , __O , __gP , _Comma , __gP , _Semi , _ , __gP , _Col , _ , __gcK , _Semi , _ , __gP , _Col , _ , __gC , __C , _ , _Eq , _ , _K ] )
        CheckTokensForLine ( 'procedure Abc;' , 6 , [ _K , _ , __pN , _Semi ] )
        //  as constraint
        CheckTokensForLine ( ' TFoo2<P1: TFoo<byte,byte,TObject,TObject>; P2> = class end;' , 8 , [ _I , __O , __gp , _Col , _ , __gC , __O , __sp , _Comma , __sp , _Comma , __sp , _Comma , __sp , __C , _Semi , _ , __gP , __C , _ , _Eq , _ , _K , _ , _K , _Semi ] )
        //  as constraint
        CheckTokensForLine ( ' TFoo3<P1: TGen<byte>> = class end;' , 9 , [ _I , __O , __gp , _Col , _ , __gC , __O , __sp , __C , __C , _ , _Eq , _ , _K , _ , _K , _Semi ] )
        // specialze
        // nested specialze
        CheckTokensForLine ( 'TBar = class(TFoo<byte, byte, TGen<word>, Unit1.TObj>)' , 13 , [ _I , _ , _Eq , _ , _K , _Open , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sp , __O , __sP , __C , _Comma , _ , __sP , _Dot , __sP , __C , _Close ] )
        {P1}
        {P2}
        // <...
        {P3}
        {P4}
        // ...>
        CheckTokensForLine ( ' procedure Bcd<P1:TObj; P2; P3: class; P4>(p: pointer);' , 14 , [ _K , _ , __pN , __pB , __pG , __ps , __pC , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pCK , __ps , __p_ , __pG , __pB , _Open , _I , _Col , _ , _I , _Close , _Semi ] )
        CheckTokensForLine ( 'T = TFoo<byte, byte, Unit1.TBar, TGen<word>>;' , 16 , [ _I , _ , _Eq , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sP , _Dot , __sP , _Comma , _ , __sP , __O , __sP , __C , __C , _Semi ] )
        CheckTokensForLine ( 'T1 = TFoo<byte, byte, TGen<word>, Unit1.TObj>;' , 19 , [ _I , _ , _Eq , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sP , __O , __sP , __C , _Comma , _ , __sP , _Dot , __sP , __C , _Semi ] )
        CheckTokensForLine ( 'T2 = TFoo<byte, byte, Unit1.TObj, TGen<word>>;' , 20 , [ _I , _ , _Eq , _ , _I , __O , __sP , _Comma , _ , __sP , _Comma , _ , __sP , _Dot , __sP , _Comma , _ , __sP , __O , __sP , __C , __C , _Semi ] )
        {P1}
        {P2}
        {P3}
        {P4}
        CheckTokensForLine ( ' procedure Abc<P1:TBar; P2; P3: class; P4>(p: pointer);' , 22 , [ _K , _ , __pN , __pB , __pG , __ps , __pC , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pCK , __ps , __p_ , __pG , __pB , _Open , _I , _Col , _ , _I , _Close , _Semi ] )

        // implementation
        // Procname
        __pN := _I + ProcName
        // Ident, always
        __pd := _Dot
        if pamDots in pam2 then:
            __pd := _Dot + ProcName
        // gen param
        __pG := __gP
        if pamSupressGenParamAttr in pam2 then:
            __pG := _I
        // gen param in proc
        if pamGenParamIdent in pam2 then:
            __pG := _I + ProcName
        if pamGenParamKeyword in pam2 then:
            __pG := _I + ProcName
        // kwd includes indent
        __pC := __gC
        if pamSupressGenParamAttr in pam2 then:
            __pC := _I
        // gen param in proc
        if pamGenParamIdent in pam2 then:
            __pC := _I + ProcName
        if pamGenParamKeyword in pam2 then:
            __pC := _I + ProcName
        // kwd includes indent
        __pCK := __gCK
        if pamSupressGenParamAttr in pam2 then:
            __pCK := _K
        // gen param in proc
        if pamGenParamKeyword in pam2 then:
            __pCK := _K + ProcName
        __pB := _Open
        if pamGenParamSeparator in pam2 then:
            __pB := _Open + ProcName
        // <> Bracket
        __ps := _Comma
        if pamGenParamSeparator in pam2 then:
            __ps := _Comma + ProcName
        // :,
        __p_ := _
        if pamGenParamSym in pam2 then:
            __p_ := _ + ProcName
        // space

        CheckTokensForLine ( 'procedure TFoo<P1, P2, P3, P4>.Abc;' , 27 , [ _K , _ , __pN , __pB , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __pB , __pd , __pN , _Semi ] )

        CheckTokensForLine ( 'procedure TBar.Bcd<P1; P2; P3; P4>(p: pointer);' , 30 , [ _K , _ , __pN , __pd , __pN , __pB , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __pB , _Open , _I , _Col , _ , _I , _Close , _Semi ] )
        CheckTokensForLine ( 'procedure Abc<P1; P2; P3; P4>(p: pointer);' , 33 , [ _K , _ , __pN , __pB , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __ps , __p_ , __pG , __pB , _Open , _I , _Col , _ , _I , _Close , _Semi ] )

procedure TTestHighlighterPas . TestCaretAsString:
    ReCreateEdit
    // 0
    // 5
    // 7
    // 8
    //12
    // actually the compiler does not allow ^ as pointer for result
    // 16
    // 17
    // 18
    // 18
    // 26
    // 27
    SetLines ( [ 'Unit A; interface' , 'var' , 'a:char=^o;' , 'a:somestring=^o^c;' , 'b:^char=nil;' , 'c:record A:char; B:^char; end=(a:^c;b:nil);' , 'type' , 'c=^char;' , 'c=type ^char;' , 'f=procedure(a:char=^c);' , 'const' , 'f:procedure(a:char=^c) =nil;' , 'd:record A:char; B:^char; end=(a:^c;b:nil);' , 'implementation' , 'function x(f:^char=^k^c):^v;' , 'var' , 'a:char=^o;' , 'b:^char=nil;' , 'type' , 'c=^char;' , 'begin' , 'i:=^f;' , 'x:=GetTypeData(PropInfo^.PropType{$IFNDEF FPC}^{$ENDIF});' , 'c:=p^;' , 'c:=p ^;' , 'c:=p(**)^;' , 'c:=p{} ^;' , 'i:=f(1)^;' , 'i:=f[1]^;' , 'i:=f^^;' , 'c:=p^+^i''e''^a#13^x;' , 'c:=x=^a and ^a=k and(^a^a=z);' , 'end;' , '' ] )

    CheckTokensForLine ( 'a:char=^o;' , 2 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkString , tkSymbol ] )
    CheckTokensForLine ( 'a:char=^o^c;' , 3 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkString , tkString , tkSymbol ] )
    CheckTokensForLine ( 'b:^char=nil;' , 4 , [ tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkSymbol , tkKey , tkSymbol ] )
    CheckTokensForLine ( 'c:record A:char; B:^char; end=(a:^c;b:nil);' , 5 , [ tkIdentifier , tkSymbol , tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkSpace , tkIdentifier , TK_Colon , tkSymbol , tkIdentifier , TK_Semi , tkSpace , tkKey , TK_Equal , TK_Bracket , tkIdentifier , TK_Colon , tkString , TK_Semi , tkIdentifier , TK_Colon , tkKey , TK_Bracket , TK_Semi ] )

    CheckTokensForLine ( 'c=^char;' , 7 , [ tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'c=type ^char;' , 8 , [ tkIdentifier , tkSymbol , tkKey , tkSpace , tkSymbol , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'f=procedure(a:char=^c);' , 9 , [ tkIdentifier , tkSymbol , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkString , TK_Bracket , TK_Semi ] )

    CheckTokensForLine ( 'f:procedure(a:char=^c) =nil;' , 11 , [ tkIdentifier , tkSymbol , tkKey , TK_Bracket , tkIdentifier , TK_Colon , tkIdentifier , TK_Equal , tkString , TK_Bracket , tkSpace , TK_Equal , tkKey , TK_Semi ] )

    CheckTokensForLine ( 'CONST d:record A:char; B:^char; end=(a:^c;b:nil);' , 12 , [ tkIdentifier , tkSymbol , tkKey , tkSpace , tkIdentifier , TK_Colon , tkIdentifier , TK_Semi , tkSpace , tkIdentifier , TK_Colon , tkSymbol , tkIdentifier , TK_Semi , tkSpace , tkKey , TK_Equal , TK_Bracket , tkIdentifier , TK_Colon , tkString , TK_Semi , tkIdentifier , TK_Colon , tkKey , TK_Bracket , TK_Semi ] )

    // function x(f
    // :^char=^k
    CheckTokensForLine ( 'function x(f:^char=^k):^v;' , 14 , [ tkKey , tkSpace , tkIdentifier + FAttrProcName , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkSymbol , tkString , tkString , tkSymbol , tkSymbol , tkSymbol , tkIdentifier , tkSymbol ] )
    // ):^v;
    CheckTokensForLine ( 'LOCAL a:char=^o;' , 16 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkString , tkSymbol ] )
    CheckTokensForLine ( 'LOCAL b:^char=nil;' , 17 , [ tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkSymbol , tkKey , tkSymbol ] )
    CheckTokensForLine ( 'LOCAL c=^char;' , 19 , [ tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkSymbol ] )
    CheckTokensForLine ( 'i:=^f' , 21 , [ tkIdentifier , tkSymbol , tkString , tkSymbol ] )

    // x:=GetTypeData(
    // PropInfo^.PropType
    CheckTokensForLine ( 'x:=GetTypeData(PropInfo^.PropType{$IFNDEF FPC}^{$ENDIF});' , 22 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkIdentifier , tkDirective , tkSymbol , tkDirective , tkSymbol , tkSymbol ] )
    // {$IFNDEF FPC}^{$ENDIF});

    CheckTokensForLine ( 'c:=p^;' , 23 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol ] )
    CheckTokensForLine ( 'c:=p ^;' , 24 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSpace , tkSymbol , tkSymbol ] )
    CheckTokensForLine ( 'c:=p(**)^;' , 25 , [ tkIdentifier , tkSymbol , tkIdentifier , tkComment , tkSymbol , tkSymbol ] )
    CheckTokensForLine ( 'c:=p{} ^;' , 26 , [ tkIdentifier , tkSymbol , tkIdentifier , tkComment , tkSpace , tkSymbol , tkSymbol ] )

    CheckTokensForLine ( 'c:=p(1)^;' , 27 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkNumber , tkSymbol , tkSymbol ] )
    CheckTokensForLine ( 'c:=p[1]^;' , 28 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkNumber , tkSymbol , tkSymbol ] )
    CheckTokensForLine ( 'c:=p^^;' , 29 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkSymbol ] )

    // c:=p^+
    // ^i'e'^a#13^x;
    CheckTokensForLine ( 'c:=p^+^i''e''^a#13^x;' , 30 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkSymbol , tkString , tkString , tkString , tkString , tkString , tkSymbol ] )
    // c:=x=^a
    // and ^a=k
    // and(^a^a=z
    // );'
    CheckTokensForLine ( 'c:=x=^a and ^a=k and(^a^a=z);' , 31 , [ tkIdentifier , tkSymbol , tkIdentifier , tkSymbol , tkString , tkSpace , tkKey , tkSpace , tkString , tkSymbol , tkIdentifier , tkSpace , tkKey , tkSymbol , tkString , tkString , tkSymbol , tkIdentifier , tkSymbol , tkSymbol ] )

procedure TTestHighlighterPas . TestFrameColorComments:
    procedure InitAttrib ( AnAttr : TLazCustomEditTextAttribute ; AColor : TColor ; AFeatures : TLazTextAttributeFeatures ):
        AnAttr . FrameColor := AColor
        AnAttr . Features := AnAttr . Features - [ lafPastEOL ] + AFeatures
    procedure ClearCustomWord:
        PasHighLighter . CustomTokenCount := 0
    procedure InitCustomWordAttrib ( ACount , AnIndex : integer ; AColor : TColor ; AText : String ):
        var
            t : TSynPasSynCustomToken
        PasHighLighter . CustomTokenCount := ACount
        t := PasHighLighter . CustomTokens [ AnIndex ]
        t . MatchTokenKinds := [ tkComment ]
        t . Tokens . Text := AText
        t . Markup . FrameColor := AColor
        t . Markup . FramePriority := 19999
    var
        i : Integer
    ReCreateEdit
    // 0
    SetLines ( [ 'Unit A; {$Mode objfpc} interface' , ' {abc' , ' def' , '{d}-' , ' foo}' , '' ] )

    for i := 0 to 5 do:
        case i of:
            0:
                InitAttrib ( PasHighLighter . CommentAttri , clRed , [ ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clNone , [ ] )
            1:
                InitAttrib ( PasHighLighter . CommentAttri , clRed , [ ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clNone , [ lafPastEOL ] )
            2:
                InitAttrib ( PasHighLighter . CommentAttri , clNone , [ ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ ] )
            3:
                InitAttrib ( PasHighLighter . CommentAttri , clNone , [ lafPastEOL ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ ] )
            4:
                InitAttrib ( PasHighLighter . CommentAttri , clRed , [ ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ ] )
            5:
                InitAttrib ( PasHighLighter . CommentAttri , clBlue , [ ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ ] )

        {}
        CheckTokenFrameColors ( 1 , [ tfe ( 2 ) , tfe ( 4 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 2 , [ tfe ( 6 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 3 , [ tfe ( 4 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 4 , [ tfe ( 7 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )

        InitCustomWordAttrib ( 1 , 0 , clGreen , '{' )
        {}
        CheckTokenFrameColors ( 1 , [ tfe ( 2 ) , tfe ( 1 , clGreen , clGreen , clGreen ) , tfe ( 3 , clNone , clRed , clRed ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 2 , [ tfe ( 6 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 3 , [ tfe ( 1 , clGreen , clGreen , clGreen ) , tfe ( 3 , clNone , clRed , clRed ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 4 , [ tfe ( 7 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )

        InitCustomWordAttrib ( 1 , 0 , clGreen , 'abc' )
        {}
        CheckTokenFrameColors ( 1 , [ tfe ( 2 ) , tfe ( 1 , clRed , clNone , clRed ) , tfe ( 3 , clGreen , clGreen , clGreen ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 2 , [ tfe ( 6 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 3 , [ tfe ( 4 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )
        {}
        CheckTokenFrameColors ( 4 , [ tfe ( 7 , clRed , clRed , clRed ) , tfe ( 0 ) ] , True )

        ClearCustomWord

    for i := 0 to 5 do:
        case i of:
            0:
                InitAttrib ( PasHighLighter . CommentAttri , clRed , [ lafPastEOL ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clNone , [ ] )
            1:
                InitAttrib ( PasHighLighter . CommentAttri , clRed , [ lafPastEOL ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clNone , [ lafPastEOL ] )
            2:
                InitAttrib ( PasHighLighter . CommentAttri , clNone , [ ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ lafPastEOL ] )
            3:
                InitAttrib ( PasHighLighter . CommentAttri , clNone , [ lafPastEOL ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ lafPastEOL ] )
            4:
                InitAttrib ( PasHighLighter . CommentAttri , clRed , [ lafPastEOL ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ lafPastEOL ] )
            5:
                InitAttrib ( PasHighLighter . CommentAttri , clBlue , [ lafPastEOL ] )
                InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ lafPastEOL ] )

        // Note: frame at col=1 may be changed to red
        {}
        CheckTokenFrameColors ( 1 , [ tfe ( 2 ) , tfe ( 4 , clRed , clNone , clRed ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
        {}
        CheckTokenFrameColors ( 2 , [ tfe ( 6 , clNone , clNone , clRed ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
        {}
        CheckTokenFrameColors ( 3 , [ tfe ( 4 , clNone , clNone , clRed ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
        {}
        CheckTokenFrameColors ( 4 , [ tfe ( 7 , clNone , clRed , clRed ) , tfe ( 0 , clNone ) ] , True )

        InitCustomWordAttrib ( 1 , 0 , clGreen , 'abc' )
        {}
        CheckTokenFrameColors ( 1 , [ tfe ( 2 ) , tfe ( 1 , clRed , clNone , clRed ) , tfe ( 3 , clGreen , clGreen , clGreen ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
        {}
        CheckTokenFrameColors ( 2 , [ tfe ( 6 , clNone , clNone , clRed ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
        {}
        CheckTokenFrameColors ( 3 , [ tfe ( 4 , clNone , clNone , clRed ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
        {}
        CheckTokenFrameColors ( 4 , [ tfe ( 7 , clNone , clRed , clRed ) , tfe ( 0 , clNone ) ] , True )

        ClearCustomWord

    InitAttrib ( PasHighLighter . CommentAttri , clRed , [ lafPastEOL ] )
    InitAttrib ( PasHighLighter . CommentCurlyAttri , clBlue , [ ] )
    {}
    CheckTokenFrameColors ( 1 , [ tfe ( 2 ) , tfe ( 4 , clBlue , clBlue , clBlue ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
    {}
    CheckTokenFrameColors ( 2 , [ tfe ( 6 , clBlue , clBlue , clBlue ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
    {}
    CheckTokenFrameColors ( 3 , [ tfe ( 4 , clBlue , clBlue , clBlue ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
    {}
    CheckTokenFrameColors ( 4 , [ tfe ( 7 , clBlue , clBlue , clBlue ) , tfe ( 0 , clNone ) ] , True )

    InitAttrib ( PasHighLighter . CommentAttri , clBlue , [ ] )
    InitAttrib ( PasHighLighter . CommentCurlyAttri , clRed , [ lafPastEOL ] )
    {}
    CheckTokenFrameColors ( 1 , [ tfe ( 2 ) , tfe ( 4 , clRed , clBlue , clRed ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
    {}
    CheckTokenFrameColors ( 2 , [ tfe ( 6 , clBlue , clBlue , clRed ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
    {}
    CheckTokenFrameColors ( 3 , [ tfe ( 4 , clBlue , clBlue , clRed ) , tfe ( 0 , clNone , clNone , clRed ) ] , True )
    {}
    CheckTokenFrameColors ( 4 , [ tfe ( 7 , clBlue , clRed , clRed ) , tfe ( 0 , clNone ) ] , True )

procedure TTestHighlighterPas . TestFoldNodeInfo:
    Procedure CheckNode ( ALine : TLineIdx ; AFilter : TSynFoldActions ; AFoldGroup : Integer ; AColumn : integer ; AAllColIndex , LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd : Integer ; FoldType , FoldTypeCompatible : TPascalCodeFoldBlockType ; FoldGroup : Integer ; FoldAction : TSynFoldActions ):
        var
            nd : TLazEditFoldNodeInfo
            l : TLazEditFoldNodeInfoList
        l := PasHighLighter . FoldNodeInfo [ ALine ]

        // use NodeInfoEx
        nd := PasHighLighter . FoldNodeInfo [ ALine ] . NodeInfoEx ( AColumn , AFilter , AFoldGroup )
        CheckPasFoldNodeInfo ( '' , nd , ALine , AColumn , AAllColIndex , LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd , FoldType , FoldTypeCompatible , FoldGroup , FoldAction )

        // use filter
        l . ClearFilter
        l . ActionFilter := AFilter
        l . GroupFilter := AFoldGroup
        nd := PasHighLighter . FoldNodeInfo [ ALine ] . Item [ AColumn ]
        CheckPasFoldNodeInfo ( '' , nd , ALine , AColumn , AAllColIndex , LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd , FoldType , FoldTypeCompatible , FoldGroup , FoldAction )
    Procedure CheckNode ( ALine : TLineIdx ; AFilter : TSynFoldActions ; AFoldGroup : Integer ; AColumn : integer ; LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd : Integer ; FoldType , FoldTypeCompatible : TPascalCodeFoldBlockType ; FoldGroup : Integer ; FoldAction : TSynFoldActions ):
        CheckNode ( ALine , AFilter , AFoldGroup , AColumn , - 1 , LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd , FoldType , FoldTypeCompatible , FoldGroup , FoldAction )
    FKeepGenericModifierAttribs := False
    ReCreateEdit
    PushBaseName ( '' )
    //  // +(\d+) +(\d+) +(\d+) +(\d+) +(\d+) +(\d+) +(\d+) +(\d+) +(\d+) +(\d+) +(\S+)
    // CheckNode( 0, [], 0,   $1,   $2, $3,   $4, $5,   $6, $7,   $8, $9,  $10, [$11]);

    //Line, [filter], group,   Idx,   LogXStart End   FldLvlStart End   NestLvlStart End   FldType FldTypeCompat   FldGroup  [FldAction]

    {%region TEXT 1}

    {%region TEXT 1 -- [cfbtBeginEnd..cfbtNone], []}
    PopPushBaseName ( 'Text 1 -- [cfbtBeginEnd..cfbtNone], [], 0' )
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([]);

    CheckFoldInfoCounts ( '' , [ ] , 0 , [ 1 , 1 , 1 , 1 , 1 , 3 , 0 , 1 , 2 , 1 , 2 , 2 ] )

    // Line 0:   program foo;                                                 # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ ] , 0 , 0 , 0 , 0 , 7 , 0 , 1 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   procedure a;                                                 # pasminlvl=1 endlvl=2
    CheckNode ( 1 , [ ] , 0 , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   {$ifdef a}                                                   # pasminlvl=2 endlvl=2
    CheckNode ( 2 , [ ] , 0 , 0 , 0 , 1 , 7 , 0 , 1 , 0 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 3:   begin                                                        # pasminlvl=2 endlvl=3
    CheckNode ( 3 , [ ] , 0 , 0 , 0 , 0 , 5 , 2 , 3 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 4:   {$endif}                                                     # pasminlvl=3 endlvl=3
    CheckNode ( 4 , [ ] , 0 , 0 , 0 , 1 , 7 , 1 , 0 , 1 , 0 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 5:     {$ifdef b} if a then begin {$endif}                        zz# pasminlvl=3 endlvl=4
    CheckNode ( 5 , [ ] , 0 , 0 , 0 , 3 , 9 , 0 , 1 , 0 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaMarkup , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 5 , [ ] , 0 , 1 , 1 , 23 , 28 , 3 , 4 , 3 , 4 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    CheckNode ( 5 , [ ] , 0 , 2 , 2 , 30 , 36 , 1 , 0 , 1 , 0 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaMarkup , sfaOneLineClose , sfaSingleLine ] )
    // Line 6:       writeln()                                                # pasminlvl=4 endlvl=4
    // Line 7:     end;                                                       # pasminlvl=3 endlvl=3
    CheckNode ( 7 , [ ] , 0 , 0 , 0 , 2 , 5 , 4 , 3 , 4 , 3 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 8:   end;                                                         # pasminlvl=1 endlvl=1
    CheckNode ( 8 , [ ] , 0 , 0 , 0 , 0 , 3 , 3 , 2 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 8 , [ ] , 0 , 1 , 1 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 9:   begin                                                        # pasminlvl=1 endlvl=2
    CheckNode ( 9 , [ ] , 0 , 0 , 0 , 0 , 5 , 1 , 2 , 1 , 2 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 10:   end.                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 10 , [ ] , 0 , 0 , 0 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 10 , [ ] , 0 , 1 , 1 , 0 , 3 , 1 , 0 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 11:   //                                                          # pasminlvl=0 endlvl=0
    CheckNode ( 11 , [ ] , 0 , 0 , 0 , 0 , 2 , 0 , 1 , 0 , 1 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaOpen , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 11 , [ ] , 0 , 1 , 1 , 2 , 2 , 1 , 0 , 1 , 0 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaClose , sfaOneLineClose , sfaLastLineClose , sfaSingleLine ] )
    {%endregion TEXT 1 -- [cfbtBeginEnd..cfbtNone], []}

    {%region TEXT 1 -- [cfbtBeginEnd..cfbtNone], [] grp=1}
    PopPushBaseName ( 'Text 1 -- [cfbtBeginEnd..cfbtNone], [], grp=1' )
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([],1);

    CheckFoldInfoCounts ( '' , [ ] , 1 , [ 1 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 2 , 1 , 2 , 2 ] )

    // Line 0:   program foo;                                                 # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ ] , 1 , 0 , 0 , 0 , 7 , 0 , 1 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   procedure a;                                                 # pasminlvl=1 endlvl=2
    CheckNode ( 1 , [ ] , 1 , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   {$ifdef a}                                                   # pasminlvl=2 endlvl=2
    // Line 3:   begin                                                        # pasminlvl=2 endlvl=3
    CheckNode ( 3 , [ ] , 1 , 0 , 0 , 0 , 5 , 2 , 3 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 4:   {$endif}                                                     # pasminlvl=3 endlvl=3
    // Line 5:     {$ifdef b} if a then begin {$endif}                                                    # pasminlvl=3 endlvl=4
    CheckNode ( 5 , [ ] , 1 , 0 , 1 , 23 , 28 , 3 , 4 , 3 , 4 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 6:       writeln()                                                # pasminlvl=4 endlvl=4
    // Line 7:     end;                                                       # pasminlvl=3 endlvl=3
    CheckNode ( 7 , [ ] , 1 , 0 , 0 , 2 , 5 , 4 , 3 , 4 , 3 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 8:   end;                                                         # pasminlvl=1 endlvl=1
    CheckNode ( 8 , [ ] , 1 , 0 , 0 , 0 , 3 , 3 , 2 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 8 , [ ] , 1 , 1 , 1 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 9:   begin                                                        # pasminlvl=1 endlvl=2
    CheckNode ( 9 , [ ] , 1 , 0 , 0 , 0 , 5 , 1 , 2 , 1 , 2 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 10:   end.                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 10 , [ ] , 1 , 0 , 0 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 10 , [ ] , 1 , 1 , 1 , 0 , 3 , 1 , 0 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 11:   //                                                          # pasminlvl=0 endlvl=0
    CheckNode ( 11 , [ ] , 1 , 0 , 0 , 0 , 2 , 0 , 1 , 0 , 1 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaOpen , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 11 , [ ] , 1 , 1 , 1 , 2 , 2 , 1 , 0 , 1 , 0 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaClose , sfaOneLineClose , sfaLastLineClose , sfaSingleLine ] )
    {%endregion TEXT 1 -- [cfbtBeginEnd..cfbtNone], [] grp=1}

    {%region TEXT 1 -- [cfbtBeginEnd,cfbtIfDef], [] grp=1}
    PopPushBaseName ( 'Text 1 -- [cfbtBeginEnd,cfbtIfDef], [], grp=4' )
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd , cfbtIfDef ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([],4);

    CheckFoldInfoCounts ( '' , [ ] , 1 , [ 1 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 2 , 1 , 2 , 2 ] )

    // Line 0:   program foo;                                                 # pasminlvl=0 endlvl=0
    CheckNode ( 0 , [ ] , 1 , 0 , 0 , 7 , 0 , 0 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMultiLine ] )
    // program
    // Line 1:   procedure a;                                                 # pasminlvl=0 endlvl=0
    CheckNode ( 1 , [ ] , 1 , 0 , 0 , 9 , 1 , 1 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMultiLine ] )
    // procedure
    // Line 2:   {$ifdef a}                                                   # pasminlvl=0 endlvl=0
    // Line 3:   begin                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 3 , [ ] , 1 , 0 , 0 , 5 , 2 , 2 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMultiLine ] )
    // begin
    // Line 4:   {$endif}                                                     # pasminlvl=0 endlvl=0
    // Line 5:     {$ifdef b} if a then begin {$endif}                                                    # pasminlvl=0 endlvl=1
    CheckNode ( 5 , [ ] , 1 , 0 , 23 , 28 , 0 , 1 , 3 , 4 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    //  begin
    // Line 6:       writeln()                                                # pasminlvl=1 endlvl=1
    // Line 7:     end;                                                       # pasminlvl=0 endlvl=0
    CheckNode ( 7 , [ ] , 1 , 0 , 2 , 5 , 1 , 0 , 4 , 3 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    //  end
    // Line 8:   end;                                                         # pasminlvl=0 endlvl=0
    CheckNode ( 8 , [ ] , 1 , 0 , 0 , 3 , 3 , 3 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMultiLine ] )
    // end;
    CheckNode ( 8 , [ ] , 1 , 1 , 0 , 3 , 2 , 2 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMultiLine ] )
    // end;
    // Line 9:   begin                                                        # pasminlvl=0 endlvl=1
    CheckNode ( 9 , [ ] , 1 , 0 , 0 , 5 , 0 , 1 , 1 , 2 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // begin
    // Line 10:   end.                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 10 , [ ] , 1 , 0 , 0 , 3 , 1 , 0 , 2 , 1 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // end.
    CheckNode ( 10 , [ ] , 1 , 1 , 0 , 3 , 1 , 1 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMultiLine ] )
    // end.
    // Line 11:   //                                                          # pasminlvl=0 endlvl=0
    CheckNode ( 11 , [ ] , 1 , 0 , 0 , 2 , 0 , 0 , 0 , 1 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMultiLine ] )
    // //
    CheckNode ( 11 , [ ] , 1 , 1 , 2 , 2 , 1 , 1 , 1 , 0 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaLastLineClose , sfaMultiLine ] )
    // /
    {%endregion TEXT 1 -- [cfbtBeginEnd..cfbtNone], [] grp=4}

    {%region TEXT 1 -- [cfbtBeginEnd..cfbtNone], [sfaFold, sfaMultiLine]}
    PopPushBaseName ( 'Text 1 -- [cfbtBeginEnd..cfbtNone], [sfaFold, sfaMultiLine], 0' )
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([sfaFold, sfaMultiLine]);

    CheckFoldInfoCounts ( '' , [ sfaFold , sfaMultiLine ] , 0 , [ 1 , 1 , 1 , 1 , 1 , 1 , 0 , 1 , 2 , 1 , 2 , 0 ] )

    // Line 0:   program foo;                                                 # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ sfafold , sfaMultiLine ] , 0 , 0 , 0 , 7 , 0 , 1 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   procedure a;                                                 # pasminlvl=1 endlvl=2
    CheckNode ( 1 , [ sfafold , sfaMultiLine ] , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   {$ifdef a}                                                   # pasminlvl=2 endlvl=2
    CheckNode ( 2 , [ sfafold , sfaMultiLine ] , 0 , 0 , 1 , 7 , 0 , 1 , 0 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 3:   begin                                                        # pasminlvl=2 endlvl=3
    CheckNode ( 3 , [ sfafold , sfaMultiLine ] , 0 , 0 , 0 , 5 , 2 , 3 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 4:   {$endif}                                                     # pasminlvl=3 endlvl=3
    CheckNode ( 4 , [ sfafold , sfaMultiLine ] , 0 , 0 , 1 , 7 , 1 , 0 , 1 , 0 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 5:     {$ifdef b} if a then begin {$endif}                                                    # pasminlvl=3 endlvl=4
    CheckNode ( 5 , [ sfafold , sfaMultiLine ] , 0 , 0 , 23 , 28 , 3 , 4 , 3 , 4 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 6:       writeln()                                                # pasminlvl=4 endlvl=4
    // Line 7:     end;                                                       # pasminlvl=3 endlvl=3
    CheckNode ( 7 , [ sfafold , sfaMultiLine ] , 0 , 0 , 2 , 5 , 4 , 3 , 4 , 3 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 8:   end;                                                         # pasminlvl=1 endlvl=1
    CheckNode ( 8 , [ sfafold , sfaMultiLine ] , 0 , 0 , 0 , 3 , 3 , 2 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 8 , [ sfafold , sfaMultiLine ] , 0 , 1 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 9:   begin                                                        # pasminlvl=1 endlvl=2
    CheckNode ( 9 , [ sfafold , sfaMultiLine ] , 0 , 0 , 0 , 5 , 1 , 2 , 1 , 2 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 10:   end.                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 10 , [ sfafold , sfaMultiLine ] , 0 , 0 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 10 , [ sfafold , sfaMultiLine ] , 0 , 1 , 0 , 3 , 1 , 0 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 11:   //                                                          # pasminlvl=0 endlvl=0

    {%endregion TEXT 1 -- [cfbtBeginEnd..cfbtNone], [sfaFold, sfaMultiLine]}

    {%region TEXT 1 -- [cfbtBeginEnd..cfbtNone], [sfaMarkup, sfaMultiLine]}
    PopPushBaseName ( 'Text 1 -- [cfbtBeginEnd..cfbtNone]-cfbtIfDef, [sfaMarkup, sfaMultiLine], 0' )
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtIfDef ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([sfaMarkup, sfaMultiLine]);

    CheckFoldInfoCounts ( '' , [ sfaMarkup , sfaMultiLine ] , 0 , [ 1 , 1 , 0 , 1 , 0 , 1 , 0 , 1 , 2 , 1 , 2 , 0 ] )
    // Line 0:   program foo;                                                 # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 7 , 0 , 1 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   procedure a;                                                 # pasminlvl=1 endlvl=2
    CheckNode ( 1 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   {$ifdef a}                                                   # pasminlvl=2 endlvl=2
    // TODO add check for IFDEF
    // Line 3:   begin                                                        # pasminlvl=2 endlvl=3
    CheckNode ( 3 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 5 , 2 , 3 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 4:   {$endif}                                                     # pasminlvl=3 endlvl=3
    // Line 5:     {$ifdef b} if a then begin {$endif}                                                    # pasminlvl=3 endlvl=4
    // TODO add chek for IFDEF
    CheckNode ( 5 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 23 , 28 , 3 , 4 , 3 , 4 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 6:       writeln()                                                # pasminlvl=4 endlvl=4
    // Line 7:     end;                                                       # pasminlvl=3 endlvl=3
    CheckNode ( 7 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 2 , 5 , 4 , 3 , 4 , 3 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 8:   end;                                                         # pasminlvl=1 endlvl=1
    CheckNode ( 8 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 3 , 3 , 2 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 8 , [ sfamarkup , sfaMultiLine ] , 0 , 1 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 9:   begin                                                        # pasminlvl=1 endlvl=2
    CheckNode ( 9 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 5 , 1 , 2 , 1 , 2 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 10:   end.                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 10 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 10 , [ sfamarkup , sfaMultiLine ] , 0 , 1 , 0 , 3 , 1 , 0 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 11:   //                                                          # pasminlvl=0 endlvl=0

    {%endregion TEXT 1 -- [cfbtBeginEnd..cfbtNone], [sfaMarkup, sfaMultiLine]}

    {%region TEXT 1 -- [cfbtBeginEnd..cfbtNone], [sfaMarkup, sfaMultiLine]}
    PopPushBaseName ( 'Text 1 -- [cfbtBeginEnd..cfbtNone], [sfaMarkup, sfaMultiLine], cfbtIfDef 0' )
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] , [ cfbtIfDef ] )
    //DebugFoldInfo([sfaMarkup, sfaMultiLine]);

    CheckFoldInfoCounts ( '' , [ sfaMarkup , sfaMultiLine ] , 0 , [ 1 , 1 , 1 , 1 , 1 , 3 , 0 , 1 , 2 , 1 , 2 , 0 ] )
    // Line 0:   program foo;                                                 # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 7 , 0 , 1 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   procedure a;                                                 # pasminlvl=1 endlvl=2
    CheckNode ( 1 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   {$ifdef a}                                                   # pasminlvl=2 endlvl=2
    // TODO add chek for IFDEF
    // Line 3:   begin                                                        # pasminlvl=2 endlvl=3
    CheckNode ( 3 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 5 , 2 , 3 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 4:   {$endif}                                                     # pasminlvl=3 endlvl=3
    // Line 5:     {$ifdef b} if a then begin {$endif}                                                    # pasminlvl=3 endlvl=4
    // TODO add chek for IFDEF
    CheckNode ( 5 , [ sfamarkup , sfaMultiLine ] , 0 , 1 , 23 , 28 , 3 , 4 , 3 , 4 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 6:       writeln()                                                # pasminlvl=4 endlvl=4
    // Line 7:     end;                                                       # pasminlvl=3 endlvl=3
    CheckNode ( 7 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 2 , 5 , 4 , 3 , 4 , 3 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 8:   end;                                                         # pasminlvl=1 endlvl=1
    CheckNode ( 8 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 3 , 3 , 2 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 8 , [ sfamarkup , sfaMultiLine ] , 0 , 1 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 9:   begin                                                        # pasminlvl=1 endlvl=2
    CheckNode ( 9 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 5 , 1 , 2 , 1 , 2 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 10:   end.                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 10 , [ sfamarkup , sfaMultiLine ] , 0 , 0 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 10 , [ sfamarkup , sfaMultiLine ] , 0 , 1 , 0 , 3 , 1 , 0 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 11:   //                                                          # pasminlvl=0 endlvl=0

    {%endregion TEXT 1 -- [cfbtBeginEnd..cfbtNone], [sfaMarkup, sfaMultiLine]}

    {%region TEXT 1 -- [cfbtBeginEnd..cfbtNone]-[cfbtProcedure], [cfbtSlashComment]}
    PopPushBaseName ( 'Text 1 -- [cfbtBeginEnd..cfbtNone]-[cfbtProcedure], [cfbtSlashComment], 0' )
    SetLines ( TestTextFoldInfo1 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtProcedure ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ cfbtSlashComment ] )
    //DebugFoldInfo([]);

    CheckFoldInfoCounts ( '' , [ ] , 0 , [ 1 , 1 , 1 , 1 , 1 , 3 , 0 , 1 , 2 , 1 , 2 , 2 , 0 ] )

    // Line 0:   program foo;                                                 # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ ] , 0 , 0 , 0 , 7 , 0 , 1 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   procedure a;                                                 # pasminlvl=1 endlvl=1
    CheckNode ( 1 , [ ] , 0 , 0 , 0 , 9 , 1 , 1 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMultiLine ] )
    // Line 2:   {$ifdef a}                                                   # pasminlvl=1 endlvl=1
    CheckNode ( 2 , [ ] , 0 , 0 , 1 , 7 , 0 , 1 , 0 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 3:   begin                                                        # pasminlvl=1 endlvl=2
    CheckNode ( 3 , [ ] , 0 , 0 , 0 , 5 , 1 , 2 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 4:   {$endif}                                                     # pasminlvl=2 endlvl=2
    CheckNode ( 4 , [ ] , 0 , 0 , 1 , 7 , 1 , 0 , 1 , 0 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 5:     {$ifdef b} if a then begin {$endif}                                                    # pasminlvl=2 endlvl=3
    CheckNode ( 5 , [ ] , 0 , 0 , 3 , 9 , 0 , 1 , 0 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaMarkup , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 5 , [ ] , 0 , 1 , 23 , 28 , 2 , 3 , 3 , 4 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    CheckNode ( 5 , [ ] , 0 , 2 , 30 , 36 , 1 , 0 , 1 , 0 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaMarkup , sfaOneLineClose , sfaSingleLine ] )
    // Line 6:       writeln()                                                # pasminlvl=3 endlvl=3
    // Line 7:     end;                                                       # pasminlvl=2 endlvl=2
    CheckNode ( 7 , [ ] , 0 , 0 , 2 , 5 , 3 , 2 , 4 , 3 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 8:   end;                                                         # pasminlvl=1 endlvl=1
    CheckNode ( 8 , [ ] , 0 , 0 , 0 , 3 , 2 , 1 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 8 , [ ] , 0 , 1 , 0 , 3 , 2 , 2 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMultiLine ] )
    // Line 9:   begin                                                        # pasminlvl=1 endlvl=2
    CheckNode ( 9 , [ ] , 0 , 0 , 0 , 5 , 1 , 2 , 1 , 2 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 10:   end.                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 10 , [ ] , 0 , 0 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 10 , [ ] , 0 , 1 , 0 , 3 , 1 , 0 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 11:   //                                                          # pasminlvl=0 endlvl=0
    CheckNode ( 11 , [ ] , 0 , 0 , 0 , 2 , 0 , 1 , 0 , 1 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldHide , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 11 , [ ] , 0 , 1 , 2 , 2 , 1 , 0 , 1 , 0 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaOneLineClose , sfaLastLineClose , sfaSingleLine ] )
    {%endregion TEXT 1 -- [cfbtBeginEnd..cfbtNone]-[cfbtProcedure], [cfbtSlashComment]}

    {%endregion TEXT 1}

    {%region TEXT 2}

    {%region TEXT 2 -- [cfbtBeginEnd..cfbtNone], []}
    PopPushBaseName ( 'Text 2 -- [cfbtBeginEnd..cfbtNone], [], 0' )
    SetLines ( TestTextFoldInfo2 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([]);

    CheckFoldInfoCounts ( '' , [ ] , 0 , [ 1 , 1 , 10 , 2 , 4 , 5 , 2 , 3 ] )

    // Line 0:   program foo;                                                 # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ ] , 0 , 0 , 0 , 7 , 0 , 1 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   procedure a;                                                 # pasminlvl=1 endlvl=2
    CheckNode ( 1 , [ ] , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   {$ifdef a} begin {$ifdef b} repeat a; {$endif} until b; {$ifdef c} try {$else} //x                                                     zz# pasminlvl=2 endlvl=4
    CheckNode ( 2 , [ ] , 0 , 0 , 1 , 7 , 0 , 1 , 0 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // {$IFDEF A}
    CheckNode ( 2 , [ ] , 0 , 1 , 11 , 16 , 2 , 3 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // begin
    CheckNode ( 2 , [ ] , 0 , 2 , 18 , 24 , 1 , 2 , 1 , 2 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaMarkup , sfaOneLineOpen , sfaSingleLine ] )
    // {$IFDEF B}
    CheckNode ( 2 , [ ] , 0 , 3 , 28 , 34 , 3 , 4 , 3 , 4 , cfbtRepeat , cfbtRepeat , FOLDGROUP_PASCAL , [ sfaOpen , sfaMarkup , sfaOneLineOpen , sfaSingleLine ] )
    // repeat a;
    CheckNode ( 2 , [ ] , 0 , 4 , 39 , 45 , 2 , 1 , 2 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaMarkup , sfaOneLineClose , sfaSingleLine ] )
    // {$ENDIF}
    CheckNode ( 2 , [ ] , 0 , 5 , 47 , 52 , 4 , 3 , 4 , 3 , cfbtRepeat , cfbtRepeat , FOLDGROUP_PASCAL , [ sfaClose , sfaMarkup , sfaOneLineClose , sfaSingleLine ] )
    // until b;
    CheckNode ( 2 , [ ] , 0 , 6 , 57 , 63 , 1 , 2 , 1 , 2 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaMarkup , sfaOneLineOpen , sfaSingleLine ] )
    // {$IFDEF c}
    CheckNode ( 2 , [ ] , 0 , 7 , 67 , 70 , 3 , 4 , 3 , 4 , cfbtTry , cfbtTry , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // try
    CheckNode ( 2 , [ ] , 0 , 8 , 72 , 77 , 2 , 1 , 2 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaMarkup , sfaOneLineClose , sfaSingleLine , sfaCloseAndOpen ] )
    // {$ELSE}
    CheckNode ( 2 , [ ] , 0 , 9 , 72 , 77 , 1 , 2 , 1 , 2 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaMarkup , sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine , sfaCloseAndOpen ] )
    // {$ELSE}
    // Line 3:     //foo                                                      # pasminlvl=4 endlvl=4
    CheckNode ( 3 , [ ] , 0 , 0 , 2 , 4 , 4 , 5 , 4 , 5 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaOpen , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 3 , [ ] , 0 , 1 , 7 , 7 , 5 , 4 , 5 , 4 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaClose , sfaOneLineClose , sfaCloseForNextLine , sfaSingleLine ] )
    // Line 4:     finally repeat x; {$endif c} until y;                                      # pasminlvl=4 endlvl=5
    CheckNode ( 4 , [ ] , 0 , 0 , 2 , 9 , 4 , 5 , 4 , 5 , cfbtExcept , cfbtExcept , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    CheckNode ( 4 , [ ] , 0 , 1 , 10 , 16 , 5 , 6 , 5 , 6 , cfbtRepeat , cfbtRepeat , FOLDGROUP_PASCAL , [ sfaOpen , sfaMarkup , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 4 , [ ] , 0 , 2 , 21 , 27 , 2 , 1 , 2 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    CheckNode ( 4 , [ ] , 0 , 3 , 31 , 36 , 6 , 5 , 6 , 5 , cfbtRepeat , cfbtRepeat , FOLDGROUP_PASCAL , [ sfaClose , sfaMarkup , sfaOneLineClose , sfaSingleLine ] )
    // Line 5:     repeat m; until n; end; {$endif a} //                                      # pasminlvl=3 endlvl=3
    CheckNode ( 5 , [ ] , 0 , 0 , 2 , 8 , 5 , 6 , 5 , 6 , cfbtRepeat , cfbtRepeat , FOLDGROUP_PASCAL , [ sfaOpen , sfaMarkup , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 5 , [ ] , 0 , 1 , 12 , 17 , 6 , 5 , 6 , 5 , cfbtRepeat , cfbtRepeat , FOLDGROUP_PASCAL , [ sfaClose , sfaMarkup , sfaOneLineClose , sfaSingleLine ] )
    CheckNode ( 5 , [ ] , 0 , 2 , 21 , 24 , 5 , 4 , 5 , 4 , cfbtExcept , cfbtExcept , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 5 , [ ] , 0 , 3 , 21 , 24 , 4 , 3 , 4 , 3 , cfbtTry , cfbtTry , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 5 , [ ] , 0 , 4 , 27 , 33 , 1 , 0 , 1 , 0 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 6:   end                                                          # pasminlvl=1 endlvl=1
    CheckNode ( 6 , [ ] , 0 , 0 , 0 , 3 , 3 , 2 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 6 , [ ] , 0 , 1 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 7:   begin end.                                                   # pasminlvl=0 endlvl=0
    CheckNode ( 7 , [ ] , 0 , 0 , 0 , 5 , 1 , 2 , 1 , 2 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaMarkup , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 7 , [ ] , 0 , 1 , 6 , 9 , 2 , 1 , 2 , 1 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaMarkup , sfaOneLineClose , sfaSingleLine ] )
    CheckNode ( 7 , [ ] , 0 , 2 , 6 , 9 , 1 , 0 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    {%endregion TEXT 2 -- [cfbtBeginEnd..cfbtNone], []}

    {%region TEXT 2}

    {%region TEXT 3}

    {%region TEXT 3 -- [cfbtBeginEnd..cfbtNone], []}
    PopPushBaseName ( 'Text 3 -- [cfbtBeginEnd..cfbtNone], [], 0' )
    SetLines ( TestTextFoldInfo3 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([]);

    CheckFoldInfoCounts ( '' , [ ] , 0 , [ 1 , 1 , 2 , 1 , 1 , 1 , 0 , 3 , 1 , 3 , 2 ] )

    // Line 0:   unit foo;                                                    # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ ] , 0 , 0 , 0 , 4 , 0 , 1 , 0 , 1 , cfbtUnit , cfbtUnit , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   interface                                                    # pasminlvl=1 endlvl=2
    CheckNode ( 1 , [ ] , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtUnitSection , cfbtUnitSection , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   type a=integer;                                              # pasminlvl=2 endlvl=2
    CheckNode ( 2 , [ ] , 0 , 0 , 0 , 4 , 2 , 3 , 2 , 3 , cfbtVarBlock , cfbtVarBlock , FOLDGROUP_PASCAL , [ sfaOpen , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 2 , [ ] , 0 , 1 , 15 , 15 , 3 , 2 , 3 , 2 , cfbtVarBlock , cfbtVarBlock , FOLDGROUP_PASCAL , [ sfaClose , sfaOneLineClose , sfaCloseForNextLine , sfaSingleLine ] )
    // Line 3:   var                                                          # pasminlvl=2 endlvl=3
    CheckNode ( 3 , [ ] , 0 , 0 , 0 , 3 , 2 , 3 , 2 , 3 , cfbtVarBlock , cfbtVarBlock , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 4:     b:integer                                                  # pasminlvl=2 endlvl=2
    CheckNode ( 4 , [ ] , 0 , 0 , 11 , 11 , 3 , 2 , 3 , 2 , cfbtVarBlock , cfbtVarBlock , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaCloseForNextLine , sfaMultiLine ] )
    // Line 5:   const                                                        # pasminlvl=2 endlvl=3
    CheckNode ( 5 , [ ] , 0 , 0 , 0 , 5 , 2 , 3 , 2 , 3 , cfbtVarBlock , cfbtVarBlock , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 6:     c = 1;                                                     # pasminlvl=3 endlvl=3
    // Line 7:     d = 2; {$ifdef a}                                          # pasminlvl=1 endlvl=1
    CheckNode ( 7 , [ ] , 0 , 0 , 10 , 16 , 0 , 1 , 0 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    CheckNode ( 7 , [ ] , 0 , 1 , 19 , 19 , 3 , 2 , 3 , 2 , cfbtVarBlock , cfbtVarBlock , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaCloseForNextLine , sfaMultiLine ] )
    CheckNode ( 7 , [ ] , 0 , 2 , 19 , 19 , 2 , 1 , 2 , 1 , cfbtUnitSection , cfbtUnitSection , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaCloseForNextLine , sfaMultiLine ] )
    // Line 8:   implementation                                               # pasminlvl=1 endlvl=2
    CheckNode ( 8 , [ ] , 0 , 0 , 0 , 14 , 1 , 2 , 1 , 2 , cfbtUnitSection , cfbtUnitSection , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 9:   //, unit-section                                             # pasminlvl=1 endlvl=1
    CheckNode ( 9 , [ ] , 0 , 0 , 0 , 2 , 2 , 3 , 2 , 3 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaOpen , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 9 , [ ] , 0 , 1 , 2 , 2 , 3 , 2 , 3 , 2 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaClose , sfaOneLineClose , sfaCloseForNextLine , sfaSingleLine ] )
    CheckNode ( 9 , [ ] , 0 , 2 , 2 , 2 , 2 , 1 , 2 , 1 , cfbtUnitSection , cfbtUnitSection , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaCloseForNextLine , sfaMultiLine ] )
    // Line 10:   end.                                                        # pasminlvl=0 endlvl=0
    CheckNode ( 10 , [ ] , 0 , 0 , 0 , 3 , 1 , 0 , 1 , 0 , cfbtUnit , cfbtUnit , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaMultiLine ] )
    CheckNode ( 10 , [ ] , 0 , 1 , 4 , 4 , 1 , 0 , 1 , 0 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaFoldFold , sfaLastLineClose , sfaMultiLine ] )
    {%endregion TEXT 3 -- [cfbtBeginEnd..cfbtNone], []}

    {%region TEXT 3}

    {%region TEXT 4}

    {%region TEXT 4 -- [cfbtBeginEnd..cfbtNone], []}
    PopPushBaseName ( 'Text 4(1) -- [cfbtBeginEnd..cfbtNone], [], 0' )
    SetLines ( TestTextFoldInfo4 ( 1 ) )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([]);

    CheckFoldInfoCounts ( '' , [ ] , 0 , [ 1 , 1 , 3 , 1 , 2 , 1 , 3 ] )

    // Line 0:   program p;                                                   # pasminlvl=0 endlvl=1
    CheckNode ( 0 , [ ] , 0 , 0 , 0 , 7 , 0 , 1 , 0 , 1 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   procedure a;                                                 # pasminlvl=1 endlvl=2
    CheckNode ( 1 , [ ] , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   begin {$ifdef} if a then begin                                             # pasminlvl=2 endlvl=4
    CheckNode ( 2 , [ ] , 0 , 0 , 0 , 5 , 2 , 3 , 2 , 3 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    CheckNode ( 2 , [ ] , 0 , 1 , 7 , 13 , 0 , 1 , 0 , 1 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    CheckNode ( 2 , [ ] , 0 , 2 , 25 , 30 , 3 , 4 , 3 , 4 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 3:     end; // 2                                                  # pasminlvl=3 endlvl=3
    CheckNode ( 3 , [ ] , 0 , 0 , 2 , 5 , 4 , 3 , 4 , 3 , cfbtBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 4:   end; // 1                                                    # pasminlvl=1 endlvl=1
    CheckNode ( 4 , [ ] , 0 , 0 , 0 , 3 , 3 , 2 , 3 , 2 , cfbtTopBeginEnd , cfbtBeginEnd , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    CheckNode ( 4 , [ ] , 0 , 1 , 0 , 3 , 2 , 1 , 2 , 1 , cfbtProcedure , cfbtProcedure , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaMultiLine ] )
    // Line 5:   {$endif}                                                     # pasminlvl=1 endlvl=1
    CheckNode ( 5 , [ ] , 0 , 0 , 1 , 7 , 1 , 0 , 1 , 0 , cfbtIfDef , cfbtIfDef , FOLDGROUP_IFDEF , [ sfaClose , sfaCloseFold , sfaMarkup , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 6:   //                                                           # pasminlvl=1 endlvl=0
    CheckNode ( 6 , [ ] , 0 , 0 , 0 , 2 , 1 , 2 , 1 , 2 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaOpen , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 6 , [ ] , 0 , 1 , 2 , 2 , 2 , 1 , 2 , 1 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaClose , sfaOneLineClose , sfaLastLineClose , sfaSingleLine ] )
    CheckNode ( 6 , [ ] , 0 , 2 , 2 , 2 , 1 , 0 , 1 , 0 , cfbtProgram , cfbtProgram , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaLastLineClose , sfaMultiLine ] )
    {%endregion TEXT 4 -- [cfbtBeginEnd..cfbtNone], []}

    {%region TEXT 4}

    {%region TEXT 5}

    {%region TEXT 5 -- [cfbtBeginEnd..cfbtNone], []}
    PopPushBaseName ( 'Text 5 -- [cfbtBeginEnd..cfbtNone], [], 0' )
    SetLines ( TestTextFoldInfo5 )
    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] - [ cfbtForDo , cfbtWhileDo , cfbtWithDo ] , [ ] )
    //DebugFoldInfo([]);

    CheckFoldInfoCounts ( '' , [ ] , 0 , [ 1 , 1 , 1 , 1 , 0 , 1 , 1 , 0 , 3 , 1 , 3 , 1 ] )

    // Line 0:   unit foo;
    CheckNode ( 0 , [ ] , 0 , 0 , 0 , 4 , 0 , 1 , 0 , 1 , cfbtUnit , cfbtUnit , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 1:   interface
    CheckNode ( 1 , [ ] , 0 , 0 , 0 , 9 , 1 , 2 , 1 , 2 , cfbtUnitSection , cfbtUnitSection , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 2:   type
    CheckNode ( 2 , [ ] , 0 , 0 , 0 , 4 , 2 , 3 , 2 , 3 , cfbtVarBlock , cfbtVarBlock , FOLDGROUP_PASCAL , [ sfaOpen , sfaFold , sfaFoldFold , sfaMultiLine , sfaOpenFold ] )
    // Line 3:   TFoo<T: class> = class(TBar<T>)
    CheckNode ( 3 , [ ] , 0 , 0 , 17 , 22 , 3 , 4 , 3 , 4 , cfbtClass , cfbtClass , FOLDGROUP_PASCAL , [ sfaOpen , sfaFold , sfaFoldFold , sfaMultiLine , sfaMarkup , sfaOpenFold ] )
    // Line 4:   class procedure Proc;
    CheckNode ( 4 , [ ] , 0 , - 1 , 0 , 0 , 4 , 4 , 4 , 4 , cfbtNone , cfbtNone , FOLDGROUP_PASCAL , [ sfaInvalid ] )
    // Line 5:   end.
    CheckNode ( 5 , [ ] , 0 , 0 , 0 , 3 , 4 , 3 , 4 , 3 , cfbtClass , cfbtClass , FOLDGROUP_PASCAL , [ sfaClose , sfaFold , sfaMultiLine , sfaMarkup , sfaCloseFold ] )
    CheckNode ( 6 , [ ] , 0 , 0 , 7 , 13 , 3 , 4 , 3 , 4 , cfbtRecord , cfbtRecord , FOLDGROUP_PASCAL , [ sfaOpen , sfaFold , sfaFoldFold , sfaMultiLine , sfaMarkup , sfaOpenFold ] )
    // Line 7:   class procedure Proc;
    CheckNode ( 7 , [ ] , 0 , - 1 , 0 , 0 , 4 , 4 , 4 , 4 , cfbtNone , cfbtNone , FOLDGROUP_PASCAL , [ sfaInvalid ] )
    // Line 8:   end.
    CheckNode ( 8 , [ ] , 0 , 0 , 0 , 3 , 4 , 3 , 4 , 3 , cfbtRecord , cfbtRecord , FOLDGROUP_PASCAL , [ sfaClose , sfaFold , sfaMultiLine , sfaMarkup , sfaCloseFold ] )
    CheckNode ( 8 , [ ] , 0 , 1 , 4 , 4 , 3 , 2 , 3 , 2 , cfbtVarBlock , cfbtVarBlock , FOLDGROUP_PASCAL , [ sfaClose , sfaFold , sfaMultiLine , sfaCloseForNextLine , sfaCloseFold ] )
    CheckNode ( 8 , [ ] , 0 , 2 , 4 , 4 , 2 , 1 , 2 , 1 , cfbtUnitSection , cfbtUnitSection , FOLDGROUP_PASCAL , [ sfaClose , sfaFold , sfaMultiLine , sfaCloseForNextLine , sfaCloseFold ] )
    // Line 9:   implementation
    CheckNode ( 9 , [ ] , 0 , 0 , 0 , 14 , 1 , 2 , 1 , 2 , cfbtUnitSection , cfbtUnitSection , FOLDGROUP_PASCAL , [ sfaOpen , sfaOpenFold , sfaFold , sfaFoldFold , sfaMultiLine ] )
    // Line 10:   //, unit-section
    CheckNode ( 10 , [ ] , 0 , 0 , 0 , 2 , 2 , 3 , 2 , 3 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaOpen , sfaOneLineOpen , sfaSingleLine ] )
    CheckNode ( 10 , [ ] , 0 , 1 , 2 , 2 , 3 , 2 , 3 , 2 , cfbtSlashComment , cfbtSlashComment , FOLDGROUP_PASCAL , [ sfaClose , sfaOneLineClose , sfaCloseForNextLine , sfaSingleLine ] )
    CheckNode ( 10 , [ ] , 0 , 2 , 2 , 2 , 2 , 1 , 2 , 1 , cfbtUnitSection , cfbtUnitSection , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaCloseForNextLine , sfaMultiLine ] )
    // Line 11:   end.
    CheckNode ( 11 , [ ] , 0 , 0 , 0 , 3 , 1 , 0 , 1 , 0 , cfbtUnit , cfbtUnit , FOLDGROUP_PASCAL , [ sfaClose , sfaCloseFold , sfaFold , sfaMultiLine ] )
    {%endregion TEXT 5 -- [cfbtBeginEnd..cfbtNone], []}

    {%region TEXT 5}

procedure TTestHighlighterPas . TestIsComment:

    function TestTextComment : TStringArray:
        SetLength ( Result , 46 )
        Result [ 0 ] := 'program Foo; {$mode objfpc}'
        Result [ 1 ] := '//Slash//Foo // Bar{x} {y} (*a'
        Result [ 2 ] := '//Slash//Foo // Bar{x} {y} (*a'

        Result [ 3 ] := '{Bor{Foo { Bar} X } // }'
        Result [ 4 ] := '{Bor'
        Result [ 5 ] := '{Foo'
        Result [ 6 ] := '{ Bar}'
        Result [ 7 ] := 'X } {Foo} { Foo }'
        Result [ 8 ] := '// }'

        Result [ 9 ] := '(*Ansi(*Foo (* Bar*) X *) // *)'
        Result [ 10 ] := '(*Bor'
        Result [ 11 ] := '(*Foo'
        Result [ 12 ] := '(* Bar*)'
        Result [ 13 ] := 'X *)'
        Result [ 14 ] := '// *)'

        Result [ 15 ] := ' //Slash//Foo // Bar{x} {y} (*a'
        Result [ 16 ] := ' //Slash//Foo // Bar{x} {y} (*a'

        Result [ 17 ] := ' {Bor{Foo { Bar} X } // }'
        Result [ 18 ] := ' {Bor'
        Result [ 19 ] := ' {Foo'
        Result [ 20 ] := ' { Bar}'
        Result [ 21 ] := ' X } {} //Bar Foo'
        Result [ 22 ] := ' // }'

        Result [ 23 ] := ' (*Ansi(*Foo (* Bar*) X *) // *)'
        Result [ 24 ] := ' (*Bor'
        Result [ 25 ] := ' (*Foo'
        Result [ 26 ] := ' (* Bar*)'
        Result [ 27 ] := ' X *)'
        Result [ 28 ] := ' // *)'

        Result [ 29 ] := 'procedure a; //Slash//Foo // Bar{x} {y} (*a'
        Result [ 30 ] := ' //Slash//Foo // Bar{x} {y} (*a'
        // not continued

        Result [ 31 ] := ' begin //Slash//Foo // Bar{x} {y} (*a'
        Result [ 32 ] := '//Slash//Foo // Bar{x} {y} (*a'
        // not continued

        Result [ 33 ] := '{} //Slash//Foo // Bar{x} {y} (*a'
        Result [ 34 ] := '{Foo} //Slash//Foo // Bar{x} {y} (*a'
        Result [ 35 ] := '(*Foo*) //Slash//Foo // Bar{x} {y} (*a'
        Result [ 36 ] := ' //Foo//'
        Result [ 37 ] := ' //'
        // nothing in the comment
        Result [ 38 ] := '//'
        Result [ 39 ] := ''
        // empty
        Result [ 40 ] := '//'
        Result [ 41 ] := ' '
        // spaces
        Result [ 42 ] := '//'

        Result [ 43 ] := ' {}{}(**)(**){x}{x}(*x*)(*x*)//Foo'
        Result [ 44 ] := ''
        Result [ 45 ] := ''

    const
        OPEN_END = 9999999
    procedure CheckComments ( ALineIdx : integer ; ACommentRanges : array of integer ; IsMultiLineSlashCont : Boolean = False ):
        procedure GetExpCommentBounds ( var i : integer ; out ExpStart , ExpEnd : integer ):
            if i >= Length ( ACommentRanges ) then:
                ExpStart := MaxInt
                ExpEnd := MaxInt
                inc ( i , 2 )
                exit
            ExpStart := ACommentRanges [ i ]
            ExpEnd := ACommentRanges [ i + 1 ]
            inc ( i , 2 )
        var
            i , TkStart , TkEnd , ExpStart , ExpEnd : Integer
        PasHighLighter . StartAtLineIndex ( ALineIdx )
        i := 0
        GetExpCommentBounds ( i , ExpStart , ExpEnd )
        while not PasHighLighter . GetEol do:
            TkStart := PasHighLighter . GetTokenPos
            TkEnd := TkStart + PasHighLighter . GetTokenLen

            if TkStart < ExpStart then:
                AssertFalse ( 'Not in comment: Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsComment )
                AssertFalse ( 'Not comment start(F): Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentStart ( False ) )
                AssertFalse ( 'Not comment start(T): Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentStart ( True ) )
                AssertFalse ( 'Not comment end: Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentEnd )
            else if TkStart = ExpStart then:
                ExpStart := - 1
                // got the start
                AssertTrue ( 'Is in comment: Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsComment )
                if ( i = 2 ) and IsMultiLineSlashCont then:
                    // first comment start, and multiline cont
                    AssertFalse ( 'NOT (is cont) comment start(F): Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentStart ( False ) )
                else:
                    AssertTrue ( 'Is comment start(F): Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentStart ( False ) )
                AssertTrue ( 'Is comment start(T): Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentStart ( True ) )
            else:
                // TkStart > ExpStart
                AssertTrue ( 'Missing begin of commend (idx = %d) pos = %d // got token at Pos %d To (end at) %d' , [ i - 2 , ExpStart , TkStart , TkEnd ] , ExpStart = - 1 )
                AssertTrue ( 'Is in comment: Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsComment )
                AssertFalse ( 'Not comment start(F): Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentStart ( False ) )
                AssertFalse ( 'Not comment start(T): Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentStart ( True ) )

            if TkEnd < ExpEnd then:
                AssertFalse ( 'Not comment end: Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentEnd )
            else if TkEnd = ExpEnd then:
                GetExpCommentBounds ( i , ExpStart , ExpEnd )
                // next bounds
                AssertTrue ( 'Is comment end: Token at %d to (end at) %d' , [ TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentEnd )
            else:
                AssertFalse ( 'Did not find comment end) at %d: Token at %d to (end at) %d' , [ ExpEnd , TkStart , TkEnd ] , PasHighLighter . GetTokenIsCommentStart ( True ) )

            PasHighLighter . Next

        AssertTrue ( 'finished...' , ( ExpStart = - 1 ) or ( ExpStart = MaxInt ) )
        AssertTrue ( 'Found tokens for all ranges (%d of %d)' , [ i , Length ( ACommentRanges ) ] , ( i > Length ( ACommentRanges ) ) or ( ExpEnd = OPEN_END ) )
        // line end is never a comment
        // not currently..., maybe todo
        AssertFalse ( 'Is in comment: after end' , PasHighLighter . GetTokenIsComment )

    procedure AddCustomTokens ( tk : array of string ):
        var
            i : Integer
        PasHighLighter . CustomTokenCount := Length ( tk )
        for i := 0 to Length ( tk ) - 1 do:
            PasHighLighter . CustomTokens [ i ] . Markup . Foreground := 999 + i
            PasHighLighter . CustomTokens [ i ] . MatchTokenKinds := [ tkComment ]
            PasHighLighter . CustomTokens [ i ] . Tokens . Add ( tk [ i ] )

    var
        i , j : Integer
    ReCreateEdit
    SynEdit . Options := SynEdit . Options - [ eoTrimTrailingSpaces ]

    SetLines ( TestTextComment )
    for i := 0 to 3 do:
        for j := 0 to 6 do:
            case i of:
                0:
                    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] )
                1:
                    EnableFolds ( [ ] )
                2:
                    EnableFolds ( [ cfbtSlashComment ] )
                3:
                    EnableFolds ( [ cfbtBorCommand ] )
            case j of:
                0:
                    AddCustomTokens ( [ ] )
                // clear
                1:
                    AddCustomTokens ( [ '//' , '{' , '}' , '(*' , '*)' ] )
                2:
                    AddCustomTokens ( [ 'Slash' , 'Bor' , 'Ansi' ] )
                3:
                    AddCustomTokens ( [ 'Slash' , 'Bor' , 'Ansi' ] )
                4:
                    AddCustomTokens ( [ 'Foo' , 'Bar' , 'y' , 'x' , 'a' ] )
                5:
                    AddCustomTokens ( [ 'Slash' , 'Bor' , 'Ansi' , 'Foo' , 'Bar' , 'y' , 'x' , 'a' ] )
                6:
                    AddCustomTokens ( [ 'Slash' , 'Bor' , 'Ansi' , 'Foo' , 'Bar' , 'y' , 'x' , 'a' , '//' , '{' , '}' , '(*' , '*)' ] )

            CheckComments ( 0 , [ ] )
            CheckComments ( 1 , [ 0 , 30 ] )
            // slash comment do end at line end // even if the next line is a continuation
            CheckComments ( 2 , [ 0 , 30 ] , True )

            CheckComments ( 3 , [ 0 , 24 ] )
            CheckComments ( 4 , [ 0 , OPEN_END ] )
            CheckComments ( 5 , [ - 1 , OPEN_END ] )
            CheckComments ( 6 , [ - 1 , OPEN_END ] )
            CheckComments ( 7 , [ - 1 , OPEN_END ] )
            CheckComments ( 8 , [ - 1 , 4 ] )

            CheckComments ( 9 , [ 0 , 31 ] )
            CheckComments ( 10 , [ 0 , OPEN_END ] )
            CheckComments ( 11 , [ - 1 , OPEN_END ] )
            CheckComments ( 12 , [ - 1 , OPEN_END ] )
            CheckComments ( 13 , [ - 1 , OPEN_END ] )
            CheckComments ( 14 , [ - 1 , 5 ] )

            CheckComments ( 15 , [ 2 , 32 ] )
            CheckComments ( 16 , [ 2 , 32 ] , True )

            CheckComments ( 17 , [ 2 , 26 ] )
            CheckComments ( 18 , [ 2 , OPEN_END ] )
            CheckComments ( 19 , [ - 1 , OPEN_END ] )
            CheckComments ( 20 , [ - 1 , OPEN_END ] )
            CheckComments ( 21 , [ - 1 , OPEN_END ] )
            CheckComments ( 22 , [ - 1 , 6 ] )

            CheckComments ( 23 , [ 2 , 33 ] )
            CheckComments ( 24 , [ 2 , OPEN_END ] )
            CheckComments ( 25 , [ - 1 , OPEN_END ] )
            CheckComments ( 26 , [ - 1 , OPEN_END ] )
            CheckComments ( 27 , [ - 1 , OPEN_END ] )
            CheckComments ( 28 , [ - 1 , 7 ] )

            CheckComments ( 29 , [ 13 , 43 ] )
            CheckComments ( 30 , [ 2 , 32 ] , FALSE )

            CheckComments ( 31 , [ 13 , 43 ] )
            CheckComments ( 32 , [ 0 , 30 ] , FALSE )

            CheckComments ( 33 , [ 0 , 2 , 4 , 34 ] )
            CheckComments ( 34 , [ 0 , 5 , 7 , 37 ] )
            CheckComments ( 35 , [ 0 , 7 , 9 , 39 ] )
            CheckComments ( 36 , [ 1 , 8 ] , True )
            CheckComments ( 37 , [ 1 , 3 ] , True )
            CheckComments ( 38 , [ 0 , 2 ] , True )
            CheckComments ( 39 , [ ] )
            // not continued // empty
            CheckComments ( 40 , [ 0 , 2 ] )
            CheckComments ( 41 , [ ] )
            // not continued // spaces only
            CheckComments ( 42 , [ 0 , 2 ] )

            CheckComments ( 43 , [ 1 , 3 , 3 , 5 , 5 , 9 , 9 , 13 , 13 , 16 , 16 , 19 , 19 , 24 , 24 , 29 , 29 , 34 ] )

initialization

RegisterTest ( TTestHighlighterPas )
end.
