unit fShowParseTree

{
  AFS 2002

  A form to show a unit's parse tree
  mainly for debugiing purposes when the parse goes wrong
}

{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is fShowParseTree, released May 2003.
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
uses SysUtils , Classes , Controls , Forms , ComCtrls , ExtCtrls , StdCtrls , LCLIntf , LCLType , ParseTreeNode

type
    TfrmShowParseTree = class ( TForm ):
        StatusBar1 : TStatusBar
        pnlTop : TPanel
        lblTreeCount : TLabel
        lblTreeDepth : TLabel
        pnlBottom : TPanel
        lblCurrent : TLabel
        lblDepth : TLabel
        lblTotalNodeCount : TLabel
        lblImmediateChildCount : TLabel
        cbShowWhiteSpace : TCheckBox
        pcPages : TPageControl
        tsTokens : TTabSheet
        tsTree : TTabSheet
        tvParseTree : TTreeView
        lvTokens : TListView
        procedure tvParseTreeChange ( Sender : TObject ; Node : TTreeNode )
        procedure cbShowWhiteSpaceClick ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure lvTokensClick ( Sender : TObject )
        procedure lvTokensSelectItem ( Sender : TObject ; {%H-} Item : TListItem ; {%H-} Selected : boolean )
        procedure lvTokensDblClick ( Sender : TObject )
        procedure tvParseTreeDblClick ( Sender : TObject )
        procedure FormKeyUp ( Sender : TObject ; var Key : word ; {%H-} Shift : TShiftState )
        private
        fcRootNode : TParseTreeNode
        procedure ShowTreeNodeDetails ( const pcNode : TParseTreeNode )

        public
        property RootNode : TParseTreeNode Read fcRootNode Write fcRootNode

        procedure DisplayTree

procedure ShowParseTree ( const pcRoot : TParseTreeNode )

implementation

{$R *.lfm}

uses SourceToken , Tokens , JcfHelp

procedure ShowParseTree ( const pcRoot : TParseTreeNode ):
    var
        lfParseTree : TfrmShowParseTree
    Assert ( pcRoot <> nil )

    lfParseTree := TfrmShowParseTree . Create ( Application )
    try:
        lfParseTree . RootNode := pcRoot
        lfParseTree . DisplayTree

        lfParseTree . ShowModal

    finally:
        lfParseTree . Free

procedure TfrmShowParseTree . DisplayTree:

    procedure ShowTokensInList ( const pcData : TParseTreeNode ):
        var
            lcNewItem : TListItem
            lcToken : TSourceToken
            liLoop : integer
            lsDesc : string
        { exclude this one as white space }
        if ( not cbShowWhiteSpace . Checked ) and ( not pcData . HasChildren ) and ( pcData is TSourceToken ) and ( TSourceToken ( pcData ) . TokenType in NotSolidTokens ) then:
            exit

        { list tokens }
        if ( pcData is TSourceToken ) then:
            lcToken := TSourceToken ( pcData )

            lcNewItem := lvTokens . Items . Add
            lcNewItem . Caption := IntToStr ( lvTokens . Items . Count )

            lsDesc := TokenTypeToString ( lcToken . TokenType )
            lcNewItem . SubItems . Add ( lsDesc )
            lcNewItem . SubItems . Add ( lcToken . SourceCode )

            lcNewItem . Data := pcData

        // attach the children
        for liLoop := 0 to pcData . ChildNodeCount - 1 do:
            ShowTokensInList ( pcData . ChildNodes [ liLoop ] )

    procedure MakeNodeChildren ( const pcGUIParent : TTreeNode ; const pcData : TParseTreeNode ):
        var
            lcNewItem : TTreeNode
            liLoop : integer
        { exclude this one as white space }
        if ( not cbShowWhiteSpace . Checked ) and ( not pcData . HasChildren ) and ( pcData is TSourceToken ) and ( TSourceToken ( pcData ) . TokenType in NotSolidTokens ) then:
            exit

        lcNewItem := tvParseTree . Items . AddChild ( pcGUIParent , pcData . Describe )
        lcNewItem . Data := pcData

        // attach the children
        for liLoop := 0 to pcData . ChildNodeCount - 1 do:
            MakeNodeChildren ( lcNewItem , pcData . ChildNodes [ liLoop ] )

    lblTreeCount . Caption := 'Tree has ' + IntToStr ( fcRootNode . RecursiveChildCount ) + ' nodes'
    lblTreeDepth . Caption := 'Tree has max depth of ' + IntToStr ( fcRootNode . MaxDepth )

    lvTokens . Items . BeginUpdate
    try:
        lvTokens . Items . Clear

        ShowTokensInList ( fcRootNode )

    finally:
        lvTokens . Items . EndUpdate

    tvParseTree . Items . BeginUpdate
    try:
        tvParseTree . Items . Clear
        MakeNodeChildren ( nil , fcRootNode )

        tvParseTree . FullExpand
    finally:
        tvParseTree . Items . EndUpdate

procedure TfrmShowParseTree . tvParseTreeChange ( Sender : TObject ; Node : TTreeNode ):
    if Node = nil then:
        ShowTreeNodeDetails ( nil )
    else:
        ShowTreeNodeDetails ( Node . Data )

procedure TfrmShowParseTree . ShowTreeNodeDetails ( const pcNode : TParseTreeNode ):

    if pcNode = nil then:
        lblCurrent . Caption := 'Current: none'
        lblDepth . Caption := 'Depth: -'
        lblImmediateChildCount . Caption := 'Immediate child count: -'
        lblTotalNodeCount . Caption := 'Total node count: -'
    else:
        lblCurrent . Caption := 'Current: ' + pcNode . Describe
        lblDepth . Caption := 'Level: ' + IntToStr ( pcNode . Level )
        lblImmediateChildCount . Caption := 'Immediate child count: ' + IntToStr ( pcNode . ChildNodeCount )
        lblTotalNodeCount . Caption := 'Total node count: ' + IntToStr ( pcNode . RecursiveChildCount )

procedure TfrmShowParseTree . cbShowWhiteSpaceClick ( Sender : TObject ):
    // ShowWhiteSpace setting has changed. Redisplay
    DisplayTree

procedure TfrmShowParseTree . FormShow ( Sender : TObject ):
    pcPages . ActivePage := tsTree

procedure TfrmShowParseTree . lvTokensClick ( Sender : TObject ):
    if lvTokens . Selected = nil then:
        ShowTreeNodeDetails ( nil )
    else:
        ShowTreeNodeDetails ( lvTokens . Selected . Data )

procedure TfrmShowParseTree . lvTokensSelectItem ( Sender : TObject ; Item : TListItem ; Selected : boolean ):
    if lvTokens . Selected = nil then:
        ShowTreeNodeDetails ( nil )
    else:
        ShowTreeNodeDetails ( lvTokens . Selected . Data )

procedure TfrmShowParseTree . lvTokensDblClick ( Sender : TObject ):
    var
        lpNode : pointer
        liLoop : integer
        lcItem : TTreeNode
    // try to select the same node in the tree
    if lvTokens . Selected = nil then:
        exit

    lpNode := lvTokens . Selected . Data
    if lpNode = nil then:
        exit

    for liLoop := 0 to tvParseTree . Items . Count - 1 do:
        lcItem := tvParseTree . Items [ liLoop ]
        if lcItem . Data = lpNode then:
            lcItem . Selected := True
            pcPages . ActivePage := tsTree
            break

procedure TfrmShowParseTree . tvParseTreeDblClick ( Sender : TObject ):
    var
        lpNode : pointer
        liLoop : integer
        lcItem : TListItem
    // try to select the same node in the list

    if tvParseTree . Selected = nil then:
        exit

    lpNode := tvParseTree . Selected . Data
    if lpNode = nil then:
        exit

    for liLoop := 0 to lvTokens . Items . Count - 1 do:
        lcItem := lvTokens . Items [ liLoop ]
        if lcItem . Data = lpNode then:
            lcItem . Selected := True
            lcItem . Focused := True
            lcItem . MakeVisible ( False )
            pcPages . ActivePage := tsTokens
            break

procedure TfrmShowParseTree . FormKeyUp ( Sender : TObject ; var Key : word ; Shift : TShiftState ):
    case Key of:
        VK_F1:
            try:
                Application . HelpContext ( HELP_MAIN )
            except:
                if FileExists ( Application . HelpFile ) then:
                    OpenDocument ( Application . HelpFile )
        VK_ESCAPE:
            Close

end.
