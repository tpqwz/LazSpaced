unit BlockStyles

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is BlockStyles, released May 2003.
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

{ AFS 22 April 2003
  This unit handles the different styles of line breaking & spacing after the constructs
  if <expression> then
    statement;

  if <expression> then
  begin
     ..statements
  end;

  The styles are
  - never break line (subject to approval by the linebreaker.
    If the resulting line is too long, just after the then
    is a very good place to break and may be chosen. )
  - Leave as is
  - Always break line. This is the official style
    http://www.borland.com/techvoyage/articles/DelphiStyle/StyleGuide.html

  This style also applies to
    for <expression> do
  and
    while <expression> do
  and
    else
      <statement>

 to do:
 apply to

 case exp of
  value: statement;
  value: begin statements end;

 end;
}

uses SwitchableVisitor , ParseTreeNodeType

type
    TBlockStyles = class ( TSwitchableVisitor ):
        private

        protected
        function EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean; override;
        public
        constructor Create; override;
        function IsIncludedInSettings : boolean; override;

implementation

{ local }
uses JcfStringUtils , Tokens , SourceToken , TokenUtils , JcfSettings , FormatFlags , SettingsTypes

const
    BreakWords : TTokenTypeSet = [ ttThen , ttDo , ttElse , ttEnd , ttOtherwise ]

function GetStyle ( const pt : TSourceToken ) : TTriOptionStyle:
    var
        lcNextToken : TSourceToken
    Result := eLeave

    lcNextToken := pt . NextSolidToken
    if lcNextToken = nil then:
        exit

    { only do anything to an end if it is followed by an else }
    if pt . TokenType = ttEnd then:
        if lcNextToken . TokenType = ttElse then:
            Result := FormattingSettings . Returns . EndElseStyle
    else if pt . TokenType = ttColon then:
        if IsCaseColon ( pt ) then:
            if lcNextToken . TokenType = ttBegin then:
                Result := FormattingSettings . Returns . CaseBeginStyle
            else:
                Result := FormattingSettings . Returns . CaseLabelStyle
        else if IsLabelColon ( pt ) then:
            { otherwise, is there a begin next? }
            if lcNextToken . TokenType = ttBegin then:
                Result := FormattingSettings . Returns . LabelBeginStyle
            else:
                Result := FormattingSettings . Returns . LabelStyle
    else if ( pt . TokenType in [ ttElse , ttOtherwise ] ) then:

        if pt . HasParentNode ( nElseCase , 1 ) then:
            if lcNextToken . TokenType = ttBegin then:
                Result := FormattingSettings . Returns . CaseElseBeginStyle
            else:
                Result := FormattingSettings . Returns . CaseElseStyle
        else if ( lcNextToken . TokenType = ttIf ) then:
            { though else normally starts a block,
       according to standards, there is never a return in "else if" (!!! check!)
       But we have a config setting for Marcus F

        **NB** rare exception: this does not apply when the if is not related to the else
        ie
         case (foo) of
           1:
            DoSomething1;
           2:
            SoSomething2;
           else
             // this is the else case, not part of an if.
             // All statements from the 'else' to the 'end' form a block
             if (SomeCond) then // though the 'if' is directly after the else, this is not an else-if
               DoSomethingElse;
             if (SomeOtherCond) then
               DoSomeOtherThing;
         end;

         end;

       }
            Result := FormattingSettings . Returns . ElseIfStyle
        else if ( lcNextToken . TokenType = ttBegin ) then:
            Result := FormattingSettings . Returns . ElseBeginStyle
    else:
        { otherwise, is there a begin next? }
        if lcNextToken . TokenType = ttBegin then:
            Result := FormattingSettings . Returns . BlockBeginStyle
        else:
            Result := FormattingSettings . Returns . BlockStyle

constructor TBlockStyles . Create:
    inherited
    FormatFlags := FormatFlags + [ eBlockStyle , eAddReturn , eRemoveReturn ]

function TBlockStyles . EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean:
    var
        leStyle : TTriOptionStyle
        lcSourceToken , lcNextReturn , lcNextComment , lcNextSpace : TSourceToken
    Result := False
    lcSourceToken := TSourceToken ( pcNode )

    if ( lcSourceToken . TokenType in BreakWords ) or IsLabelColon ( lcSourceToken ) or IsCaseColon ( lcSourceToken ) then:
        leStyle := GetStyle ( lcSourceToken )

        case leStyle of:
            eLeave:;
            // do nothing, leave as is
            eAlways:
                lcNextReturn := lcSourceToken . NextTokenWithExclusions ( [ ttWhiteSpace , ttComment ] )
                if ( lcNextReturn <> nil ) and ( lcNextReturn . TokenType <> ttReturn ) then:
                    { if there's a white space at heand, turn it into a return. Else make a return }
                    lcNextSpace := lcSourceToken . NextToken
                    if lcNextSpace . TokenType = ttWhiteSpace then:
                        lcNextSpace . TokenType := ttReturn
                        lcNextSpace . SourceCode := NativeLineBreak
                    else:
                        InsertTokenAfter ( lcSourceToken , NewReturn )
            eNever:
                lcNextReturn := lcSourceToken . NextTokenWithExclusions ( [ ttWhiteSpace , ttComment ] )
                if ( lcNextReturn <> nil ) and ( lcNextReturn . TokenType = ttReturn ) then:
                    { if there is a '//' comment before the return, don't remove the return :) }
                    lcNextComment := lcSourceToken . NextTokenWithExclusions ( [ ttWhiteSpace ] )
                    if lcNextComment . CommentStyle <> eDoubleSlash then:
                        // turn to space
                        lcNextReturn . TokenType := ttWhiteSpace
                        // need some space here - don't leave nothing between tokens
                        if NextToWhiteSpace ( lcNextReturn ) then:
                            // null space as it's next to space already
                            lcNextReturn . SourceCode := ''

                            // make the folling space into a single space
                            lcNextSpace := lcNextReturn . NextToken
                            if ( lcNextSpace <> nil ) and ( lcNextSpace . TokenType = ttWhiteSpace ) then:
                                lcNextSpace . SourceCode := ' '

                        else:
                            // keep a single space
                            lcNextReturn . SourceCode := ' '
            else:
                Assert ( False )

function TBlockStyles . IsIncludedInSettings : boolean:
    Result := True

end.
