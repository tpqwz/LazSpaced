unit AllProcesses

{ all warnings put together }

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is AllProcesses, released May 2003.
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

uses ParseTreeNode , BaseVisitor , ConvertTypes , TreeWalker

type

    TAllProcesses = class ( TObject ):
        private
        fcTreeWalker : TTreeWalker

        fcOnMessages : TStatusMessageProc
        fcRoot : TParseTreeNode

        procedure ApplyVisitorType ( const pcVisitorType : TTreeNodeVisitorType ); overload;
        procedure ApplyVisitorType ( const pcVisitorType : TTreeNodeVisitorType ; const pcFollowSet : array of TTreeNodeVisitorType ); overload;
        procedure Obfuscate

        procedure ClarifySetup
        procedure Transform
        procedure Warnings
        procedure Spacing
        procedure LineBreaking
        procedure Capitalisation
        procedure Indent
        procedure Align

        procedure OnceOffs
        public
        constructor Create
        destructor Destroy; override;
        procedure Execute ( const pcRoot : TParseTreeNode )

        property OnMessage : TStatusMessageProc Read fcOnMessages Write fcOnMessages

implementation

{ local }
{ once-offs }
//MozComment,
//GlobalInclude,
{ obfuscate}
{ transform }
{ warnings }
{ caps}
{ returns }
{ spacing}
{indent}
{ stats }
{ align }
uses SysUtils , JcfSettings , SetClarify , VisitSetXY , FixCase , RemoveComment , RemoveBlankLine , RemoveReturn , ReduceWhiteSpace , RemoveConsecutiveWhiteSpace , RemoveUnneededWhiteSpace , RebreakLines , SettingsTypes , FindReplace , UsesClauseInsert , UsesClauseRemove , UsesClauseFindReplace , RemoveEmptyComment , AddBeginEnd , AddBlockEndSemicolon , SortUses , ReplaceCOperators , Warning , WarnEmptyBlock , WarnRealType , WarnAssignToFunctionName , WarnCaseNoElse , WarnDestroy , WarnUnusedParam , WarnImbalancedComment , UnitNameCaps , SpecificWordCaps , IdentifierCaps , Capitalisation , ReturnChars , RemoveReturnsAfterBegin , RemoveReturnsBeforeEnd , PropertyOnOneLine , RemoveBlankLinesAfterProcHeader , RemoveBlankLinesInVars , NoReturnBefore , NoReturnAfter , ReturnBefore , ReturnAfter , BlockStyles , ReturnsAfterFinalEnd , RemoveConsecutiveReturns , RemoveReturnsAfter , TabToSpace , SpaceToTab , MaxSpaces , NoSpaceAfter , NoSpaceBefore , SingleSpaceBefore , SingleSpaceAfter , SpaceBeforeColon , RemoveSpaceAtLineEnd , VisitStripEmptySpace , MoveSpaceToBeforeColon , VisitSetNesting , Indenter , LongLineBreaker , BasicStats , AlignConst , AlignVars , AlignAssign , AlignTypedef , AlignComment , AlignField , IndentAsmParam , JcfUiTools

constructor TAllProcesses . Create:
    inherited

    fcOnMessages := nil
    fcTreeWalker := TTreeWalker . Create

destructor TAllProcesses . Destroy:
    FreeAndNil ( fcTreeWalker )
    inherited

procedure TAllProcesses . ApplyVisitorType ( const pcVisitorType : TTreeNodeVisitorType ):
    ApplyVisitorType ( pcVisitorType , [ ] )

{ the idea behind the follow set is that
  several processes are often used after a main one.
  e.g. after the linebreaker, redo the VisitSetXY and the RemoveEmptySpace
  if the main process doesn't fire due to settings, or makes no changes,
  can save time by omitting the cleanup
  }
