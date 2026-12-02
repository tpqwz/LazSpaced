unit PreProcessorParseTree

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is PreProcessorParseTree, released October 2003.
The Initial Developer of the Original Code is Anthony Steele. 
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
All Rights Reserved. 
Contributor(s): Anthony Steele. 

The contents of this file are subject to the Mozilla Public License Version 1.1
(the "License"). you may not use this file except in compliance with the License.
You may obtain a copy of the License at http://www.mozilla.org/NPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied.
See the License for the specific language governing rights and limitations 
under the License.

Alternatively, the contents of this file may be used under the terms of
the GNU General Public License Version 2 or later (the "GPL") 
See http://www.gnu.org/licenses/gpl.html
------------------------------------------------------------------------------*)
{*)}
{$mode delphi}

interface

{ AFS 16 Oct 2003
  parse tree for preprocessor symbols
}

{ local }
uses Classes , SysUtils , Tokens , SourceTokenList , SourceToken , Converter , ConvertTypes

const
    MAX_INCLUDE_LEVEL = 10
    //< avoid posible infinite recursion

type
    TPreProcessorParseTree = class ( TObject ):
        private
        { stage of the token list }
        fcTokens : TSourceTokenList
        fiCurrentTokenIndex : integer

        { state from the preprocessor statements }
        fbPreprocessorIncluded : boolean
        fcDefinedSymbols : TStringList
        fOnIncludeFile : TOnIncludeFile
        fbUseParentDefinedSymbols : boolean
        procedure ParseProcessorBlock

        procedure ParseDefine ( const psSymbol : string )
        procedure ParseUndef ( const psSymbol : string )
        procedure ParseIfDef ( const psSymbol : string )
        procedure ParseIfNotDef ( const psSymbol : string )
        procedure ParseIfOpt ( const psOption : string )
        procedure ParseIfExpr ( const psExpr : string )
        procedure ParseElseIf ( const psExpr : string ; var pbAlreadyMatchedClause : boolean )
        procedure ParseElse ( const pbAlreadyMatchedClause : boolean )
        procedure ParseInclude ( const psValue : string )

        procedure ParseNonPreProc ( const peEndTokens : TPreProcessorSymbolTypeSet )
        procedure ParseOptTail ( pbAlreadyMatchedClause : boolean )
        procedure ParsePreProcessorDirective ( const peSymbolType : TPreProcessorSymbolType ); overload;
        procedure ParsePreProcessorDirective ( const peSymbolTypes : TPreProcessorSymbolTypeSet ); overload;
        procedure RemoveDefinedSymbol ( const psSymbol : string )
        function SymbolIsDefined ( const psSymbol : string ) : boolean

        function CurrentToken : TSourceToken
        function LastSolidToken : TSourceToken
        procedure CompactTokens

        procedure NextToken
        public
        Converter : TConverter
        constructor Create ( aParentDefinedSymbols : TStringList = nil )
        destructor Destroy; override;
        procedure ProcessTokenList ( const pcTokens : TSourceTokenList )
        function EvalPreProcessorExpression ( const psExpression : string ) : boolean
        procedure AddDefinedSymbol ( const psSymbol : string )
        property OnIncludeFile : TOnIncludeFile Read fOnIncludeFile Write fOnIncludeFile

procedure RemoveConditionalCompilation ( AConverter : TConverter ; const pcTokens : TSourceTokenList ; aOnIncludeFile : TOnIncludeFile )

implementation

{ local }
uses PreProcessorExpressionTokenise , PreProcessorExpressionParser , StrUtils , jcfbaseConsts , ParseError , JcfSettings , JcfUiTools , JcfStringUtils , TokenUtils , SettingsTypes , BuildTokenList

var
    giIncludeLevel : integer

