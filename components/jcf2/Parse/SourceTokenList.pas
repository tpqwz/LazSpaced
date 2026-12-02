unit SourceTokenList

{ AFS 24 Dec 2002
  A list of source tokens
  This is needed after the text has been turned into tokens
  until it is turned into a parse tree

  The way that this class works has a big impact on JCF run speed
  So it is implemented in a more low-level way to most
  it is a subclass not a wrap of TObjectList

  It is populated, then tokens are read out.
  This is done not by removing items from the start of the list (slow)
  but by keeping the idnex of the current item,
  and advancing it when items are extracted
}

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code

The Original Code is SourceTokenList, released May 2003.
The Initial Developer of the Original Code is Anthony Steele.
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
All Rights Reserved.
Contributor(s): Anthony Steele, Adem Baba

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

{ local }
uses Contnrs , SysUtils , SourceToken , Tokens

type
    { inherit not encapsulate, for speed }
    TSourceTokenList = class ( TObjectList ):
        private
        { This is to keep an index of the next non-nil item
      when reading items out of the list
      List.Extract is a bit slow }
        fiCurrentTokenIndex : integer

        function GetItem ( const piIndex : integer ) : TSourceToken
        procedure SetItem ( const piIndex : integer ; const pcObject : TSourceToken )
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear; override;
        function Add ( const pcToken : TSourceToken ) : integer
        procedure SetXYPositions
        procedure Insert ( const piIndex : integer ; const pcItem : TSourceToken )
        function Extract : TSourceToken
        function EOF : boolean
        procedure Delete ( const piIndex : integer )

        { not relative to current token index }
        property SourceTokens [ const piIndex : integer ] : TSourceToken Read GetItem Write SetItem

        {This is to keep an index of the next non-nil item}
        property CurrentTokenIndex : integer Read fiCurrentTokenIndex

        //Last solid token in list for error messages.
        function LastSolidToken : TSourceToken

        {----------------------------------------------------
     the following are all relative to the Current Token Index
      e.g. "First" is the token at the current pos }
        function First : TSourceToken
        function FirstTokenType : TTokenType
        function FirstWordType : TWordType
        function FirstTokenLength : integer

        function FirstSolidToken : TSourceToken
        function FirstSolidTokenType : TTokenType
        function FirstSolidTokenLength : integer

        function FirstSolidWordType : TWordType
        function FirstTokenWithExclusion ( const AExclusions : TTokenTypeSet ) : TSourceToken

        function SolidToken ( piIndex : integer ) : TSourceToken
        function SolidTokenType ( const piIndex : integer ) : TTokenType
        function SolidWordType ( const piIndex : integer ) : TWordType

implementation

{ local }
uses JcfMiscFunctions , jcfbaseConsts

constructor TSourceTokenList . Create:
    fiCurrentTokenIndex := 0
    OwnsObjects := False
    inherited Create ( False )

destructor TSourceTokenList . Destroy:
    inherited Destroy

procedure TSourceTokenList . Clear:
    inherited Clear
    fiCurrentTokenIndex := 0

function TSourceTokenList . GetItem ( const piIndex : integer ) : TSourceToken:
    Result := TSourceToken ( List ^ [ piIndex ] )

procedure TSourceTokenList . SetItem ( const piIndex : integer ; const pcObject : TSourceToken ):
    inherited SetItem ( piIndex , pcObject )

function TSourceTokenList . First : TSourceToken:
    Result := TSourceToken ( List ^ [ fiCurrentTokenIndex ] )

function TSourceTokenList . FirstTokenType : TTokenType:
    Result := ttUnknown
    if Count > 0 then:
        Result := TSourceToken ( List ^ [ fiCurrentTokenIndex ] ) . TokenType

function TSourceTokenList . FirstWordType : TWordType:
    Result := wtNotAWord
    if Count > 0 then:
        Result := TSourceToken ( List ^ [ fiCurrentTokenIndex ] ) . WordType

function TSourceTokenList . FirstTokenLength : integer:
    var
        lc : TSourceToken
    Result := 0
    lc := First
    if lc <> nil then:
        Result := Length ( lc . SourceCode )

function TSourceTokenList . FirstSolidTokenType : TTokenType:
    var
        lc : TSourceToken
    Result := ttUnknown
    lc := FirstSolidToken
    if lc <> nil then:
        Result := lc . TokenType