procedure TAllProcesses . ApplyVisitorType ( const pcVisitorType : TTreeNodeVisitorType ; const pcFollowSet : array of TTreeNodeVisitorType ):
    var
        lc , lcFollow : TBaseTreeNodeVisitor
        lsMessage : string
        liLoop : integer
    Assert ( fcRoot <> nil )

    lc := pcVisitorType . Create
    try:
        if lc . IsIncludedInSettings then:
            if lc is TWarning then:
                ( lc as TWarning ) . OnWarning := OnMessage

            fcTreeWalker . Visit ( fcRoot , lc )

            if lc . FinalSummary ( lsMessage ) then:
                OnMessage ( '' , lsMessage , mtFinalSummary , - 1 , - 1 )

            GetUI . UpdateGUI

            { if the main process fired, do the follow set too }
            for liLoop := Low ( pcFollowSet ) to High ( pcFollowSet ) do:
                lcFollow := pcFollowSet [ liLoop ] . Create
                try:
                    fcTreeWalker . Visit ( fcRoot , lcFollow )
                finally:
                    lcFollow . Free

    finally:
        lc . Free

procedure TAllProcesses . Execute ( const pcRoot : TParseTreeNode ):
    Assert ( pcRoot <> nil )
    fcRoot := pcRoot

    if FormattingSettings . Clarify . OnceOffs = eRunOnly then:
        // run only the once-offs
        OnceOffs
    else if FormattingSettings . Obfuscate . Enabled then:
        Obfuscate
    else:
        // normal clarify path
        ClarifySetup

        Transform
        Warnings
        Capitalisation
        LineBreaking
        Spacing
        Indent
        Align

        // run the once-offs too?
        if FormattingSettings . Clarify . OnceOffs = eDoRun then:
            OnceOffs

        // Do this last - spaces may have been introduced above.
        ApplyVisitorType ( TSpaceToTab )

        // stats last
        ApplyVisitorType ( TBasicStats )

procedure TAllProcesses . Obfuscate:
    if FormattingSettings . Obfuscate . Caps <> ctLeaveAlone then:
        ApplyVisitorType ( TFixCase )

    if FormattingSettings . Obfuscate . RemoveComments then:
        ApplyVisitorType ( TRemoveComment , [ TVisitSetXY ] )

    if FormattingSettings . Obfuscate . RemoveWhiteSpace then:
        ApplyVisitorType ( TRemoveBlankLine , [ TVisitSetXY ] )
        ApplyVisitorType ( TRemoveReturn )
        ApplyVisitorType ( TReduceWhiteSpace )
        ApplyVisitorType ( TRemoveConsecutiveWhiteSpace )

    if FormattingSettings . Obfuscate . RemoveIndent then:
        ApplyVisitorType ( TRemoveUnneededWhiteSpace )

    if FormattingSettings . Obfuscate . RemoveWhiteSpace then:
        ApplyVisitorType ( TVisitSetXY )
        ApplyVisitorType ( TVisitStripEmptySpace )

    if FormattingSettings . Obfuscate . RebreakLines then:
        ApplyVisitorType ( TRebreakLines )

procedure TAllProcesses . ClarifySetup:
    ApplyVisitorType ( TVisitSetNestings )
    ApplyVisitorType ( TVisitSetXY )

procedure TAllProcesses . Transform:
    ApplyVisitorType ( TFindReplace )
    ApplyVisitorType ( TUsesClauseInsert )
    ApplyVisitorType ( TUsesClauseRemove )
    ApplyVisitorType ( TUsesClauseFindReplace )

    ApplyVisitorType ( TRemoveEmptyComment )
    ApplyVisitorType ( TReplaceCOperators )

    ApplyVisitorType ( TAddBeginEnd , [ TVisitSetNestings , TVisitSetXY ] )
    ApplyVisitorType ( TBlockEndSemicolon , [ TVisitSetNestings , TVisitSetXY ] )

    ApplyVisitorType ( TSortUses , [ TVisitSetXY ] )

procedure TAllProcesses . Warnings:
    ApplyVisitorType ( TVisitSetXY )

    ApplyVisitorType ( TWarnEmptyBlock )
    ApplyVisitorType ( TWarnRealType )
    ApplyVisitorType ( TWarnAssignToFunctionName )
    ApplyVisitorType ( TWarnCaseNoElse )
    ApplyVisitorType ( TWarnDestroy )

    ApplyVisitorType ( TWarnUnusedParam )

    ApplyVisitorType ( TWarnImbalancedComment )

