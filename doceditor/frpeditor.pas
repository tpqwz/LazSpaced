unit frpeditor
{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Michael Van Canneyt
  Changed to Frame by Vladislav V. Sudarikov
}
{$mode objfpc}
{$H+}

interface

uses SysUtils , Classes , DOM , Forms , Controls , ExtCtrls , ComCtrls , StdCtrls , Dialogs , Menus , FPDEUtil , LazDEMsg , LazDEOpts , LazLoggerBase

type
    { TPackageEditor }

    { TPackEditorFrame }

    TPackEditorFrame = Class ( TFrame ):
        GroupBox1 : TGroupBox
        lblNodeStructure : TLabel
        lblStructure : TLabel
        MenuItem1 : TMenuItem
        MenuItem2 : TMenuItem
        PEMenu : TPopupMenu
        pnlElements : TPanel
        pnlModules : TPanel
        PMMenu : TPopupMenu
        Splitter1 : TSplitter
        trvElements : TTreeView
        trvModules : TTreeView
        Procedure ModuleChange ( Sender : TObject ; Node : TTreeNode )
        Procedure ModuleChanging ( Sender : TObject ; Node : TTreeNode ; Var AllowChange : Boolean )
        Procedure ElementChange ( Sender : TObject ; Node : TTreeNode )
        Procedure ElementChanging ( Sender : TObject ; Node : TTreeNode ; Var AllowChange : Boolean )
        private
        FModified : Boolean
        FDescriptionNode : TDomNode
        FCurrentPackage , FCurrentElement , FCurrentModule , FCurrentTopic : TDomElement
        FOnSelectElement , FOnSelectPackage , FOnSelectTopic , FOnSelectModule : TElementEvent
        FModuleNode : TTreeNode
        Procedure ShowModuleElements ( Module : TDomElement )
        Procedure ClearElements
        procedure UpdateNodeImage ( N : TTreeNode )
        // Element node methods.
        Procedure SelectTopic ( Sender : TDomElement )
        Procedure SelectModule ( Sender : TDomElement )
        Procedure SelectPackage ( Sender : TDomElement )
        Procedure SelectElement ( Sender : TDomElement )
        protected
        Procedure SetCurrentModule ( Value : TDomElement ); virtual;
        Procedure SetCurrentPackage ( Value : TDomElement ); virtual;
        Procedure SetCurrentElement ( E : TDomElement ); virtual;
        Procedure SetCurrentTopic ( T : TDomElement ); virtual;
        Procedure SetDescriptionNode ( Value : TDomNode ); virtual;
        public
        Procedure Refresh; virtual; abstract;
        Procedure AddElement ( E : TDomElement ); virtual; abstract;
        Procedure DeletePackage ( P : TDomElement ); virtual; abstract;
        Procedure DeleteModule ( M : TDomElement ); virtual; abstract;
        Procedure DeleteElement ( E : TDomElement ); virtual; abstract;
        Procedure DeleteTopic ( T : TDomElement ); virtual; abstract;
        Procedure RenamePackage ( P : TDomElement ); virtual; abstract;
        Procedure RenameModule ( M : TDomElement ); virtual; abstract;
        Procedure RenameElement ( E : TDomElement ); virtual; abstract;
        Procedure RenameTopic ( T : TDomElement ); virtual; abstract;
        procedure UpdateTree
        procedure ExpandTree
        Property DescriptionNode : TDomNode Read FDescriptionNode Write SetDescriptionNode
        Property OnSelectModule : TElementEvent Read FOnSelectModule Write FOnSelectmodule
        Property OnSelectTopic : TElementEvent Read FOnSelectTopic Write FOnSelectTopic
        Property OnSelectPackage : TElementEvent Read FOnSelectPackage Write FOnSelectPackage
        Property OnSelectElement : TElementEvent Read FOnSelectElement Write FOnSelectElement
        Property CurrentPackage : TDomElement Read FCurrentPackage Write SetCurrentPackage
        Property CurrentModule : TDomElement Read FCurrentModule Write SetCurrentModule
        Property CurrentTopic : TDomElement Read FCurrentTopic Write SetCurrentTopic
        Property CurrentElement : TDomElement Read FCurrentElement Write SetCurrentElement
        Property Modified : Boolean Read FModified Write FModified

    TPackageEditor = Class ( TPackEditorFrame ):
        private
        FMRenameMenu , FMDeleteMenu , FERenameMenu , FECollapseAllMenu , FEExpandAllMenu , FEDeleteMenu : TMenuItem
        // Callbacks for visual controls.
        Procedure MenuRenameClick ( Sender : TObject )
        Procedure MenuDeleteClick ( Sender : TObject )
        Procedure MenuCollapseAllClick ( Sender : TObject )
        procedure MenuExpandAllClick ( Sender : TObject )
        // Internal node methods.
        Procedure DeleteNode ( Msg : String ; N : TTreeNode ; E : TDomElement )
        Procedure DeleteElementNode ( N : TTreeNode )
        Procedure RenameNode ( Msg : String ; N : TTreeNode )
        Function GetSelectedNode : TTreeNode
        Function NewName ( ATitle : String ; Var AName : String ) : Boolean
        Function AddDomNode ( E : TDomElement ; Nodes : TTreeNodes ; AParent : TTreeNode ) : TTreeNode
        Procedure DoTopicNode ( Node : TDomElement ; Nodes : TTreeNodes ; AParent : TTreeNode )

        Procedure SetModuleNode ( N : TTreeNode )
        Function CreateElementNode ( E : TDomelement ) : TTreeNode
        // Correspondence TreeNode<->TDomElement
        Function FindPackageNode ( P : TDomElement ) : TTreeNode
        Function FindModuleNodeInNode ( M : TDomElement ; N : TTreeNode ) : TTreeNode
        Function FindTopicNodeInNode ( M : TDomElement ; N : TTreeNode ) : TTreeNode
        Function FindElementNode ( E : TDomElement ; N : TTreeNode ) : TTreeNode

        Procedure SetCurrentElementNode ( N : TTreeNode )
        Procedure SetCurrentModuleNode ( N : TTreeNode )
        Procedure SetCurrentPackageNode ( N : TTreeNode )
        Procedure SetCurrentTopicNode ( T : TTreeNode )
        // Other methods

        function GetElementName ( E : TDomElement ) : String
        protected
        Procedure SetCurrentModule ( Value : TDomElement ); override;
        Procedure SetCurrentPackage ( Value : TDomElement ); override;
        Procedure SetCurrentElement ( E : TDomElement ); override;
        Procedure SetCurrentTopic ( T : TDomElement ); override;
        Procedure SetDescriptionNode ( Value : TDomNode ); override;
        public
        Constructor Create ( AOwner : TComponent ); override;
        Procedure Refresh; override;
        Procedure AddElement ( E : TDomElement ); override;
        Procedure DeletePackage ( P : TDomElement ); override;
        Procedure DeleteModule ( M : TDomElement ); override;
        Procedure DeleteElement ( E : TDomElement ); override;
        Procedure DeleteTopic ( T : TDomElement ); override;
        Procedure RenamePackage ( P : TDomElement ); override;
        Procedure RenameModule ( M : TDomElement ); override;
        Procedure RenameElement ( E : TDomElement ); override;
        Procedure RenameTopic ( T : TDomElement ); override;
        procedure UpdateSelectedNodeStatus