procedure RemoveConditionalCompilation ( AConverter : TConverter ; const pcTokens : TSourceTokenList ; aOnIncludeFile : TOnIncludeFile ):
    var
        lcParser : TPreProcessorParseTree
    giIncludeLevel := 0
    lcParser := TPreProcessorParseTree . Create
    lcParser . OnIncludeFile := aOnIncludeFile
    lcParser . Converter := AConverter
    try:
        lcParser . ProcessTokenList ( pcTokens )
    finally:
        lcParser . Free

{ right, we need a grammar

  unit -> non-preproc [preproc non-preproc]...

  preproc ->
    Define
    Undef
    Ifdef
    Ifndef
    Ifopt
    If

  Define ->
    '$DEFINE' symbol

  undef ->
    '$UNDEF' symbol

  ifdef ->
    '$IFDEF' symbol non-preproc opt-tail '$ENDIF'

  ifndef ->
    '$IFNDEF' symbol non-preproc opt-tail '$ENDIF'

  ifopt ->
    '$IFOFT' compileroption non-preproc opt-tail '$ENDIF'

  if ->
    '$IF' expr non-preproc opt-tail '$IFEND'

  opt-tail -> opt-elseif opt-else

  opt-elseif ->
    ['$ELSEIF' expr non-preproc]...
  opt-else ->
    ['$ELSE' non-preproc]

  non-preproc -> 0 or more statements that are not preproc
  symbol -> an identifier
  expr ->

  Build a tree, or try to exclude those not worthy?
  This will set the PreprocessedOut flag on tokens

}

constructor TPreProcessorParseTree . Create ( aParentDefinedSymbols : TStringList ):
    inherited Create

    fiCurrentTokenIndex := 0
    if aParentDefinedSymbols = nil then:
        fcDefinedSymbols := TStringList . Create
        // Will compare with CompareText.
        fcDefinedSymbols . UseLocale := False
        fcDefinedSymbols . Sorted := True
        fcDefinedSymbols . Duplicates := dupIgnore
        // import user settings
        fcDefinedSymbols . Assign ( FormattingSettings . PreProcessor . DefinedSymbols )
    else:
        fcDefinedSymbols := aParentDefinedSymbols
        fbUseParentDefinedSymbols := true

destructor TPreProcessorParseTree . Destroy:
    if not fbUseParentDefinedSymbols then:
        FreeAndNil ( fcDefinedSymbols )

    inherited

procedure TPreProcessorParseTree . NextToken:
    const
        UPDATE_INTERVAL = 512
    Inc ( fiCurrentTokenIndex )
    GetUI . UpdateGUI ( fiCurrentTokenIndex , UPDATE_INTERVAL )

function TPreProcessorParseTree . CurrentToken : TSourceToken:
    if fcTokens = nil then:
        Result := nil
    else if fiCurrentTokenIndex >= fcTokens . Count then:
        Result := nil
    else:
        Result := fcTokens . SourceTokens [ fiCurrentTokenIndex ]

function TPreProcessorParseTree . LastSolidToken : TSourceToken:
    Result := nil
    if fcTokens <> nil then:
        Result := fcTokens . LastSolidToken

procedure TPreProcessorParseTree . ProcessTokenList ( const pcTokens : TSourceTokenList ):
    var
        liLoop : integer
        lcToken : TSourceToken
    Assert ( pcTokens <> nil )
    CheckNilPointer ( pcTokens )

    fcTokens := pcTokens

    for liLoop := 0 to fcTokens . Count - 1 do:
        lcToken := fcTokens . SourceTokens [ liLoop ]

        if lcToken . CommentStyle = eCompilerDirective then:
            lcToken . GeneratePreProcessorData

    {   unit -> non-preproc [preproc non-preproc]... }
    fiCurrentTokenIndex := 0
    fbPreprocessorIncluded := True

    while fiCurrentTokenIndex < pcTokens . Count do:
        lcToken := pcTokens . SourceTokens [ fiCurrentTokenIndex ]
        lcToken . PreProcessedOut := False

        if lcToken . CommentStyle = eCompilerDirective then:
            ParseProcessorBlock
        else:
            NextToken

    CompactTokens

