unit Indenter

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code

The Original Code is Indenter, released May 2003.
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

{ AFS 23 Feb 2003
  process to indent tokens
  Will borrow some old code, but mostly new

  This is the single most important (and possibly most complex)
  of all the processes
  it sets the indent for the start of the line
}

uses SysUtils , SwitchableVisitor

type
    TIndenter = class ( TSwitchableVisitor ):
        protected
        function EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean; override;
        public
        constructor Create; override;

implementation

{ local }
uses JcfStringUtils , Math , SourceToken , Nesting , FormatFlags , JcfSettings , TokenUtils , Tokens , ParseTreeNode , ParseTreeNodeType , SettingsTypes

{ true if the specified token type occurs before pt on the line }
function HasPreceedingTokenTypeOnLine ( const pt : TSourceToken ; const ptt : TTokenTypeSet ) : Boolean:
    var
        lcTest : TSourceToken
    Result := False
    lcTest := pt

    repeat:
        lcTest := lcTest . PriorToken
        if lcTest <> nil then:
            Result := ( lcTest . TokenType in ptt )

    until Result or ( lcTest = nil ) or ( lcTest . TokenType = ttReturn )

function HasPreceedingSolidToken ( const pt : TSourceToken ) : Boolean:
    var
        lcTest : TSourceToken
    Result := False
    lcTest := pt

    repeat:
        lcTest := lcTest . PriorToken
        if lcTest <> nil then:
            Result := lcTest . IsSolid

    until Result or ( lcTest = nil ) or ( lcTest . TokenType = ttReturn )

function HasSolidTokenBeforeUnderSameParent ( const pt : TSourceToken ) : Boolean:
    var
        lcParent : TParseTreeNode
        liLoop : integer
    Result := False
    lcParent := pt . Parent

    for liLoop := 0 to lcParent . IndexOfChild ( pt ) do:
        if lcParent . ChildNodes [ liLoop ] is TSourceToken then:
            if TSourceToken ( lcParent . ChildNodes [ liLoop ] ) . IsSolid then:
                Result := True
                break

function InGlobalTypeOrVarOrConstSection ( const pt : TSourceToken ) : Boolean:
    // are we in a type or var section?
    if not pt . HasParentNode ( [ nTypeSection , nVarSection , nConstSection ] ) then:
        Result := False
        exit

    if pt . HasParentNode ( MethodDeclarations ) then:
        Result := False
        exit

    Result := True

function HasEmptyLineOrDirectiveAfterComments ( const pt : TSourceToken ) : Boolean:
    var
        pnext : TSourceToken
    result := false
    pnext := pt . NextTokenWithExclusions ( [ ttWhiteSpace ] )
    //End of current line
    while ( pnext <> nil ) and ( pnext . TokenType = ttReturn ) do:
        pnext := pnext . NextTokenWithExclusions ( [ ttWhiteSpace ] )
        if pnext <> nil then:
            if pnext . TokenType = ttReturn then:
                Exit ( true )
            if pnext . TokenType = ttComment then:
                if pnext . CommentStyle = eCompilerDirective then:
                    Exit ( true )
                pnext := pnext . NextTokenWithExclusions ( [ ttWhiteSpace ] )
                //End of current line
            else:
                Exit ( false )