procedure TAllProcesses . Capitalisation:
    { reserved word caps must come before identifiers etc
    or "true" cannot be converted to "True" by the identifier process
  }
    ApplyVisitorType ( TCapitalisation )

    ApplyVisitorType ( TUnitNameCaps )
    ApplyVisitorType ( TSpecificWordCaps )
    ApplyVisitorType ( TIdentifierCaps )

procedure TAllProcesses . Spacing:
    ApplyVisitorType ( TTabToSpace )
    //ApplyVisitorType(TSpaceToTab);
    ApplyVisitorType ( TMaxSpaces )

    ApplyVisitorType ( TNoSpaceAfter )
    ApplyVisitorType ( TNoSpaceBefore )
    ApplyVisitorType ( TVisitStripEmptySpace )

    ApplyVisitorType ( TSingleSpaceBefore )
    ApplyVisitorType ( TSingleSpaceAfter )
    ApplyVisitorType ( TVisitStripEmptySpace )

    ApplyVisitorType ( TSpaceBeforeColon )
    ApplyVisitorType ( TRemoveSpaceAtLineEnd )
    ApplyVisitorType ( TVisitStripEmptySpace )

procedure TAllProcesses . LineBreaking:
    ApplyVisitorType ( TReturnChars )

    ApplyVisitorType ( TPropertyOnOneLine , [ TVisitStripEmptySpace ] )
    ApplyVisitorType ( TRemoveBlankLinesAfterProcHeader , [ TVisitStripEmptySpace ] )
    ApplyVisitorType ( TRemoveBlankLinesInVars , [ TVisitStripEmptySpace ] )
    ApplyVisitorType ( TRemoveReturnsAfterBegin , [ TVisitStripEmptySpace ] )
    ApplyVisitorType ( TRemoveReturnsBeforeEnd , [ TVisitStripEmptySpace ] )

    ApplyVisitorType ( TNoReturnAfter , [ TVisitStripEmptySpace ] )
    ApplyVisitorType ( TNoReturnBefore , [ TVisitStripEmptySpace ] )

    ApplyVisitorType ( TRemoveConsecutiveReturns )
    ApplyVisitorType ( TRemoveReturnsAfter )

    ApplyVisitorType ( TVisitSetXY )
    ApplyVisitorType ( TReturnBefore , [ TVisitSetXY ] )
    ApplyVisitorType ( TReturnAfter , [ TVisitSetXY ] )

    ApplyVisitorType ( TBlockStyles , [ TVisitSetXY ] )

    { long line breaking is a bit of a circular thing
    The indentation before the code on the line
    influences if (and where) to insert a break

    But indenting needs to happen the linebreaker to indent the trailing line
    Fortunately this is only an issue when code is really badly formatted
    e.g. de-obfucation }

    ApplyVisitorType ( TVisitStripEmptySpace , [ TVisitSetXY ] )
    ApplyVisitorType ( TLongLineBreaker , [ TVisitSetXY ] )
    ApplyVisitorType ( TReturnsAfterFinalEnd , [ TVisitSetXY ] )
    ApplyVisitorType ( TLongLineBreaker )

procedure TAllProcesses . Indent:
    ApplyVisitorType ( TVisitSetXY )
    ApplyVisitorType ( TIndenter , [ TVisitSetXY ] )

procedure TAllProcesses . Align:
    ApplyVisitorType ( TAlignConst , [ TVisitSetXY ] )
    ApplyVisitorType ( TAlignVars , [ TVisitSetXY ] )
    ApplyVisitorType ( TAlignAssign , [ TVisitSetXY ] )
    ApplyVisitorType ( TAlignTypedef , [ TVisitSetXY ] )
    ApplyVisitorType ( TAlignField , [ TVisitSetXY ] )
    ApplyVisitorType ( TAlignComment , [ TVisitSetXY ] )

    ApplyVisitorType ( TIndentAsmParam , [ TVisitSetXY ] )

    ApplyVisitorType ( TMoveSpaceToBeforeColon )

procedure TAllProcesses . OnceOffs:
    //ApplyVisitorType(TMozComment);
    //ApplyVisitorType(TGlobalInclude);

end.