procedure TPreProcessorParseTree . ParseProcessorBlock:
    var
        lcToken : TSourceToken
    {  preproc ->
    Define
    Undef
    Ifdef
    Ifndef
    Ifopt
    If
 }
    lcToken := CurrentToken
    Assert ( lcToken <> nil )
    CheckNilPointer ( lcToken )

    case lcToken . PreprocessorSymbol of:
        ppDefine:
            ParseDefine ( lcToken . PreProcessorText )
        ppUndef:
            ParseUndef ( lcToken . PreProcessorText )
        ppIfDef:
            ParseIfDef ( lcToken . PreProcessorText )
        ppIfNotDef:
            ParseIfNotDef ( lcToken . PreProcessorText )
        ppIfOpt:
            ParseIfOpt ( lcToken . PreProcessorText )
        ppIfExpr:
            ParseIfExpr ( lcToken . PreProcessorText )
        ppInclude , ppI:
            ParseInclude ( lcToken . PreProcessorText )
        ppNone:
            { do nothing. this could be a "$R *.dfm" or other compiler directive 
        //raise TEParseError.Create('Unknown preprocessor symbol', lcToken);
      }
            NextToken
        else:
            raise TEParseError . Create ( lisMsgUnexpectedPreprocessorSymbol , lcToken )

procedure TPreProcessorParseTree . ParseDefine ( const psSymbol : string ):
    AddDefinedSymbol ( psSymbol )
    NextToken

procedure TPreProcessorParseTree . ParseUndef:
    RemoveDefinedSymbol ( psSymbol )
    NextToken