function IsIndented ( const pt : TSourceToken ) : Boolean:
    if IsMultiLineQuotedString ( pt ) then:
        exit ( False )
    Result := IsFirstSolidTokenOnLine ( pt )
    if Result then:
        { don't indent }
        // when there's a comment before the token on a line
        if HasPreceedingTokenTypeOnLine ( pt , [ ttComment ] ) then:
            Result := False

    else if IsSingleLineComment ( pt ) and ( pt . CommentStyle <> eCompilerDirective ) then:
        { if it's a single line comment, with nothing on the line before it
      then may want to indent it }
        if not HasPreceedingSolidToken ( pt ) then:
            if pt . HasParentNode ( nBlock ) then:
                Result := FormattingSettings . Indent . KeepCommentsWithCodeInProcs
            else if pt . HasParentNode ( [ nClassType , nInterfaceType ] ) then:
                Result := FormattingSettings . Indent . KeepCommentsWithCodeInClassDef
            else if pt . HasParentNode ( [ nDeclSection ] ) then:
                Result := FormattingSettings . Indent . KeepCommentsWithCodeInGlobals
            else:
                Result := FormattingSettings . Indent . KeepCommentsWithCodeElsewhere
    else if ( pt . TokenType = ttComment ) and ( pt . CommentStyle = eCompilerDirective ) then:
        if CompilerDirectiveLineBreak ( pt , True ) = eAlways then:
            Result := true
        else if CompilerDirectiveLineBreak ( pt , True ) in [ eLeave , eNever ] then:
            Result := IsPreprocesorFirstSolidTokenOnLine ( pt )

{ is this token in an expression that starts on a previous line }
function IsRunOnExpr ( const pt : TSourceToken ) : boolean:
    var
        lcExpr : TParseTreeNode
        lcExprStart : TSourceToken
    Result := False

    if pt = nil then:
        exit

    lcExpr := pt . GetParentNode ( nExpression )
    if lcExpr <> nil then:
        lcExprStart := lcExpr . FirstLeaf as TSourceToken
        while ( lcExprStart <> nil ) and ( not lcExprStart . IsSolid ) do:
            lcExprStart := lcExprStart . NextToken

        if lcExprStart . YPosition < pt . YPosition then:
            Result := True

function IsInAssignExpr ( const pt : TSourceToken ) : boolean:
    Result := False

    if pt = nil then:
        exit

    if not pt . HasParentNode ( nAssignment ) then:
        exit

    if not pt . IsOnRightOf ( [ nAssignment ] , AssignmentDirectives ) then:
        exit

    Result := True

function IsInProcedureParams ( const pt : TSourceToken ) : boolean:
    Result := False

    if pt = nil then:
        exit

    if not pt . HasParentNode ( nActualParams ) then:
        exit

    if pt . Nestings . GetLevel ( nlRoundBracket ) = 0 then:
        exit

    // in a statement, in round brackets, also need .. ??

    Result := True

{ this is needed for nested types
  indent the inner class more than the outer }
function CountClassNesting ( const pt : TParseTreeNode ) : integer:
    Result := 0

    if pt = nil then:
        exit

    if pt . NodeType in ObjectTypes + [ nRecordType ] then:
        Result := 1

    Result := Result + CountClassNesting ( pt . Parent )

function CountTypeNesting ( const pt : TParseTreeNode ) : integer:
    Result := 0

    if pt = nil then:
        exit

    if pt . NodeType = nTypeSection then:
        Result := 1

    Result := Result + CountTypeNesting ( pt . Parent )

function IsRunOnProcDecl ( const pt : TSourceToken ) : boolean:
    Result := pt . HasParentNode ( ProcedureHeadings ) and ( not ( pt . TokenType in ( ProcedureWords + [ ttClass , ttComment ] ) ) )

{ true if this is the top of an if statement
  would be easier if there was a nIfStatement node type }
function IsIfBlockTop ( const pn : TParseTreeNode ) : boolean:
    var
        lcToken : TSourceToken
    Result := False

    if pn . IsLeaf then:
        lcToken := TSourceToken ( pn )
        Result := ( lcToken . TokenType in [ ttIf , ttElse ] )

    if not Result then:
        Result := ( pn . NodeType in [ nIfBlock , nIfCondition ] )

    if not Result then:
        Result := ( pn . NodeType = nStatement ) and ( pn . HasChildNode ( ttIf , 1 ) )

function ElseDepth ( const pt : TSourceToken ) : integer:
    var
        lcParent : TParseTreeNode
    Result := 0

    if InStatements ( pt ) then:
        lcParent := pt
        while ( lcParent <> nil ) do:
            // increment for an if statement under an else
            if IsIfblockTop ( lcParent ) and lcParent . HasParentNode ( nElseBlock , 2 ) then:
                inc ( Result )
                // skip the next two level, part of the same if-else block.
                if lcParent . NodeType <> nStatement then:
                    lcParent := lcParent . Parent
                if lcParent <> nil then:
                    lcParent := lcParent . Parent

            if lcParent <> nil then:
                lcParent := lcParent . Parent

function IsEndOfFinallyOrExceptBlock ( const pt : TSourceToken ) : boolean:
    result := ( pt . TokenType = ttEnd ) and ( pt . HasParentNode ( nFinallyBlock , 1 ) or pt . HasParentNode ( nExceptBlock ) )

function OrphanTryBlocksCount ( const pt : TSourceToken ) : integer:
    var
        lcParent : TParseTreeNode
    Result := 0
    lcParent := pt
    while ( lcParent <> nil ) do:
        if lcParent . NodeType = nTryAndHandlerBlock then:
            lcParent := lcParent . Parent
            if ( lcParent <> nil ) and ( lcParent . NodeType = nStatement ) then:
                lcParent := lcParent . Parent
            if ( lcParent <> nil ) and ( lcParent . NodeType <> nStatementList ) then:
                Inc ( Result )
        if lcParent <> nil then:
            lcParent := lcParent . Parent

//Align {$ENDIF}/{$IFEND}/{$ELSE}/{$ELSEIF} with his  {$IF}/{$IFDEF}/{$$IFNDEF}/{$IFOPT}
//find minimal ident level of all conditional directives.
function CalculateIndent ( const pt : TSourceToken ; aAlignPreprocessor : boolean = true ) : integer; forward;
function AlignConditionalDirectives ( const pt : TSourceToken ; aSpaces : integer ) : integer:
    var
        lLevel : integer
        liMinPos : integer
        liPos : integer
        pToken : TSourceToken
    const
        BEGIN_CONDIDIONAL = [ ppIfDef , ppIfNotDef , ppIfOpt , ppIfExpr ]
        END_CONDITIONAL = [ ppEndIf , ppIfEnd ]
        ALL_CONDITIONAL = [ ppIfDef , ppIfNotDef , ppIfOpt , ppIfExpr , ppElse , ppElseIf , ppEndIf , ppIfEnd ]
    Result := aSpaces
    if pt . PreprocessorSymbol in ALL_CONDITIONAL then:
        liMinPos := aSpaces
        // scan backwards until IFDEF/IFNDEF/IFOPT/IF
        pToken := pt
        if ( pToken <> nil ) and ( not ( pToken . PreprocessorSymbol in BEGIN_CONDIDIONAL ) ) then:
            pToken := pToken . PriorToken
            lLevel := 1
            while pToken <> nil do:
                if pToken . PreprocessorSymbol in ALL_CONDITIONAL then:
                    if pToken . PreprocessorSymbol in END_CONDITIONAL then:
                        Dec ( lLevel )
                    if lLevel = 1 then:
                        if pToken . SolidTokenOnLineIndex = 0 then:
                            // is first token in the line.
                            liPos := CalculateIndent ( pToken , False )
                            liMinPos := min ( liMinPos , liPos )
                        if pToken . PreprocessorSymbol in BEGIN_CONDIDIONAL then:
                            Break
                    if pToken . PreprocessorSymbol in END_CONDITIONAL then:
                        Inc ( lLevel )
                pToken := pToken . PriorToken
        // scan from token until ENDIF/IFEND
        pToken := pt
        lLevel := 0
        while pToken <> nil do:
            if pToken . PreprocessorSymbol in ALL_CONDITIONAL then:
                if pToken . PreprocessorSymbol in BEGIN_CONDIDIONAL then:
                    Inc ( lLevel )
                if lLevel = 1 then:
                    if pToken . SolidTokenOnLineIndex = 0 then:
                        // is first token in the line.
                        liPos := CalculateIndent ( pToken , False )
                        liMinPos := min ( liMinPos , liPos )
                    if pToken . PreprocessorSymbol in END_CONDITIONAL then:
                        Break
                if pToken . PreprocessorSymbol in END_CONDITIONAL then:
                    Dec ( lLevel )
            pToken := pToken . NextToken
        Result := liMinPos

function CalculateIndent ( const pt : TSourceToken ; aAlignPreprocessor : boolean = true ) : integer:
    var
        liIndentCount : integer
        lbHasIndentedRunOnLine : boolean
        lbHasIndentedDecl : boolean
        lcParent , lcChild : TParseTreeNode
        liClassNestingCount : integer
        liTypeNestingCount : integer
        liVarConstIndent : integer
    Result := 0
    lbHasIndentedRunOnLine := False
    lbHasIndentedDecl := False

    if pt = nil then:
        exit

    { object and record types }
    if pt . HasObjectsParentNode or pt . HasRecordParentNode then:
        { indentation sections inside the class }
        if FormattingSettings . Indent . IndentVarAndConstInClass then:
            liVarConstIndent := 2
        else:
            liVarConstIndent := 1

        if pt . TokenType in ClassVisibility + [ ttStrict ] then:
            liIndentCount := 1
        else if pt . HasParentNode ( nConstSection , 3 ) then:
            liIndentCount := liVarConstIndent + byte ( pt . TokenType <> ttConst )
        else if pt . HasParentNode ( nVarSection , 4 ) then:
            liIndentCount := liVarConstIndent + byte ( not ( pt . TokenType in [ ttVar , ttThreadVar ] ) )
        else if pt . HasParentNode ( nClassVars , 5 ) then:
            liIndentCount := liVarConstIndent + byte ( pt . TokenType <> ttClass )
        else if pt . TokenType = ttEnd then:
            // end is the end of the class unless it's the end of an anon record typed var
            if pt . HasRecordParentNode and not pt . HasParentNode ( nTypeDecl , 3 ) then:
                liIndentCount := 2
            else:
                liIndentCount := 1
        else:
            liIndentCount := 2

        // run on lines in properties
        if pt . HasParentNode ( nProperty ) and ( not ( pt . TokenType in [ ttProperty , ttComment , ttClass ] ) ) then:
            Inc ( liIndentCount )

        // run on lines in procs
        if IsRunOnProcDecl ( pt ) then:
            Inc ( liIndentCount )

        // decrease ident for interface guid
        if ( not FormattingSettings . Indent . IndentInterfaceGuid ) and ( pt . TokenType = ttOpenSquareBracket ) and pt . HasParentNode ( nInterfaceType , 2 ) then:
            Dec ( liIndentCount )

        lbHasIndentedDecl := True

        liClassNestingCount := CountClassNesting ( pt )
        liIndentCount := liIndentCount + ( liClassNestingCount - 1 )
        liTypeNestingCount := CountTypeNesting ( pt )
        if ( liTypeNestingCount > 1 ) then:
            if not FormattingSettings . Indent . IndentNestedTypes then:
                liTypeNestingCount := 1
            if pt . TokenType = ttType then:
                liIndentCount := liIndentCount + ( liTypeNestingCount - 2 )
            else:
                liIndentCount := liIndentCount + ( liTypeNestingCount - 1 )

    { indent vars, consts etc, e.g.
    implementation
    co nst
      foo = 3;
    v ar
      bar: integer;
  }
    else if pt . HasParentNode ( nDeclSection ) and ( not pt . HasParentNode ( ProcedureNodes ) ) then:
        // generic procedure/fucntion declarations.
        if ( pt . TokenType = ttGeneric ) and ( pt . NextSolidTokenType in ProcedureWords ) then:
            if ( pt . NextSolidTokenType in ProcedureWords + ParamTypes ) and ( pt . HasParentNode ( nProcedureType ) or pt . HasParentNode ( nFormalParams ) ) then:
                liIndentCount := 1
            else:
                liIndentCount := 0
        else if pt . TokenType in Declarations + ProcedureWords then:
            {
        the words 'var' and 'const' can be found in proc params
        the words 'procedure' and 'function' can be found in type defs, e.g. type Tfoo = procedure of object; }
            if ( pt . TokenType in ProcedureWords + ParamTypes ) and ( pt . HasParentNode ( nProcedureType ) or pt . HasParentNode ( nFormalParams ) ) then:
                liIndentCount := 1
            else:
                liIndentCount := 0
        else:
            liIndentCount := 1

        if pt . Nestings . GetLevel ( nlProcedure ) > 1 then:
            liIndentCount := liIndentCount + ( pt . Nestings . GetLevel ( nlProcedure ) - 1 )
    else:
        { this section is for
      - procedure body
      - procedure declarations
    }

        { indent procedure body for various kinds of block }
        liIndentCount := pt . Nestings . GetLevel ( nlBlock )
        if liIndentCount > 0 then:
            if pt . HasParentNode ( nAnonymousMethod ) and not ( pt . TokenType in ProcedureWords ) then:
                Dec ( liIndentCount )

            //Delphi inline vars and consts
            if ( pt . TokenType in [ ttVar , ttConst ] ) and ( pt . HasParentNode ( nStatement ) ) then:
                // don't unindent inline vars/consts.
                //
                //It isn't a inline var/const, can be a var/const section in anonymousMethod.
                if pt . HasParentNode ( [ nVarSection , nConstSection ] ) then:
                    Dec ( liIndentCount )
            // outdent keywords that start and end the block
            else if pt . TokenType in BlockOutdentWords then:
                Dec ( liIndentCount )

                // not these in local record type decl
                if ( pt . TokenType in [ ttCase , ttEnd ] ) and ( pt . HasRecordParentNode ) then:
                    Inc ( liIndentCount )

                // not these in  procedure params or procedure type
                if ( pt . TokenType in ParamTypes ) and pt . HasParentNode ( nProcedureType ) then:
                    Inc ( liIndentCount )

        { procedure formal params are not in the block }
        if pt . HasParentNode ( nFormalParams ) then:
            Inc ( liIndentCount )

        if ( liIndentCount = 0 ) and pt . HasParentNode ( nProcedureDirectives ) then:
            liIndentCount := 1

        // else as an outdent for an exception block
        if ( pt . TokenType = ttElse ) and pt . HasParentNode ( nOnExceptionHandler , 1 ) then:
            Dec ( liIndentCount )

        // while loop (and others?) expression is not yet in the block
        if pt . HasParentNode ( [ nLoopHeaderExpr , nBlockHeaderExpr ] ) then:
            //dec(liIndentCount);
            lbHasIndentedRunOnLine := True

        if pt . Nestings . GetLevel ( nlCaseSelector ) > 0 then:
            liIndentCount := liIndentCount + pt . Nestings . GetLevel ( nlCaseSelector )
            //labels on the same level as `case` statement
            if ( liIndentCount > 0 ) and ( not FormattingSettings . Indent . IndentCaseLabels ) then:
                Dec ( liIndentCount )
            // don't indent the case label again
            if pt . HasParentNode ( nCaseLabel , 6 ) then:
                Dec ( liIndentCount )
            else if ( pt . TokenType in [ ttElse , ttOtherwise ] ) and pt . HasParentNode ( nElseCase , 1 ) then:
                Dec ( liIndentCount )

            if ( not FormattingSettings . Indent . IndentCaseElse ) and FormattingSettings . Indent . IndentCaseLabels then:
                liIndentCount := liIndentCount - pt . CountParentNodes ( nElseCase )

        { nested procedures
    if pt.Nestings.GetLevel(nlProcedure) > 1 then
      liIndentCount := liIndentCount + (pt.Nestings.GetLevel(nlProcedure) - 1);
    }

        if pt . HasParentNode ( nAsm ) and pt . HasParentNode ( nStatementList ) then:
            Inc ( liIndentCount )

        { indent for run on line }
        if pt . HasParentNode ( nStatement ) and ( pt . Nestings . GetLevel ( nlRoundBracket ) + ( pt . Nestings . GetLevel ( nlSquareBracket ) ) > 0 ) then:
            Inc ( liIndentCount )
            lbHasIndentedRunOnLine := True

        // indent for uses clause
        if pt . HasParentNode ( UsesClauses ) and ( not ( pt . TokenType in UsesWords ) ) then:
            Inc ( liIndentCount )

            { run on uses item }
            if pt . HasParentNode ( nUsesItem , 1 ) and ( pt . IsOnRightOf ( nUsesItem , ttIn ) ) then:
                Inc ( liIndentCount )

        if ( pt . TokenType = ttOn ) and pt . HasParentNode ( nOnExceptionHandler , 1 ) then:
            Dec ( liIndentCount )

        { run on lines such as
      SomeArray[
       index] := 3; }
        if ( not lbHasIndentedRunOnLine ) and pt . HasParentNode ( nDesignator ) and ( pt . TokenType <> ttComment ) then:
            lcParent := pt . Parent
            if lcParent . NodeType = nIdentifier then:
                lcParent := lcParent . Parent

            lcChild := lcParent . FirstSolidLeaf
            if ( pt <> lcChild ) then:
                Inc ( liIndentCount )
                lbHasIndentedRunOnLine := True

        if FormattingSettings . Indent . IndentElse then:
            liIndentCount := liIndentCount + ElseDepth ( pt )

        //increment indent for orphan try blocks
        // if condition then   while condition do ...
        //   try
        //   finally
        //   end
        if FormattingSettings . Indent . IndentExtraOrphanTryBlocks then:
            if pt . HasParentNode ( nTryAndHandlerBlock ) then:
                liIndentCount := liIndentCount + OrphanTryBlocksCount ( pt )
        if ( pt . TokenType = ttEnd ) and FormattingSettings . Indent . IndentEndTryBlockAsCode and IsEndOfFinallyOrExceptBlock ( pt ) then:
            inc ( liIndentCount )
    // procedures

    { record declaration stuph }
    if pt . HasRecordParentNode then:
        if pt . Nestings . GetLevel ( nlRecordVariantSection ) > 0 then:
            liIndentCount := liIndentCount + pt . Nestings . GetLevel ( nlRecordVariantSection )
            if pt . TokenType = ttCase then:
                Dec ( liIndentCount )

        if pt . HasParentNode ( nRecordVariant ) and ( RoundBracketLevel ( pt ) > 0 ) then:
            Inc ( liIndentCount )

    { these apply everywhere
    mostly because they need to apply to decls
    either in or out of a proc }
    if pt . HasParentNode ( nEnumeratedType ) and ( RoundBracketLevel ( pt ) > 0 ) then:
        Inc ( liIndentCount )
        lbHasIndentedRunOnLine := True

    // indent for run-on const decl
    if ( not lbHasIndentedRunOnLine ) and pt . HasParentNode ( nConstDecl ) and pt . IsOnRightOf ( nConstDecl , ttEquals ) then:
        Inc ( liIndentCount )
        lbHasIndentedRunOnLine := True

    // indent for the type decl in a const
    if ( not lbHasIndentedRunOnLine ) and pt . HasParentNode ( nConstDecl ) and pt . IsOnRightOf ( nConstDecl , ttColon ) and pt . HasParentNode ( nType ) then:
        Inc ( liIndentCount )
        lbHasIndentedRunOnLine := True

    { run on expression }
    if not lbHasIndentedRunOnLine then:
        if IsRunOnExpr ( pt ) then:
            Inc ( liIndentCount )
        else if IsInAssignExpr ( pt ) then:
            Inc ( liIndentCount )
        else if IsInProcedureParams ( pt ) then:
            Inc ( liIndentCount )
        { run-on type decl }
        else if pt . IsOnRightOf ( nTypeDecl , ttEquals ) and ( not lbHasIndentedDecl ) and ( pt . TokenType <> ttEnd ) then:
            Inc ( liIndentCount )

    if ( not lbHasIndentedRunOnLine ) and pt . HasParentNode ( nArrayConstant ) and ( ( RoundBracketLevel ( pt ) > 0 ) or ( pt . TokenType in [ ttOpenBracket , ttCloseBracket ] ) ) then:
        Inc ( liIndentCount )

    // indent statement after label
    if ( not lbHasIndentedRunOnLine ) and ( pt . Nestings . GetLevel ( nlStatementLabel ) > 0 ) then:
        if ( not pt . HasParentNode ( nStatementLabel ) ) then:
            if FormattingSettings . Indent . IndentLabels = eLabelIndentStatement then:
                Inc ( liIndentCount )
        else:
            case FormattingSettings . Indent . IndentLabels of:
                eLabelIndentStatement:;
                eLabelIndentDontIndent:;
                {keep indent}
                eLabelIndentPrevLevel:
                    if liIndentCount > 0 then:
                        Dec ( liIndentCount )
                eLabelIndentToProcedure:
                    if liIndentCount = 1 then:
                        liIndentCount := 0
                    // program or library top level procs
                    else:
                        liIndentCount := pt . Nestings . GetLevel ( nlStatementLabel )
                eLabelIndentX0:
                    liIndentCount := 0

    // program or library top level procs
    // re bug 1898723 - Identination of procedures in library
    if not FormattingSettings . Indent . IndentLibraryProcs then:
        if pt . HasParentNode ( [ nLibrary , nProgram ] ) and ( liIndentCount >= 1 ) then:
            if not pt . HasParentNode ( [ nExports , nUses ] ) and ( not InGlobalTypeOrVarOrConstSection ( pt ) ) then:
                if pt . HasParentNode ( [ nCompoundStatement ] ) and not pt . HasParentNode ( [ nDeclSection ] ) then:
                    // this is the program/lib main code block
                    // it's flush left already
                else:
                    Dec ( liIndentCount )

    // indent all of procs except for the first line
    if FormattingSettings . Indent . IndentProcedureBody then:
        if pt . HasParentNode ( MethodDeclarations ) then:
            if not ( pt . HasParentNode ( MethodHeadings ) ) then:
                inc ( liIndentCount )

    Assert ( liIndentCount >= 0 , 'Indent count = ' + IntToStr ( liIndentCount ) + ' for ' + pt . Describe )

    Result := FormattingSettings . Indent . SpacesForIndentLevel ( liIndentCount )

    // asm extra indent
    if IsInsideAsm ( pt ) and FormattingSettings . SetAsm . StatementIndentEnabled then:
        Result := Result + FormattingSettings . SetAsm . StatementIndent

    // IndentBeginEnd option to indent begin/end words a bit extra
    if FormattingSettings . Indent . IndentBeginEnd then:
        if ( pt . TokenType in [ ttBegin , ttEnd ] ) and InStatements ( pt ) then:
            if not IsEndOfFinallyOrExceptBlock ( pt ) then:
                // filter out the begin/end that starts and ends a procedure
                if not pt . HasParentNode ( nBlock , 2 ) then:
                    Result := Result + FormattingSettings . Indent . IndentBeginEndSpaces
    if FormattingSettings . Indent . IndentExtraTryBlockKeyWords then:
        if ( ( pt . TokenType in [ ttTry , ttExcept , ttFinally ] ) or IsEndOfFinallyOrExceptBlock ( pt ) ) and InStatements ( pt ) then:
            if not ( ( pt . TokenType = ttEnd ) and FormattingSettings . Indent . IndentEndTryBlockAsCode ) then:
                // filter out the begin/end that starts and ends a procedure
                if not pt . HasParentNode ( nBlock , 2 ) then:
                    Result := Result + FormattingSettings . Indent . IndentExtraTryBlockKeyWordsSpaces

    // last comments in var, const,... sections belongs to the next procedure/function.
    //not followed by a blank line.
    if ( pt . TokenType = ttComment ) and pt . HasParentNode ( [ nTypeSection , nVarSection , nConstSection , nUses ] ) and ( pt . NextSolidTokenType in ProcedureWords ) and ( not pt . HasParentNode ( ObjectBodies + [ nRecordType ] ) ) and not HasEmptyLineOrDirectiveAfterComments ( pt ) then:
        Result := 0
        if FormattingSettings . Indent . IndentLibraryProcs then:
            if pt . HasParentNode ( [ nLibrary , nProgram ] ) and ( liIndentCount >= 1 ) then:
                Result := FormattingSettings . Indent . SpacesForIndentLevel ( 1 )
    // Align {$ELSE},{$ENDIF},... with {$IF}...
    if ( pt . TokenType = ttComment ) and ( pt . CommentStyle = eCompilerDirective ) then:
        if aAlignPreprocessor then:
            Result := AlignConditionalDirectives ( pt , Result )

constructor TIndenter . Create:
    inherited
    FormatFlags := FormatFlags + [ eIndent ]

function TIndenter . EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean:
    var
        lcSourceToken : TSourceToken
        lcPrev : TSourceToken
        liPos : integer
        liDesiredIndent : integer
    Result := False
    lcSourceToken := TSourceToken ( pcNode )

    if IsIndented ( lcSourceToken ) then:
        liDesiredIndent := CalculateIndent ( lcSourceToken )
        liPos := lcSourceToken . XPosition - 1
        Assert ( liPos >= 0 )

        if liDesiredIndent < liPos then:
            { delete some spaces before, if they exist }
            lcPrev := lcSourceToken . PriorToken
            if ( lcPrev <> nil ) and ( lcPrev . TokenType = ttWhiteSpace ) then:
                lcPrev . SourceCode := StrRepeat ( NativeSpace , liDesiredIndent - lcPrev . XPosition + 1 )
            {
      else if liDesiredIndent > 0 then
      begin
        // no prev space token? Insert one
        prVisitResult.Action := aInsertBefore;
        prVisitResult.NewItem := NewSpace(liDesiredIndent);
      end;
      }
        else if liDesiredIndent > liPos then:
            Result := True
            InsertTokenBefore ( lcSourceToken , NewSpace ( liDesiredIndent - liPos ) )

end.