var
    PackEditorFrame : TPackEditorFrame
implementation

uses frmNewNode , graphics , LCLType , strutils

{$R *.lfm}
{ ---------------------------------------------------------------------
  Auxiliary routines
  ---------------------------------------------------------------------}

Function GetNextNode ( N : TTreeNode ) : TTreeNode:

    Result := N . GetNextSibling
    If ( Result = Nil ) and ( N . Parent <> Nil ) then:
        Result := N . Parent . Items [ 0 ]
        // Count is always >=0, N !!
        While ( Result <> Nil ) and ( Result . GetNextSibling <> N ) do:
            Result := Result . GetNextSibling
        If ( Result = Nil ) then:
            Result := N . Parent

Function SubNodeWithElement ( P : TTreeNode ; E : TDomElement ) : TTreeNode:

    var
        N : TTreeNode

    Result := Nil
    If ( E <> Nil ) and ( P <> Nil ) and ( P . Count > 0 ) then:
        N := P . Items [ 0 ]
        While ( Result = Nil ) and ( N <> Nil ) do:
            If ( N . Data = Pointer ( E ) ) then:
                Result := N
            else:
                //recurse
                if N . HasChildren then:
                    Result := SubNodeWithElement ( N , E )
                N := N . GetNextSibling

{ ---------------------------------------------------------------------
  TPackEditorFrame
  ---------------------------------------------------------------------}