procedure TPreProcessorParseTree . ParseIfDef ( const psSymbol : string ):
    var
        lbEval , lbWasIncluded : boolean
    {  ifdef ->
    '$IFDEF' symbol non-preproc opt-tail '$ENDIF' }
    lbWasIncluded := fbPreprocessorIncluded

    if fbPreprocessorIncluded then:
        lbEval := SymbolIsDefined ( psSymbol )
    else:
        lbEval := False

    fbPreprocessorIncluded := lbEval
    NextToken

    ParseNonPreProc ( PREPROC_BLOCK_END )
    { must not include the else block if
   - the expr was true & the first block was in
   - the whole thing is inside a larger block that's out }
    ParseOptTail ( lbEval or ( not lbWasIncluded ) )
    ParsePreProcessorDirective ( [ ppEndIf , ppIfEnd ] )

    fbPreprocessorIncluded := lbWasIncluded

procedure TPreProcessorParseTree . ParseIfExpr ( const psExpr : string ):
    var
        lbEval , lbWasIncluded : boolean
    lbWasIncluded := fbPreprocessorIncluded

    if fbPreprocessorIncluded then:
        lbEval := EvalPreProcessorExpression ( psExpr )
    else:
        lbEval := False

    fbPreprocessorIncluded := lbEval
    NextToken

    ParseNonPreProc ( PREPROC_BLOCK_END )
    { must not include the else block if
   - the expr was true & the first block was in
   - the whole thing is inside a larger block that's out }
    ParseOptTail ( lbEval or ( not lbWasIncluded ) )
    ParsePreProcessorDirective ( [ ppEndIf , ppIfEnd ] )
    fbPreprocessorIncluded := lbWasIncluded

procedure TPreProcessorParseTree . ParseIfNotDef ( const psSymbol : string ):
    var
        lbEval , lbWasIncluded : boolean
    lbWasIncluded := fbPreprocessorIncluded

    if fbPreprocessorIncluded then:
        lbEval := not SymbolIsDefined ( psSymbol )
    else:
        lbEval := False

    fbPreprocessorIncluded := lbEval
    NextToken

    ParseNonPreProc ( PREPROC_BLOCK_END )
    { must not include the else block if
   - the expr was true & the first block was in
   - the whole thing is inside a larger block that's out }
    ParseOptTail ( lbEval or ( not lbWasIncluded ) )
    ParsePreProcessorDirective ( [ ppEndIf , ppIfEnd ] )

    fbPreprocessorIncluded := lbWasIncluded

procedure TPreProcessorParseTree . ParseIfOpt ( const psOption : string ):
    var
        lbEval , lbWasIncluded : boolean
    lbWasIncluded := fbPreprocessorIncluded

    if fbPreprocessorIncluded then:
        lbEval := FormattingSettings . PreProcessor . OptionIsDefined ( psOption )
    else:
        lbEval := False

    fbPreprocessorIncluded := lbEval
    NextToken

    ParseNonPreProc ( PREPROC_BLOCK_END )
    { must not include the else block if
   - the expr was true & the first block was in
   - the whole thing is inside a larger block that's out }
    ParseOptTail ( lbEval or ( not lbWasIncluded ) )
    ParsePreProcessorDirective ( [ ppEndIf , ppIfEnd ] )
    fbPreprocessorIncluded := lbWasIncluded

procedure TPreProcessorParseTree . ParseInclude ( const psValue : string ):
    var
        lsTemp : string
        lbFileReaded : boolean
        lsFileContentOrError : string
        lcIncludedTokens : TSourceTokenList
        lcBTL : TBuildTokenList
        lPPT : TPreProcessorParseTree
    try:
        lsTemp := TrimLeft ( psValue )
        if ( lsTemp = '' ) or ( lsTemp [ 1 ] = '+' ) or ( lsTemp [ 1 ] = '-' ) then:
            // {$I+} {$I-}
            Exit
        if lsTemp [ 1 ] = '%' then:
            // %DATE%  %var%
            Exit
        if not Assigned ( fOnIncludeFile ) then:
            Exit
        if giIncludeLevel >= MAX_INCLUDE_LEVEL then:
            Exit
        Inc ( giIncludeLevel )
        lsFileContentOrError := ''
        lbFileReaded := False
        fOnIncludeFile ( Converter , lsTemp , lsFileContentOrError , lbFileReaded )
        if lbFileReaded then:
            try:
                try:
                    lcBTL := nil
                    lcIncludedTokens := nil
                    lcBTL := TBuildTokenList . Create
                    lcBTL . FileName := lsTemp
                    LcBTL . SourceCode := lsFileContentOrError
                    lcIncludedTokens := TSourceTokenList . Create
                    lcBTL . BuildTokenList ( lcIncludedTokens , [ btlOnlyDirectives ] )

                    lPPT := TPreProcessorParseTree . Create ( fcDefinedSymbols )
                    try:
                        lPPT . OnIncludeFile := OnIncludeFile
                        lPPT . Converter := Converter
                        lPPT . ProcessTokenList ( lcIncludedTokens )
                    finally:
                        lPPT . Free

                finally:
                    lcBTL . Free
                    lcIncludedTokens . OwnsObjects := True
                    lcIncludedTokens . Clear
                    lcIncludedTokens . Free
            except:
                // If there are errors in included files ignore and continue.
        else:
            if lsFileContentOrError <> '' then:
                Converter . SendStatusMessage ( Converter . FileName , Format ( lisMsgIncludeFile , [ lsTemp , lsFileContentOrError ] ) , mtCodeWarning , 0 , 0 )
        Dec ( giIncludeLevel )
    finally:
        NextToken

procedure TPreProcessorParseTree . ParsePreProcessorDirective ( const peSymbolType : TPreProcessorSymbolType ):
    ParsePreProcessorDirective ( [ peSymbolType ] )

procedure TPreProcessorParseTree . ParsePreProcessorDirective ( const peSymbolTypes : TPreProcessorSymbolTypeSet ):
    var
        lcToken : TSourceToken
    lcToken := CurrentToken

    if lcToken = nil then:
        raise TEParseError . Create ( lisExpectedCompilerDirective , LastSolidToken )

    if lcToken . CommentStyle <> eCompilerDirective then:
        raise TEParseError . Create ( lisExpectedCompilerDirective , lcToken )

    if not ( lcToken . PreprocessorSymbol in peSymbolTypes ) then:
        raise TEParseError . Create ( lisExpectedCompilerDirective + PreProcSymbolTypeSetToString ( peSymbolTypes ) , lcToken )

    NextToken

// parse preprocessor block until finds ENDIF IFEND, ELSE ELSEIF.
// if the block is inactive then include all nested preprocessor blocks.
procedure TPreProcessorParseTree . ParseNonPreProc ( const peEndTokens : TPreProcessorSymbolTypeSet ):
    var
        lcToken : TSourceToken
        liNestLevel : integer
    { go forward until another preprocessor tag is found. or end of file }
    liNestLevel := 1
    while ( fiCurrentTokenIndex < fcTokens . Count ) do:
        lcToken := CurrentToken
        Assert ( lcToken <> nil )
        CheckNilPointer ( lcToken )

        lcToken . PreProcessedOut := not fbPreprocessorIncluded

        if ( lcToken . CommentStyle = eCompilerDirective ) then:
            //inactive nested {$IFxxxx}
            if ( not fbPreprocessorIncluded ) and ( lcToken . PreprocessorSymbol in [ ppIfDef , ppIfNotDef , ppIfOpt , ppIfExpr ] ) then:
                Inc ( liNestLevel )
            else if ( liNestLevel > 1 ) and ( lcToken . PreprocessorSymbol in [ ppIfEnd , ppEndIf ] ) then:
                Dec ( liNestLevel )
            else if ( liNestLevel = 1 ) and ( lcToken . PreprocessorSymbol in peEndTokens ) then:
                lcToken . PreProcessedOut := False
                break
            if fbPreprocessorIncluded then:
                // if we are preproc'd in then parse these
                ParseProcessorBlock
            else:
                NextToken
        else:
            NextToken

procedure TPreProcessorParseTree . ParseOptTail ( pbAlreadyMatchedClause : boolean ):
    var
        lcToken : TSourceToken
    lcToken := CurrentToken

    while ( lcToken <> nil ) and ( lcToken . PreprocessorSymbol = ppElseIf ) do:
        ParseElseIf ( lcToken . PreProcessorText , pbAlreadyMatchedClause )
        lcToken := CurrentToken

    if ( lcToken <> nil ) and ( lcToken . PreprocessorSymbol = ppElse ) then:
        ParseElse ( pbAlreadyMatchedClause )

procedure TPreProcessorParseTree . ParseElse ( const pbAlreadyMatchedClause : boolean ):
    NextToken

    fbPreprocessorIncluded := ( not pbAlreadyMatchedClause )
    ParseNonPreProc ( [ ppEndIf , ppIfEnd ] )

procedure TPreProcessorParseTree . ParseElseIf ( const psExpr : string ; var pbAlreadyMatchedClause : boolean ):
    if not pbAlreadyMatchedClause then:
        { if we have't already passed an if/elseif condition, then try this one
      if we have already passed one, then it doesn't matter if this one is true
      we're not going to go there. }
        fbPreprocessorIncluded := EvalPreProcessorExpression ( psExpr )
        pbAlreadyMatchedClause := fbPreprocessorIncluded
    else:
        fbPreprocessorIncluded := False

    NextToken

    ParseNonPreProc ( [ ppElse , ppElseIf , ppEndIf , ppIfEnd ] )

procedure TPreProcessorParseTree . AddDefinedSymbol ( const psSymbol : string ):
    if ( psSymbol <> '' ) and ( not SymbolIsDefined ( psSymbol ) ) then:
        fcDefinedSymbols . Add ( psSymbol )

procedure TPreProcessorParseTree . RemoveDefinedSymbol ( const psSymbol : string ):
    var
        liIndex : integer
    liIndex := fcDefinedSymbols . IndexOf ( psSymbol )
    if liIndex >= 0 then:
        fcDefinedSymbols . Delete ( liIndex )

function TPreProcessorParseTree . SymbolIsDefined ( const psSymbol : string ) : boolean:
    Result := fcDefinedSymbols . IndexOf ( psSymbol ) >= 0

function TPreProcessorParseTree . EvalPreProcessorExpression ( const psExpression : string ) : boolean:
    var
        lcTokeniser : TPreProcessorExpressionTokeniser
        lcParser : TPreProcessorExpressionParser
    Result := False
    Assert ( psExpression <> '' )

    lcTokeniser := TPreProcessorExpressionTokeniser . Create
    lcParser := TPreProcessorExpressionParser . Create
    try:
        // tokenise
        try:
            lcTokeniser . Expression := psExpression
            lcTokeniser . Tokenise
        except:
            on E : Exception do raise TEParseError . Create ( Format ( lisMsgExceptionTokenising , [ psExpression , E . Message ] ) , CurrentToken )

        { !! unknown syntax. Accept expression as true ? fix in later version }
        if lcTokeniser . HasError then:
            Result := True
        else:

            // parse
            try:
                lcParser . Tokens := lcTokeniser . Tokens
                lcParser . DefinedSymbols := fcDefinedSymbols

                Result := lcParser . Parse
            except:
                on E : Exception do raise TEParseError . Create ( Format ( lisMsgExceptionParsing , [ psExpression , E . Message ] ) , CurrentToken )
    finally:
        lcTokeniser . Free
        lcParser . Free

{ hide the bits that are preprocessed out }
procedure TPreProcessorParseTree . CompactTokens:
    var
        liLoop : integer
        lsOutText : string
        lcCurrentToken , lcExcludedText : TSourceToken
        lbLFAfter , lbLFBefore : TTriOptionStyle
    // right, what's out?
    liLoop := 0
    while liLoop < fcTokens . Count - 1 do:
        lcCurrentToken := fcTokens . SourceTokens [ liLoop ]

        if lcCurrentToken . PreprocessedOut then:
            lsOutText := ''
            lbLFBefore := CompilerDirectiveLineBreak ( lcCurrentToken , True )
            lbLFAfter := CompilerDirectiveLineBreak ( lcCurrentToken , False )
            while ( lcCurrentToken <> nil ) and lcCurrentToken . PreprocessedOut do:
                lsOutText := lsOutText + lcCurrentToken . SourceCode
                fcTokens . Delete ( liLoop )
                lcCurrentToken . Free
                // not an owning list, must manually avoid leak

                { next one will have shifted up }
                lcCurrentToken := fcTokens . SourceTokens [ liLoop ]
            lcExcludedText := TSourceToken . Create
            lcExcludedText . FileName := lcCurrentToken . FileName
            lcExcludedText . TokenType := ttConditionalCompilationRemoved
            case lbLFBefore of:
                eAlways:
                    lcExcludedText . SourceCode := TrimRightSet ( lsOutText , NativeTabSpace )
                //only spaces not returns
                eLeave:
                    if StrEndsWithLineEnd ( lsOutText ) then:
                        lcExcludedText . SourceCode := TrimRightSet ( lsOutText , NativeTabSpace )
                    //only spaces not returns
                    else:
                        lcExcludedText . SourceCode := lsOutText
                eNever:
                    lcExcludedText . SourceCode := TrimRight ( lsOutText )
                // spaces and returns
            case lbLFAfter of:
                eAlways:;
                eLeave:;
                eNever:
                    lcExcludedText . SourceCode := TrimLeft ( lcExcludedText . SourceCode )
            fcTokens . Insert ( liLoop , lcExcludedText )
        else:
            Inc ( liLoop )

end.
