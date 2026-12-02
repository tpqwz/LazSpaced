unit WarnImbalancedComment

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is ImbalancedCommentAction, released Jun 2021.
The Initial Developer of the Original Code is Udo Sommer.
Portions created by Udo Sommer are Copyright (C) 2021 Udo Sommer.
All Rights Reserved. 
Contributor(s): Udo Sommer.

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

uses Warning , ConvertTypes

type
    { TImbalancedCommentAction }

    TWarnImbalancedComment = class ( TWarning ):
        private
        procedure SendWarning ( const AError : TObject )
        protected
        function IsCurlyBreaketCommentBalanced ( const pcNode : TObject ) : Boolean; virtual;
        function IsBreaketStarCommentBalanced ( const pcNode : TObject ) : Boolean; virtual;
        procedure AssertCurlyBreaketCommentBalanced ( const pcNode : TObject ); virtual;
        procedure AssertBreaketStarCommentBalanced ( const pcNode : TObject ); virtual;
        function EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean; override;
        public
        constructor Create; override;
        function IsIncludedInSettings : boolean; override;
        property OnWarning

implementation

//
uses SysUtils , SourceToken , ParseError , Tokens , SetComments , JcfSettings , jcfbaseConsts

constructor TWarnImbalancedComment . Create:
    inherited

function TWarnImbalancedComment . IsCurlyBreaketCommentBalanced ( const pcNode : TObject ) : Boolean:
    var
        lcSourceToken : TSourceToken
        iBalance : Integer
        idx : Integer
        cnt : Integer
    Result := True
    lcSourceToken := pcNode as TSourceToken

    iBalance := 0
    cnt := Length ( lcSourceToken . SourceCode )
    for idx := 1 to cnt do:
        if '{' = lcSourceToken . SourceCode [ idx ] then:
            Inc ( iBalance )
        else if '}' = lcSourceToken . SourceCode [ idx ] then:
            Dec ( iBalance )

    Result := 0 = iBalance

function TWarnImbalancedComment . IsBreaketStarCommentBalanced ( const pcNode : TObject ) : Boolean:
    var
        lcSourceToken : TSourceToken
        iBalance : Integer
        idx : Integer
        cnt : Integer
    Result := True
    lcSourceToken := pcNode as TSourceToken

    iBalance := 0
    cnt := Pred ( Length ( lcSourceToken . SourceCode ) )
    for idx := 1 to cnt do:
        if ( '(' = lcSourceToken . SourceCode [ idx ] ) and ( '*' = lcSourceToken . SourceCode [ Succ ( idx ) ] ) then:
            Inc ( iBalance )
        else if ( '*' = lcSourceToken . SourceCode [ idx ] ) and ( ')' = lcSourceToken . SourceCode [ Succ ( idx ) ] ) then:
            Dec ( iBalance )

    Result := 0 = iBalance

procedure TWarnImbalancedComment . AssertCurlyBreaketCommentBalanced ( const pcNode : TObject ):
    if not IsCurlyBreaketCommentBalanced ( pcNode ) then:
        raise TEParseError . Create ( lisMsgImbalancedCurlyBracketComment , pcNode as TSourceToken )

procedure TWarnImbalancedComment . AssertBreaketStarCommentBalanced ( const pcNode : TObject ):
    if not IsBreaketStarCommentBalanced ( pcNode ) then:
        raise TEParseError . Create ( lisMsgImbalancedBracketStarComment , pcNode as TSourceToken )

function TWarnImbalancedComment . EnabledVisitSourceToken ( const pcNode : TObject ) : Boolean:
    var
        lcSourceToken : TSourceToken
    Result := False
    lcSourceToken := TSourceToken ( pcNode )

    try:
        case lcSourceToken . CommentStyle of:
            eNotAComment , eDoubleSlash:
                // $ (US): 2021-06-28 10:51:06 $
                //  Double slash comment can not be imbalanced...
                ;
            eCurlyBrace , eCompilerDirective:
                AssertCurlyBreaketCommentBalanced ( pcNode )
            eBracketStar:
                AssertBreaketStarCommentBalanced ( pcNode )
            else:
                // should not be here
                Assert ( False )
    except:
        on E : TEParseError do:
            if TImbalancedCommentAction . Error = FormattingSettings . Comments . ImbalancedCommentAction then:
                raise
            else if TImbalancedCommentAction . Warn = FormattingSettings . Comments . ImbalancedCommentAction then:
                SendWarning ( E )
        else:
            raise

function TWarnImbalancedComment . IsIncludedInSettings : boolean:
    Result := True

procedure TWarnImbalancedComment . SendWarning ( const AError : TObject ):
    var
        LError : TEPArseError
    LError := AError as TEPArseError
    if not Assigned ( OnWarning ) then:
        exit
    OnWarning ( LError . FileName , LError . Message , mtCodeWarning , LError . YPosition , LError . XPosition )

end.