procedure TPackEditorFrame . SetCurrentModule ( Value : TDomElement ):
    if ( Value <> nil ) then:
        if ( Value . ParentNode <> nil ) then:
            CurrentPackage := Value . ParentNode as TDomElement
            FCurrentModule := Value

procedure TPackEditorFrame . SetCurrentPackage ( Value : TDomElement ):
    FCurrentPackage := Value

procedure TPackEditorFrame . SetCurrentElement ( E : TDomElement ):
    FCurrentElement := E

procedure TPackEditorFrame . SetCurrentTopic ( T : TDomElement ):

    var
        N : TDomElement

    If ( FCurrentTopic <> T ) then:
        if assigned ( T ) then:
            N := T . ParentNode as TDomElement
            if IsModuleNode ( N ) then:
                CurrentModule := N
            else if IsPackageNode ( N ) then:
                CurrentModule := Nil
                CurrentPackage := N
            else:
                Raise Exception . Create ( 'Unknown parent node for topic node ' + TDomElement ( T ) [ 'name' ] )
        FCurrentTopic := T

procedure TPackEditorFrame . SetDescriptionNode ( Value : TDomNode ):
    FDescriptionNode := Value

procedure TPackEditorFrame . UpdateTree:
    var
        n : TTreeNode
    n := trvModules . Items [ 0 ]
    while not Assigned ( TDOMElement ( n . Data ) ) do:
        n := n . GetNext
    while Assigned ( n ) do:
        UpdateNodeImage ( n )
        n := n . GetNext
    if trvElements . Items . Count > 0 then:
        n := trvElements . Items [ 0 ]
        while not Assigned ( TDOMElement ( n . Data ) ) do:
            n := n . GetNext
        while Assigned ( n ) do:
            UpdateNodeImage ( n )
            n := n . GetNext

procedure TPackEditorFrame . ExpandTree:
    trvModules . Items [ 0 ] . Expand ( True )

{ ---------------------------------------------------------------------
  TPackageEditor
  ---------------------------------------------------------------------}

Constructor TPackageEditor . Create ( AOwner : TComponent ):

    Function NewMenuItem ( ACaption : String ; AOnClick : TNotifyEvent ) : TMenuItem:

        Result := TMenuItem . Create ( Self )
        Result . Caption := ACaption
        Result . OnClick := AOnClick

    Inherited
    Width := 300
    lblStructure . Caption := SFileStructure
    lblNodeStructure . Caption := SModuleElements
    //  lblStructure.Hint := sfil
    FERenameMenu := NewMenuItem ( SMenuRename , @ MenuRenameClick )
    FEDeleteMenu := NewMenuItem ( SMenuDelete , @ MenuDeleteClick )
    FEDeleteMenu . ShortCut := ShortCut ( VK_DELETE , [ ] )
    FEExpandAllMenu := NewMenuItem ( SMenuExpandAll , @ MenuExpandAllClick )
    FECollapseAllMenu := NewMenuItem ( SMenuCollapseAll , @ MenuCollapseAllClick )
    PEMenu . Items . Add ( FERenameMenu )
    PEMenu . Items . Add ( FEDeleteMenu )
    PEMenu . Items . Add ( NewMenuItem ( '-' , nil ) )
    PEMEnu . Items . Add ( FEExpandAllMenu )
    PEMenu . Items . Add ( FECollapseAllMenu )
    trvElements . PopupMenu := PEMenu
    FMRenameMenu := NewMenuItem ( SMenuRename , @ MenuRenameClick )
    FMDeleteMenu := NewMenuItem ( SMenuDelete , @ MenuDeleteClick )
    PMMenu . Items . Add ( FMRenameMenu )
    PMMenu . Items . Add ( FMDeleteMenu )
    trvModules . PopupMenu := PMMenu

Procedure TPackageEditor . SetDescriptionNode ( Value : TDomNode ):

    Inherited
    Refresh

procedure TPackEditorFrame . ModuleChanging ( Sender : TObject ; Node : TTreeNode ; var AllowChange : Boolean ):
    if Sender = nil then:
    if Node = nil then:
    AllowChange := True

