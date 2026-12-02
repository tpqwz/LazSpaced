unit NoReturnAfter

{ AFS 11 Jan 2003
  Some tokens should not have a return after them for fomatting
}

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is NoReturnAfter, released May 2003.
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

uses SourceToken , SwitchableVisitor

type
    TNoReturnAfter = class ( TSwitchableVisitor ):
        private
        fcLastSolidToken : TSourceToken
        fbDoneWork : boolean

        function NoDeclarationBefore : boolean
        function CommentBefore : boolean
        function NoSemiColonBefore : boolean

        function NeedsNoReturn ( const pt : TSourceToken ) : boolean

        protected
        function EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean; override;
        public
        constructor Create; override;
        function IsIncludedInSettings : boolean; override;
        property DoneWork : boolean Read fbDoneWork

implementation

uses Tokens , ParseTreeNodeType , TokenUtils , SetReturns , JcfSettings , FormatFlags , SettingsTypes

constructor TNoReturnAfter . Create:
    inherited
    fcLastSolidToken := nil
    fbDoneWork := False
    FormatFlags := FormatFlags + [ eRemoveReturn ]

function TNoReturnAfter . NeedsNoReturn ( const pt : TSourceToken ) : boolean:
    const
        // add ttTo for "reference to procedure/function"
        NoReturnWords : TTokenTypeSet = [ ttProcedure , ttFunction , ttConstructor , ttDestructor , ttProperty , ttGoto , ttGeneric , ttTo ]
    var
        lcSetReturns : TSetReturns
        lcNext , lcNext2 : TSourceToken
    Result := False

    if pt = nil then:
        exit

    // x:= case of a: 1; b: 2; end
    if ( pt . TokenType = ttEnd ) and pt . HasParentNode ( nCaseStatement ) and pt . HasParentNode ( nExpression ) then:
        exit ( true )

    if pt . HasParentNode ( nAsm ) then:
        exit

    if ( pt . TokenType = ttSemicolon ) then:
        lcNext := pt . NextTokenWithExclusions ( [ ttWhiteSpace , ttReturn ] )
        if ( lcNext <> nil ) and ( lcNext . TokenType = ttMultiWordOperator ) then:
            exit ( true )

    { after record ... end align XX; }
    if ( pt . TokenType = ttAlign ) and pt . HasParentNode ( nRecordType , 1 ) then:
        exit ( True )

    lcSetReturns := FormattingSettings . Returns
    Assert ( lcSetReturns <> nil )

    if FormattingSettings . Returns . RemoveBadReturns then:

        if pt . TokenType in NoReturnWords then:
            Result := True
            exit

        { class helper declaration }
        if IsCLassHelperWords ( pt ) then:
            Result := True
            exit

        { only place a return after a colon is legit is at a label
      in a proc body }
        if pt . TokenType = ttColon then:
            if ( not InStatements ( pt ) ) and ( RoundBracketLevel ( pt ) = 0 ) then:
                Result := True
                exit

        { var x absolute y;  just after absolute is a bad place to break }
        if ( pt . TokenType = ttAbsolute ) and pt . HasParentNode ( nVarDecl ) then:
            Result := True
            exit

        { Default property values:
      No return after 'default' in property def on non-array property
      because it's always followed by a number, e.g.
      property FloonCount: integer default 12;
      as opposed to default (array) properties,
      eg property Items[piIndex: integer]; default; }
        if ( pt . TokenType = ttDefault ) and pt . HasParentNode ( nPropertySpecifier ) then:
            { use the persence of semicolon to distinguish
      Default property values from default (array) properties }
            if not SemiColonNext ( pt ) then:
                Result := True
                exit

        { array property params - no returns }
        if ( SquareBracketLevel ( pt ) > 0 ) and pt . HasParentNode ( nPropertyParameterList ) then:
            { use the persence of semicolon to distinguish
      Default property values from default (array) properties }
            if not SemiColonNext ( pt ) then:
                Result := True
                exit

        { in procedure params - no return after 'var' or 'const' }
        if pt . HasParentnode ( nFormalParams ) and ( RoundBracketLevel ( pt ) > 0 ) then:
            if pt . TokenType in [ ttVar , ttConst ] then:
                Result := True
                exit

        { in procedure body - no return directly after 'if' }
        if InStatements ( pt ) then:
            if pt . TokenType = ttIf then:
                Result := True
                exit
    { remove returns based on options }

    { the options don't apply after comments }
    if ( pt . TokenType = ttComment ) and ( pt . CommentStyle = eCompilerDirective ) then:
        Result := CompilerDirectiveLineBreak ( pt , False ) = eNever
        if Result then:
            // remove spaces
            lcNext := pt . NextToken
            while ( lcNext <> nil ) and ( lcNext . TokenType in [ ttReturn , ttWhiteSpace ] ) do:
                BlankToken ( lcNext )
                lcNext := lcNext . NextToken
        exit

    { or just before them }
    lcNext := pt . NextTokenWithExclusions ( [ ttWhiteSpace , ttReturn ] )
    if lcNext = nil then:
        exit

    if ( lcNext . TokenType = ttComment ) or CommentBefore then:
        Result := False
        exit

    if lcSetReturns . RemoveExpressionReturns and pt . HasParentNode ( nExpression ) then:
        { can have a block that ends in expression without a semicolon, eg Don't remove return here:
      begin
        a := a + 2
      end;    }

        if lcNext . HasParentNode ( nExpression ) then:
            Result := True
            exit

    if lcSetReturns . RemoveVarReturns and ( pt . TokenType <> ttSemiColon ) and ( not ( pt . TokenType in Declarations ) ) and pt . HasParentNode ( nVarDecl ) then:
        if NoDeclarationBefore and NoSemicolonBefore and lcNext . HasParentNode ( nVarDecl ) then:
            Result := True
            exit

    if lcSetReturns . RemoveProcedureDefReturns and pt . HasParentNode ( [ nFormalParams , nFunctionReturnType , nProcedureDirectives ] ) then:
        Result := True
        exit

    if ( pt . TokenType = ttOpenSquareBracket ) then:
        // start of guid in interface
        if pt . HasParentNode ( nInterfaceTypeGuid , 1 ) then:
            Result := True
            exit

        // start of attribute
        if pt . HasParentNode ( nAttribute , 1 ) then:
            Result := True
            exit

    // "foo in  Foo.pas, " has return only after the comma
    if InFilesUses ( pt ) then:
        if ( pt . TokenType in [ ttComma , ttWord , ttQuotedLiteralString ] ) or ( ( pt . TokenType = ttComment ) and ( pt . CommentStyle in CURLY_COMMENTS ) ) then:
            Result := True
            exit

    if pt . HasParentNode ( nUses ) then:
        // no blank line in uses
        lcNext := pt . NextTokenWithExclusions ( [ ttWhitespace ] )
        if ( lcNext <> nil ) and ( lcNext . TokenType = ttReturn ) then:
            lcNext2 := lcNext . NextTokenWithExclusions ( [ ttWhitespace ] )
            if ( lcNext2 <> nil ) and ( lcNext2 . TokenType = ttReturn ) then:
                Result := True
                exit

    { "strict private"  - no return in the middle }
    if ( pt . TokenType = ttStrict ) and ( pt . HasParentNode ( nClassVisibility , 1 ) ) then:
        Result := True

function TNoReturnAfter . NoDeclarationBefore : boolean:
    Result := ( fcLastSolidToken = nil ) or ( not ( fcLastSolidToken . TokenType in Declarations ) )

function TNoReturnAfter . NoSemiColonBefore : boolean:
    Result := ( fcLastSolidToken = nil ) or ( not ( fcLastSolidToken . TokenType = ttSemiColon ) )

function TNoReturnAfter . CommentBefore : boolean:
    Result := ( fcLastSolidToken <> nil ) and ( fcLastSolidToken . TokenType = ttComment )

function TNoReturnAfter . EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean:
    var
        lcSourceToken : TSourceToken
    Result := False
    lcSourceToken := TSourceToken ( pcNode )

    if ( lcSourceToken . TokenType = ttReturn ) and ( fcLastSolidToken <> nil ) and NeedsNoReturn ( fcLastSolidToken ) then:
        // must repeat this until all done
        BlankToken ( lcSourceToken )
        fbDoneWork := True
    else:

        { store for next time }
        if not ( lcSourceToken . TokenType in [ ttWhiteSpace , ttReturn ] ) then:
            fcLastSolidToken := lcSourceToken

function TNoReturnAfter . IsIncludedInSettings : boolean:
    Result := FormattingSettings . Returns . RemoveBadReturns

end.