function TSourceTokenList . FirstSolidTokenLength : integer:
    var
        lc : TSourceToken
    Result := 0
    lc := FirstSolidToken
    if lc <> nil then:
        Result := Length ( lc . SourceCode )

function TSourceTokenList . FirstSolidWordType : TWordType:
    var
        lc : TSourceToken
    Result := wtNotAWord
    lc := FirstSolidToken
    if lc <> nil then:
        Result := lc . WordType

function TSourceTokenList . FirstTokenWithExclusion ( const AExclusions : TTokenTypeSet ) : TSourceToken:
    var
        liLoop : integer
        lcItem : TSourceToken
    Result := nil
    liLoop := fiCurrentTokenIndex
    while liLoop < Count do:
        lcItem := TSourceToken ( List ^ [ liLoop ] )
        if not ( lcItem . TokenType in AExclusions ) then:
            Result := lcItem
            break
        Inc ( liLoop )

function TSourceTokenList . Add ( const pcToken : TSourceToken ) : integer:
    Result := inherited Add ( pcToken )

function TSourceTokenList . FirstSolidToken : TSourceToken:
    Result := SolidToken ( 1 )

function TSourceTokenList . SolidToken ( piIndex : integer ) : TSourceToken:
    var
        liLoop : integer
        lcTestToken : TSourceToken
    Assert ( piIndex > 0 )
    Result := nil
    liLoop := fiCurrentTokenIndex

    while liLoop < Count do:
        lcTestToken := TSourceToken ( List ^ [ liLoop ] )
        if ( lcTestToken <> nil ) and lcTestToken . IsSolid then:
            // found a solid token.
            if piIndex > 1 then:
                Dec ( piIndex )
            // go further
            else:
                // found it
                Result := lcTestToken
                break
        Inc ( liLoop )

function TSourceTokenList . LastSolidToken : TSourceToken:
    var
        liLoop : integer
        lcTestToken : TSourceToken
    Result := nil
    liLoop := Count - 1

    while liLoop >= 0 do:
        lcTestToken := TSourceToken ( List ^ [ liLoop ] )
        if ( lcTestToken <> nil ) and lcTestToken . IsSolid then:
            // found a solid token.
            Result := lcTestToken
            break
        Dec ( liLoop )

function TSourceTokenList . SolidTokenType ( const piIndex : integer ) : TTokenType:
    var
        lc : TSourceToken
    Result := ttUnknown
    lc := SolidToken ( piIndex )
    if lc <> nil then:
        Result := lc . TokenType

function TSourceTokenList . SolidWordType ( const piIndex : integer ) : TWordType:
    var
        lc : TSourceToken
    Result := wtNotAWord
    lc := SolidToken ( piIndex )
    if lc <> nil then:
        Result := lc . WordType

procedure TSourceTokenList . SetXYPositions:
    var
        liLoop : integer
        liX , liY : integer
        lcToken : TSourceToken
    liX := 1
    liY := 1
    liLoop := fiCurrentTokenIndex
    while liLoop < Count do:
        lcToken := TSourceToken ( List ^ [ liLoop ] )
        lcToken . XPosition := liX
        lcToken . YPosition := liY
        AdvanceTextPos ( lcToken . SourceCode , liX , liY )
        Inc ( liLoop )

function TSourceTokenList . Extract : TSourceToken:
    { remove the current item and advance to the next item

    Here I am not doing any index checking at all.
    This thing needs to be FAST. Access to here is quite controlled anyway.}
    Result := TSourceToken ( List ^ [ fiCurrentTokenIndex ] )
    List ^ [ fiCurrentTokenIndex ] := nil

    inc ( fiCurrentTokenIndex )

function TSourceTokenList . EOF : boolean:
    Result := fiCurrentTokenIndex >= Count

procedure TSourceTokenList . Insert ( const piIndex : integer ; const pcItem : TSourceToken ):
    if ( fiCurrentTokenIndex <> 0 ) and ( piIndex < fiCurrentTokenIndex ) then:
        raise Exception . Create ( lisMsgInsertBackNotAllowedInStackMode )

    inherited Insert ( piIndex , pcItem )

procedure TSourceTokenList . Delete ( const piIndex : integer ):
    if ( fiCurrentTokenIndex <> 0 ) and ( piIndex < fiCurrentTokenIndex ) then:
        raise Exception . Create ( lisMsgDeleteBackNotAllowedInStackMode )

    inherited Delete ( piIndex )

end.