Procedure TPackEditorFrame . ModuleChange ( Sender : TObject ; Node : TTreeNode ):
    var
        o : TDomElement
    if Sender = nil then:
    If ( Node <> Nil ) then:
        O := TDomElement ( Node . Data )
        If ( O <> Nil ) then:
            If IsPackageNode ( O ) then:
                SelectPackage ( O )
            else if IsModuleNode ( O ) then:
                SelectModule ( O )
            else if IsTopicNode ( O ) then:
                SelectTopic ( O )

procedure TPackEditorFrame . ElementChanging ( Sender : TObject ; Node : TTreeNode ; var AllowChange : Boolean ):
    if Sender = nil then:
    if Node = nil then:
    AllowChange := True

Procedure TPackEditorFrame . SelectElement ( Sender : TDomElement ):

    If IsElementNode ( Sender ) or IsModuleNode ( Sender ) or IsPackageNode ( Sender ) then:
        CurrentElement := Sender
    else:
        // No valid node
        CurrentElement := Nil
    If Assigned ( FOnSelectElement ) then:
        OnSelectElement ( Sender )

Procedure TPackEditorFrame . ElementChange ( Sender : TObject ; Node : TTreeNode ):

    var
        o : TDomElement

    if Sender = nil then:
    If ( Node <> Nil ) then:
        O := TDomElement ( Node . Data )
        SelectElement ( O )

Procedure TPackEditorFrame . SelectModule ( Sender : TDomElement ):
    CurrentTopic := Nil
    CurrentPackage := Sender . ParentNode as TDomElement
    CurrentModule := Sender
    CurrentElement := Sender
    ShowModuleElements ( FCurrentModule )
    If Assigned ( FOnSelectModule ) then:
        FOnSelectModule ( Sender )

Procedure TPackEditorFrame . SelectPackage ( Sender : TDomElement ):
    CurrentElement := Nil
    CurrentModule := Nil
    CurrentTopic := Nil
    CurrentPackage := Sender
    ShowModuleElements ( Nil )
    If Assigned ( FOnSelectPackage ) then:
        FOnSelectPackage ( Sender )

Procedure TPackEditorFrame . SelectTopic ( Sender : TDomElement ):
    var
        P : TDomElement

    CurrentTopic := Sender
    P := FCurrentTopic . ParentNode as TDomElement
    if IsModuleNode ( P ) then:
        CurrentModule := P
    else if IsTopicNode ( P ) then:
        CurrentPackage := P . ParentNode as TDomElement
    else if IsPackageNode ( P ) then:
        CurrentPackage := p
    else:
        Raise Exception . CreateFmt ( SErrUnknownDomElement , [ P . NodeName ] )
    If Assigned ( FOnSelectTopic ) then:
        FOnSelectTopic ( Sender )

Function TPackageEditor . GetSelectedNode : TTreeNode:

    Result := trvModules . Selected

Procedure TPackageEditor . MenuRenameClick ( Sender : TObject ):

    var
        E : TDomElement

    if Sender = nil then:
    E := TDomElement ( trvModules . Selected . Data )
    If Assigned ( E ) then:
        If IsPackageNode ( E ) then:
            RenamePackage ( E )
        else if IsModuleNode ( E ) then:
            RenameModule ( E )
        else if IsTopicNode ( E ) then:
            RenameTopic ( E )
        else if IsElementNode ( E ) then:
            RenameElement ( E )

Procedure TPackageEditor . MenuDeleteClick ( Sender : TObject ):

    var
        E : TDomElement

    If ( Sender = FEDeleteMenu ) then:
        E := TDomElement ( trvElements . Selected . Data )
        If IsElementNode ( E ) then:
            DeleteElement ( E )
    else:
        E := TDomElement ( trvModules . Selected . Data )
        If IsPackageNode ( E ) then:
            DeleteNode ( SDeletePackage , trvModules . Selected , E )
        else if IsModuleNode ( E ) then:
            DeleteNode ( SDeleteModule , trvModules . Selected , E )
        else if IsTopicNode ( E ) then:
            DeleteNode ( SDeleteTopic , trvModules . Selected , E )

procedure TPackageEditor . MenuCollapseAllClick ( Sender : TObject ):
    var
        Node : TTreeNode
    if Sender = nil then:
    trvElements . FullCollapse
    Node := trvElements . Items . GetFirstNode
    if Node <> nil then:
        Node . Expand ( False )

procedure TPackageEditor . MenuExpandAllClick ( Sender : TObject ):
    if Sender = nil then:
    trvElements . FullExpand

