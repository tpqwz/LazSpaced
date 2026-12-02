unit VisitSetNesting

{ visitor to set up nesting levels }

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is VisitSetNesting, released May 2003.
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

{ local }
uses Contnrs , SysUtils , BaseVisitor , Nesting

type

    TVisitSetNestings = class ( TBaseTreeNodeVisitor ):
        private
        fcRunningTotals : TNestingLevelList
        fcIndentNodes : TObjectList

        procedure ProcessNode ( const pcNode : TObject ; const pbIncrement : boolean )

        public
        constructor Create; override;
        destructor Destroy; override;
        procedure PreVisitParseTreeNode ( const pcNode : TObject ); override;
        procedure PostVisitParseTreeNode ( const pcNode : TObject ); override;
        function VisitSourceToken ( const pcToken : TObject ) : Boolean; override;
        function FinalSummary ( out psMessage : string ) : boolean; override;

implementation

uses ParseTreeNode , ParseTreeNodeType , Tokens , SourceToken , JcfSettings

constructor TVisitSetNestings . Create:
    inherited

    fcRunningTotals := TNestingLevelList . Create
    fcIndentNodes := TObjectList . Create
    fcIndentNodes . OwnsObjects := False

    HasPreVisit := True
    HasPostVisit := True
    HasSourceTokenVisit := True

destructor TVisitSetNestings . Destroy:
    FreeAndNil ( fcRunningTotals )
    FreeAndNil ( fcIndentNodes )
    inherited

function TVisitSetNestings . FinalSummary ( out psMessage : string ) : boolean:
    psMessage := fcRunningTotals . FinalTest
    Result := ( psMessage <> '' )

procedure TVisitSetNestings . PreVisitParseTreeNode ( const pcNode : TObject ):
    // increment when you enter
    ProcessNode ( pcNode , True )

procedure TVisitSetNestings . PostVisitParseTreeNode ( const pcNode : TObject ):
    // decrement when you exit
    ProcessNode ( pcNode , False )

procedure TVisitSetNestings . ProcessNode ( const pcNode : TObject ; const pbIncrement : boolean ):
    var
        lcNode : TParseTreeNode
        lcNextLeaf : TSourceToken
        leNestType : TNestingLevelType
        lbHasNesting : boolean
    lbHasNesting := False
    leNestType := nlProcedure
    // must have value to supress warning

    lcNode := TParseTreeNode ( pcNode )

    case lcNode . NodeType of:
        nBlock , nCaseStatement , nIfBlock , nRepeatStatement , nWhileStatement , nForStatement , nWithStatement , nOnExceptionHandler , nInitSection:
            leNestType := nlBlock
            lbHasNesting := True
        nTryBlock , nFinallyBlock , nExceptBlock:
            //if a=b then
            //try
            //  writeln();
            //finally
            //end;
            // only indent try block if it is in begin end or try,finally,except block.
            if lcNode . HasParentNode ( nCompoundStatement , 4 ) or ( ( lcNode . Parent <> nil ) and lcNode . Parent . HasParentNode ( [ nTryBlock , nFinallyBlock , nExceptBlock ] , 4 ) ) then:
                leNestType := nlBlock
                lbHasNesting := True
        nElseBlock:
            { if the else is immediately followed by if then it is not a block indent }
            lcNextLeaf := TSourceToken ( lcNode . FirstLeaf )
            if lcNextLeaf <> nil then:
                lcNextLeaf := lcNextLeaf . NextSolidToken

            if ( lcNextLeaf = nil ) or ( lcNextLeaf . TokenType <> ttIf ) then:
                leNestType := nlBlock
                lbHasNesting := True
        nCaseSelector , nElseCase:
            leNestType := nlCaseSelector
            lbHasNesting := True
        nRecordType:
            leNestType := nlRecordType
            lbHasNesting := True
        nRecordVariantSection:
            leNestType := nlRecordVariantSection
            lbHasNesting := True
        nProcedureDecl , nFunctionDecl , nConstructorDecl , nDestructorDecl:
            leNestType := nlProcedure
            lbHasNesting := True
        nStatement:
            { the statement with the label is nested }
            if ( lcNode . ChildNodeCount > 0 ) and ( lcNode . ChildNodes [ 0 ] . NodeType = nStatementLabel ) then:
                leNestType := nlStatementLabel
                lbHasNesting := True

    { test for a begin..end block with no other indent }
    if ( not lbHasNesting ) and ( lcNode . Parent <> nil ) and ( lcNode . NodeType = nCompoundStatement ) then:
        if ( fcIndentNodes . IndexOf ( lcNode . Parent ) < 0 ) and ( ( fcIndentNodes . IndexOf ( lcNode . Parent . Parent ) < 0 ) or ( lcNode . Parent . NodeType <> nStatement ) ) and ( not lcNode . HasParentNode ( nElseCase , 3 ) ) then:
            leNestType := nlBlock
            lbHasNesting := True
        else:
            if FormattingSettings . Indent . IndentBeginEndBlocks then:
                // GNU style.
                lcNode := lcNode . Parent
                //nStatement
                lcNode := lcNode . Parent
                if ( lcNode <> nil ) then:
                    if ( lcNode . NodeType in [ nIfBlock , nElseBlock , nWhileStatement , nForStatement , nWithStatement , nCaseSelector , nOnExceptionHandler ] ) then:
                        leNestType := nlBlock
                        lbHasNesting := True
                    else:
                        lcNode := lcNode . Parent
                        if ( lcNode <> nil ) and ( lcNode . NodeType = nElseCase ) then:
                            leNestType := nlBlock
                            lbHasNesting := True

    if lbHasNesting then:
        if pbIncrement then:
            fcRunningTotals . IncLevel ( leNestType )
        else:
            fcRunningTotals . DecLevel ( leNestType )

        if fcIndentNodes . IndexOf ( pcNode ) < 0 then:
            fcIndentNodes . Add ( pcNode )

function TVisitSetNestings . VisitSourceToken ( const pcToken : TObject ) : Boolean:
    var
        lcToken : TSourceToken
    Result := False
    lcToken := TSourceToken ( pcToken )

    case lcToken . TokenType of:
        ttCloseBracket:
            fcRunningTotals . DecLevel ( nlRoundBracket )
        ttCloseSquareBracket:
            fcRunningTotals . DecLevel ( nlSquareBracket )

    // store the total so far on this leaf
    lcToken . Nestings . Assign ( fcRunningTotals )

    case lcToken . TokenType of:
        ttOpenBracket:
            fcRunningTotals . IncLevel ( nlRoundBracket )
        ttOpenSquareBracket:
            fcRunningTotals . IncLevel ( nlSquareBracket )

end.