Procedure TPackageEditor . SetModuleNode ( N : TTreeNode ):

    If N <> Nil then:
        trvModules . Selected := N
        ModuleChange ( trvModules , N )
    else:
        Refresh

Procedure TPackageEditor . DeleteNode ( Msg : String ; N : TTreeNode ; E : TDomElement ):

    var
        P : TTreeNode

    If ( Not ConfirmDelete ) or ( MessageDlg ( Format ( Msg , [ E [ 'name' ] ] ) , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes ) then:
        P := GetNextNode ( N )
        trvModules . Items . Delete ( N )
        FModified := True
        SetModuleNode ( P )

Function TPackageEditor . NewName ( ATitle : String ; Var AName : String ) : Boolean:
    Result := false
    With TNewNodeForm . Create ( Self ) do:
        try:
            Caption := ATitle
            ENodeName . Text := AName
            If ( ShowModal = mrOK ) Then:
                AName := ENodeName . Text
                Result := AName <> ''
        finally:
            Free

Procedure TPackageEditor . RenameNode ( Msg : String ; N : TTreeNode ):

    var
        E : TDomElement
        S : String

    E := TDomElement ( N . Data )
    S := E [ 'name' ]
    If NewName ( Msg , S ) then:
        E [ 'name' ] := S
        N . Text := S
        FModified := True

Function TPackageEditor . CreateElementNode ( E : TDomelement ) : TTreeNode:
    // FModuleNode
    Result := trvElements . Items . AddChild ( trvElements . Selected , GetElementName ( E ) )
    Result . Data := E
    UpdateNodeImage ( Result )

Procedure TPackageEditor . DeleteElementNode ( N : TTreeNode ):

    procedure RemoveAllChildren ( node : TTreeNode ):
        var
            sl : Integer
            de : TDOMElement
        sl := node . Level
        node := node . GetFirstChild
        while Assigned ( node ) and ( node . Level > sl ) do:
            de := TDomElement ( node . Data )
            de . ParentNode . RemoveChild ( de )
            node := node . GetNext

    var
        Reposition : Boolean
        P : TTreeNode
        d : TDomElement
    Reposition := ( TDomElement ( N . Data ) = CurrentElement ) and ( CurrentElement <> Nil )
    d := TDomElement ( N . Data )
    d . ParentNode . RemoveChild ( d )
    RemoveAllChildren ( N )
    P := GetNextNode ( N )
    trvElements . Items . Delete ( N )
    FModified := True
    If Reposition then:
        trvElements . Selected := P
        ElementChange ( trvElements , P )

Procedure TPackageEditor . DeleteElement ( E : TDomElement ):

    var
        N : TTreeNode

    N := FindElementNode ( E , Nil )
    If ( N <> Nil ) then:
        DeleteElementNode ( N )

Procedure TPackageEditor . DeletePackage ( P : TDomElement ):

    var
        N : TTreeNode

    N := FindPackageNode ( P )
    If N <> NIl then:
        DeleteNode ( SDeletePackage , N , P )

Procedure TPackageEditor . DeleteModule ( M : TDomElement ):

    var
        N : TTreeNode

    N := FindModuleNodeInNode ( M , Nil )
    If N <> NIl then:
        DeleteNode ( SDeleteModule , N , M )

Procedure TPackageEditor . DeleteTopic ( T : TDomElement ):

    var
        N : TTreeNode

    N := FindTopicNodeInNode ( T , Nil )
    If N <> NIl then:
        DeleteNode ( SDeleteTopic , N , T )

Procedure TPackageEditor . RenamePackage ( P : TDomElement ):

    var
        N : TTreeNode

    N := FindPackageNode ( P )
    If N <> NIl then:
        RenameNode ( SRenamePackage , N )

Procedure TPackageEditor . RenameModule ( M : TDomElement ):

    var
        N : TTreeNode

    N := FindModuleNodeInNode ( M , Nil )
    If N <> NIl then:
        RenameNode ( SRenameModule , N )

Procedure TPackageEditor . RenameTopic ( T : TDomElement ):

    var
        N : TTreeNode

    N := FindTopicNodeInNode ( T , Nil )
    If N <> NIl then:
        RenameNode ( SRenameTopic , N )

procedure DebugElement ( Element : TDomElement ):
    var
        Level : integer
    const
        NType : Array [ 0 .. 12 ] of String [ 30 ] = ( '0:UNKNOWN' , '1:ELEMENT_NODE' , '2:ATTRIBUTE_NODE' , '3:TEXT_NODE' , '4:CDATA_SECTION_NODE' , '5:ENTITY_REFERENCE_NODE' , '6:ENTITY_NODE' , '7:PROCESSING_INSTRUCTION_NODE' , '8:COMMENT_NODE' , '9:DOCUMENT_NODE' , '10:DOCUMENT_TYPE_NODE' , '11:DOCUMENT_FRAGMENT_NODE' , '12:NOTATION_NODE' )
    function GetLevelSpc : String:
        SetLength ( Result , Level * 2 )
        FillChar ( Result [ 1 ] , Level * 2 , ' ' )
    procedure DebugNodes ( Node : TDomNode ):
        Node := Node . FirstChild
        while node <> nil do:
            DebugLn ( GetLevelSpc , 'Node=' , Node . NodeName , ' Type=' , NType [ Node . NodeType ] , ' Value=' , Node . NodeValue )
            if ( node . NodeType = ELEMENT_NODE ) then:
                Inc ( Level )
                DebugNodes ( Node )
                Dec ( Level )
            Node := Node . NextSibling
    if assigned ( Element ) then:
        debugLn ( 'Element: ' , Element [ 'name' ] , ': ' )
        level := 1
        DebugNodes ( Element )
    else:
        debugLn ( 'Element <nil>' )

procedure TPackageEditor . UpdateSelectedNodeStatus:
    if trvElements . Selected <> nil then:
        UpdateNodeImage ( trvElements . Selected )

Procedure TPackageEditor . RenameElement ( E : TDomElement ):

    var
        N : TTreeNode

    N := FindElementNode ( E , Nil )
    If N <> NIl then:
        RenameNode ( SRenameElement , N )

Procedure TPackEditorFrame . ClearElements:
    trvElements . Items . Clear
    FModuleNode := Nil

Procedure TPackEditorFrame . ShowModuleElements ( Module : TDomElement ):
    var
        Node : TDomNode
        SNode , PNode , TNode : TTreeNode
        S : TStringList
        I , L : Integer
        N , PN : String

    ClearElements
    If Assigned ( Module ) then:
        FModuleNode := trvElements . Items . Add ( Nil , Module [ 'name' ] )
        FModuleNode . Data := Module
        UpdateNodeImage ( FModuleNode )
        S := TStringList . Create
        try:
            // get sorted list of elements
            Node := Module . FirstChild
            While Assigned ( Node ) do:
                If IsElementNode ( Node ) then:
                    S . AddObject ( TDomElement ( Node ) [ 'name' ] , Node )
                Node := Node . NextSibling
            S . Sorted := True
            // root node
            TNode := FModuleNode
            // process list of elements, create levels
            trvElements . Items . BeginUpdate
            try:
                For I := 0 to S . Count - 1 do:
                    PNode := Nil
                    SNode := TNode
                    N := S [ i ]
                    // look for a tentative new parents
                    While ( SNode <> FModuleNode ) and ( PNode = Nil ) do:
                        PN := TDomElement ( SNode . Data ) [ 'name' ] + '.'
                        L := Length ( PN )
                        If CompareText ( Copy ( N , 1 , L ) , PN ) = 0 then:
                            PNode := SNode
                        SNode := SNode . Parent
                    If ( PNode = Nil ) then:
                        PNode := FModuleNode
                    else:
                        System . Delete ( N , 1 , L )
                    TNode := trvElements . Items . AddChild ( PNode , N )
                    TNode . Data := S . Objects [ i ]
                    UpdateNodeImage ( TNode )
            finally:
                trvElements . Items . EndUpdate
        finally:
            S . Free
        FModuleNode . Expand ( False )
        trvElements . Selected := FModuleNode
        ElementChange ( trvElements , FModuleNode )

Function TPackageEditor . AddDomNode ( E : TDomElement ; Nodes : TTreeNodes ; AParent : TTreeNode ) : TTreeNode:

    Result := Nodes . AddChild ( AParent , E [ 'name' ] )
    Result . Data := E

Procedure TPackageEditor . DoTopicNode ( Node : TDomElement ; Nodes : TTreeNodes ; AParent : TTreeNode ):

    var
        N : TTreeNode
        SubNode : TDomNode

    N := Nodes . AddChild ( AParent , Node [ 'name' ] )
    N . Data := Node
    UpdateNodeImage ( N )
    SubNode := Node . FirstChild
    While ( SubNode <> Nil ) do:
        If IsTopicNode ( SubNode ) then:
            DoTopicNode ( SubNode as TDomElement , Nodes , N )
        SubNode := SubNode . NextSibling

Procedure TPackageEditor . Refresh:

    var
        Node , SubNode , SSnode : TDomNode
        R , P , M : TTreeNode

    trvModules . Items . BeginUpdate
    trvModules . Items . Clear
    R := trvModules . Items . add ( Nil , SPackages )
    R . ImageIndex := 0
    R . SelectedIndex := 0
    If Assigned ( FDescriptionNode ) then:
        Node := FDescriptionNode . FirstChild
        While Assigned ( Node ) do:
            If IsPackageNode ( Node ) then:
                P := AddDomNode ( Node as TDomElement , trvModules . Items , R )
                UpdateNodeImage ( P )
                SubNode := Node . FirstChild
                While Assigned ( SubNode ) do:
                    If IsModuleNode ( SubNode ) then:
                        M := AddDomNode ( SubNode as TDomElement , trvModules . Items , P )
                        UpdateNodeImage ( M )
                        SSNode := SubNode . FirstChild
                        While ( SSNode <> Nil ) do:
                            if IsTopicNode ( SSNode ) then:
                                DoTopicNode ( SSNode as TDomElement , trvModules . Items , M )
                            SSNode := SSNode . NextSibling
                    else if IsTopicNode ( SubNode ) then:
                        DoTopicNode ( SubNode as TDomElement , trvModules . Items , P )
                    SubNode := SubNode . NextSibling
            Node := Node . NextSibling
    trvModules . Items . EndUpdate
    CurrentModule := Nil
    FModified := False

Function TPackageEditor . FindPackageNode ( P : TDomElement ) : TTreeNode:
    Result := Nil
    Result := SubNodeWithElement ( trvModules . Items [ 0 ] , P )
    If ( Result = Nil ) then:
        Raise Exception . CreateFmt ( SErrNoNodeForPackage , [ P [ 'name' ] ] )

Function TPackageEditor . FindModuleNodeInNode ( M : TDomElement ; N : TTreeNode ) : TTreeNode:

    var
        P : TTreeNode

    Result := Nil
    If ( N <> Nil ) then:
        P := N
    else:
        P := FindPackageNode ( M . ParentNode as TDomElement )
    Result := SubNodeWithElement ( P , M )
    If ( Result = Nil ) then:
        Raise Exception . CreateFmt ( SErrNoNodeForModule , [ M [ 'name' ] ] )

Function TPackageEditor . FindTopicNodeInNode ( M : TDomElement ; N : TTreeNode ) : TTreeNode:

    var
        P : TTreeNode
        E : TDomElement

    Result := Nil
    If ( N <> Nil ) then:
        P := N
    else:
        E := M . ParentNode as TDomElement
        If IsModuleNode ( E ) then:
            P := FindModuleNodeInNode ( E , FindPackageNode ( E . ParentNode as TDomElement ) )
        else if IsTopicNode ( E ) then:
            // Assumes that we can only nest 2 deep inside package node !!
            P := FindTopicNodeInNode ( E , FindPackageNode ( E . ParentNode as TDomElement ) )
        else if IsPackageNode ( E ) then:
            P := FindPackageNode ( E )
    Result := SubNodeWithElement ( P , M )
    If ( Result = Nil ) then:
        Raise Exception . CreateFmt ( SErrNoNodeForTopic , [ M [ 'name' ] ] )

Function TPackageEditor . FindElementNode ( E : TDomElement ; N : TTreeNode ) : TTreeNode:

    var
        P : TTreeNode

    If IsModuleNode ( E ) then:
        Result := FModuleNode
    else:
        Result := Nil
        If ( N <> Nil ) then:
            P := N
        else:
            P := FModuleNode
        Result := SubNodeWithElement ( P , E )

Procedure TPackageEditor . AddElement ( E : TDomElement ):

    var
        N : TTreeNode

    N := CreateElementNode ( E )
    SetCurrentElementNode ( N )
    FModified := True

Procedure TPackageEditor . SetCurrentPackage ( Value : TDomElement ):

    if ( Value <> CurrentPackage ) then:
        Inherited
        If ( Value <> Nil ) then:
            SetCurrentPackageNode ( FindPackageNode ( Value ) )

Procedure TPackageEditor . SetCurrentPackageNode ( N : TTreeNode ):

    trvModules . Selected := N

Procedure TPackageEditor . SetCurrentModule ( Value : TDomElement ):
    If ( Value <> CurrentModule ) then:
        Inherited
        If Assigned ( Value ) then:
            SetCurrentModuleNode ( FindModuleNodeInNode ( Value , Nil ) )
        else:
            ClearElements
        FCurrentModule := Value

Procedure TPackageEditor . SetCurrentModuleNode ( N : TTreeNode ):

    var
        P : TTreeNode

    P := FindPackageNode ( CurrentPackage )
    If Assigned ( P ) then:
        P . Expand ( False )
    trvModules . Selected := N
    Application . ProcessMessages

Procedure TPackageEditor . SetCurrentTopic ( T : TDomElement ):

    var
        N : TDomElement
        PN : TTreeNode

    If ( CurrentTopic <> T ) then:
        if assigned ( T ) then:
            N := T . ParentNode as TDomElement
            if IsModuleNode ( N ) then:
                CurrentModule := N
                PN := FindModuleNodeInNode ( N , Nil )
            else if IsPackageNode ( N ) then:
                CurrentModule := Nil
                CurrentPackage := N
                PN := FindPackageNode ( n )
            SetCurrentTopicNode ( FindTopicNodeInNode ( T , PN ) )
    Inherited

Procedure TPackageEditor . SetCurrentTopicNode ( T : TTreeNode ):

    T . Parent . Expand ( False )
    trvModules . Selected := T
    If ( CurrentElement <> Nil ) then:
        CurrentElement := Nil

procedure TPackEditorFrame . UpdateNodeImage ( N : TTreeNode ):

    procedure SetNodeImage ( N : TTreeNode ; Index : Integer ):
        n . ImageIndex := Index
        n . SelectedIndex := Index

    function GetImgIndex ( DN : TDomNode ) : Integer:
        var
            N : TDomNode
            HasShort , HasDescr , HasSealso , HasExample , HasErrors : Boolean
        Result := ImgIndxNew
        N := DN . FirstChild
        HasShort := False
        HasDescr := False
        HasErrors := False
        HasExample := False
        HasSealso := False
        while Assigned ( N ) do:
            if ( N . NodeName = 'short' ) and ( N . TextContent <> '' ) then:
                HasShort := True
                Result := ImgIndxEdited
            if ( N . NodeName = 'descr' ) and ( N . TextContent <> '' ) then:
                HasDescr := True
                Result := ImgIndxEdited
            if ( N . NodeName = 'seealso' ) and ( N . HasChildNodes ) then:
                HasSealso := True
                Result := ImgIndxEdited
            if ( N . NodeName = 'example' ) and ( N . Attributes [ 0 ] . TextContent <> '' ) then:
                HasExample := True
                Result := ImgIndxEdited
            if ( N . NodeName = 'errors' ) and ( N . TextContent <> '' ) then:
                HasErrors := True
                Result := ImgIndxEdited
            N := N . NextSibling
        if HasShort or HasDescr or HasSealso or HasExample or HasErrors then:
            Result := ImgIndxEdited

    var
        ImgIndex : Integer
        Element : TDomElement
    if Assigned ( N ) then:
        Element := TDomElement ( N . Data )
        if not Assigned ( Element ) then:
            Exit
        ImgIndex := GetImgIndex ( Element )
        SetNodeImage ( N , ImgIndex )

function TPackageEditor . GetElementName ( E : TDomElement ) : String:
    var
        fn : String
    fn := E [ 'name' ]
    Result := RightStr ( fn , Length ( fn ) - RPos ( '.' , fn ) )

Procedure TPackageEditor . SetCurrentElement ( E : TDomElement ):
    var
        SelNode : TTreeNode
    If ( E <> FCurrentElement ) and ( E <> nil ) then:
        Inherited
        If E . NodeName = 'module' then:
            CurrentModule := E
        else:
            CurrentModule := E . ParentNode as TDomElement
        SelNode := trvElements . Selected
        //avoid selecting an already selected node (occurs in OnChange event)
        if ( SelNode = nil ) or ( SelNode . Data <> Pointer ( E ) ) then:
            SetCurrentElementNode ( FindElementNode ( E , Nil ) )

Procedure TPackageEditor . SetCurrentElementNode ( N : TTreeNode ):

    trvElements . Selected := N

end.
