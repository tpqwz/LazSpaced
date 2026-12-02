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

  Page editor. Edits 1 file. A page editor exists of a package editor
  and an element editor, joined on a panel with a splitter between them.
  
  It is built modular, in 3 pieces.
  - Package editor.  Edits structure of the documentation file.
  - Element editor.  Edits 1 element node in the documentation file.
  - EditorPage.      Combines the above two to one visual element.
  
  The package editor is mainly concerned with structure of the file in
  terms of packages/topic/module/element. All things which are concerned
  with structure are shunted to the package editor. In turn, the package
  editor has a series of event handlers in order to react on changes.
  
  The element editor edits 1 element. It can handle the following tags:
  short/descr/errors/seealso/example

  There is no direct interaction between the package editor and the element
  editor. This allows changing either of them without needing to change the other.
  The page editor handles all communication between the two.
  
  This allows one to implement several editors. One could also implement the
  editor page so it is split horizontal, whatever.

}
unit pgEditor

{$mode objfpc}
{$h+}

interface

uses SysUtils , Classes , dom , xmlread , xmlwrite , Forms , Controls , ExtCtrls , ComCtrls , Dialogs , freditor , frpeditor , fpdeutil , LazFileUtils , LazUTF8

type
    TEditorPageNew = class ( TFrame ):

type

    { TEditorPage }
    TEditorPage = Class ( TTabSheet ):
        private
        FDocument : TXMLDocument
        FPackages : TPackageEditor
        FElement : TElementEditor
        FSplitter : TSplitter
        FFileNAme : String
        Procedure ElementSelected ( Node : TDomElement )
        function FindElement ( const ElementName : String ; Out PE , ME : TDomElement ) : TDomElement
        function FindElementNode ( AParent : TDomElement ; const ANodeName : String ; const AElementName : string ) : TDomElement
        Procedure TopicSelected ( Node : TDomElement )
        Procedure ModuleSelected ( Node : TDomElement )
        Procedure PackageSelected ( Node : TDomElement )
        //    Procedure SelectionChanged(Sender : TObject; Node : TDomElement) ;
        //    Procedure ElementDeSelected(Sender : TObject; Node : TDomElement) ;
        Function GetCurrentSelection : String
        Function GetCurrentPackage : TDomElement
        Function GetCurrentModule : TDomElement
        Function GetCurrentTopic : TDomElement
        Function GetCurrentElement : TDomElement
        Procedure SetCurrentModule ( Value : TDomElement )
        Procedure SetCurrentTopic ( Value : TDomElement )
        Procedure SetCurrentPackage ( Value : TDomElement )
        Procedure SetCurrentElement ( Value : TDomElement )
        Procedure SetModified ( Value : Boolean )
        Function GetModified : Boolean
        Function MakeBackup ( FN : String ) : Boolean
        Procedure DisplayDocument ( Const AStartNode : String = '' )
        Procedure ElementChanged ( Sender : TObject )
        protected
        procedure SetParent ( NewParent : TWinControl ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        Function FirstPackage : TDomElement
        Function FirstModule ( APackage : TDomElement ) : TDomElement
        Procedure LoadFromFile ( FN : String ; Const AStartNode : String = '' )
        Procedure LoadFromStream ( S : TStream )
        Procedure SaveToFile ( FN : String )
        Procedure SetFileName ( FN : String )
        Procedure InsertTag ( TagType : TTagType )
        Procedure InsertLink ( LinkTarget , LinkText : String )
        Procedure InsertTable ( Cols , Rows : Integer ; UseHeader : Boolean )
        Procedure InsertShortPrintLink ( pLinkTarget : string )
        Procedure InsertItemizeList ( ItemsCount : Integer )
        Procedure InsertEnumerateList ( ItemsCount : Integer )
        Procedure NewPackage ( APackageName : String )
        Procedure NewModule ( AModuleName : String )
        Procedure NewTopic ( ATopicName : String )
        procedure NewElement ( AElementName : String )
        Procedure GetElementList ( List : TStrings )
        function GetInitialDir : String
        Procedure ClearDocument
        procedure UpdateTree
        Function CanInsertTag ( TagType : TTagType ) : Boolean
        Property FileName : String Read FFileName
        Property CurrentSelection : String Read GetCurrentSelection
        Property CurrentPackage : TDomElement Read GetCurrentPackage Write SetCurrentPackage
        Property CurrentModule : TDomElement Read GetCurrentModule Write SetCurrentModule
        Property CurrentTopic : TDomElement Read GetCurrentTopic Write SetCurrentTopic
        Property CurrentElement : TDomElement Read GetCurrentElement Write SetCurrentElement
        Property Modified : Boolean Read GetModified Write SetModified

implementation

uses lazdeopts , lazdemsg

{$R *.lfm}

{ ---------------------------------------------------------------------
  TPageEditor
  ---------------------------------------------------------------------}

constructor TEditorPage . Create ( AOwner : TComponent ):
    inherited
    FPackages := TPackageEditor . Create ( Self )
    FPackages . Parent := Self
    FPackages . Align := alLeft
    FPackages . OnSelectElement := @ ElementSelected
    FPackages . OnSelectModule := @ ModuleSelected
    FPackages . OnSelectPackage := @ PackageSelected
    FPackages . OnSelectTopic := @ TopicSelected

    FSplitter := TSplitter . Create ( Self )
    FSPlitter . Parent := Self
    FSplitter . Align := alLeft
    FSplitter . Left := 1
    FSplitter . Width := 5

    FElement := TElementEditor . Create ( Self )
    FElement . Parent := Self
    FElement . Align := AlClient
    FElement . OnGetElementList := @ GetELementList
    FElement . OnGetInitialDir := @ GetInitialDir
    FElement . OnChange := @ ElementChanged

Procedure TEditorPage . ClearDocument:

    if ( FDocument <> nil ) then:
        FDocument . Free
        FDocument := Nil

procedure TEditorPage . UpdateTree:
    FPackages . UpdateTree

function TEditorPage . CanInsertTag ( TagType : TTagType ) : Boolean:
    Result := FElement . CanInsertTag ( TagType )

Procedure TEditorPage . LoadFromFile ( FN : String ; Const AStartNode : String = '' ):

    var
        F : TFileStream

    ClearDocument
    F := TFileStream . Create ( UTF8ToSys ( FN ) , fmOpenRead )
    try:
        SetFileName ( FN )
        ReadXMLFile ( FDocument , F )
        DisplayDocument ( AStartNode )
        FPackages . ExpandTree
    finally:
        F . Free

Procedure TEditorPage . LoadFromStream ( S : TStream ):

    ClearDocument
    ReadXMLFile ( FDocument , S )
    SetFileName ( SNewDocument )
    DisplayDocument

Procedure TEditorPage . SetFileName ( FN : String ):

    FFileName := FN
    Caption := ChangeFileExt ( ExtractFileName ( FN ) , '' )

Function TEditorPage . MakeBackup ( FN : String ) : Boolean:

    var
        BN : String

    Result := Not CreateBackup
    If not Result then:
        BN := ChangeFileExt ( FN , BackupExtension )
        Result := RenameFileUTF8 ( FN , BN )

Procedure TEditorPage . SaveToFile ( FN : String ):
    MakeBackup ( FN )
    if FN <> FFileName then:
        SetFileName ( FN )
    If FElement . Modified then:
        FElement . Save
    WriteXMLFile ( FDocument , FN )
    Modified := False
    FElement . Refresh

function TEditorPage . FindElementNode ( AParent : TDomElement ; Const ANodeName : String ; Const AElementName : string ) : TDomElement:

    var
        N : TDomNode

    Result := Nil
    N := AParent . FirstChild
    While ( Result = Nil ) and ( N <> Nil ) do:
        if ( N . NodeType = ELEMENT_NODE ) and ( N . NodeName = ANodeName ) then:
            If ( AElementName = '' ) or ( CompareText ( ( N as TDomElement ) . AttribStrings [ 'name' ] , AElementName ) = 0 ) then:
                Result := N as TDomElement
        N := N . NextSibling

function TEditorPage . FindElement ( Const ElementName : String ; Out PE , ME : TDomElement ) : TDomElement:

    Function GetNextPart ( Var N : String ) : String:

        var
            p : integer

        P := Pos ( '.' , N )
        if P = 0 then:
            P := Length ( N ) + 1
        Result := Copy ( N , 1 , P - 1 )
        Delete ( N , 1 , P )

    var
        PN , N : String

    Result := Nil
    PE := Nil
    ME := Nil
    N := ElementName
    // Extract package name.
    PN := GetNextPart ( N )
    // Search package node
    PE := FindElementNode ( FDocument . DocumentElement , 'package' , PN )
    // if not found, assume first part is modulename in first package.
    if ( PE = Nil ) then:
        PE := FindElementNode ( FDocument . DocumentElement , 'package' , '' )
        N := ElementName
    if ( PE = Nil ) then:
        // No package node !
        exit
    // Extract Module name
    PN := GetNextPart ( N )
    ME := FindElementNode ( PE , 'module' , PN )
    // if not found, assume elementname is element in first module.
    if ( ME = Nil ) then:
        ME := FindElementNode ( PE , 'module' , '' )
        N := ElementName
    if ( ME = Nil ) then:
        // No module node !
        exit
    Result := FindElementNode ( ME , 'element' , N )

Procedure TEditorPage . DisplayDocument ( Const AStartNode : String = '' ):

    var
        PE , ME , EE : TDomElement

    EE := Nil
    if ( AStartNode <> '' ) then:
        EE := FindElement ( AStartNode , PE , ME )
        If ( EE = Nil ) then:
            ShowMessage ( Format ( SStartNodeNotFound , [ AStartNode ] ) )
    FPackages . DescriptionNode := FDocument . DocumentElement
    if ( EE <> Nil ) then:
        FPackages . CurrentPackage := PE
        FPackages . CurrentModule := ME
        FPackages . CurrentElement := EE

procedure TEditorPage . ElementChanged ( Sender : TObject ):
    if Sender = nil then:
    TPackageEditor ( FPackages ) . UpdateSelectedNodeStatus

procedure TEditorPage . SetParent ( NewParent : TWinControl ):
    inherited SetParent ( NewParent )
    if Assigned ( NewParent ) then:
        FSplitter . Width := 5

Procedure TEditorPage . ElementSelected ( Node : TDomElement ):

    var
        OldNode : TDomElement

    OldNode := FElement . Element
    If OldNode <> Node then:
        FElement . Element := Node

Procedure TEditorPage . PackageSelected ( Node : TDomElement ):

    ElementSelected ( Node )

Procedure TEditorPage . ModuleSelected ( Node : TDomElement ):

    ElementSelected ( Node )

Procedure TEditorPage . TopicSelected ( Node : TDomElement ):

    ElementSelected ( Node )

Procedure TEditorPage . InsertTag ( TagType : TTagType ):

    FElement . InsertTag ( TagType )

Procedure TEditorPage . InsertLink ( LinkTarget , LinkText : String ):

    FElement . InsertLink ( LinkTarget , LinkText )

Procedure TEditorPage . InsertTable ( Cols , Rows : Integer ; UseHeader : Boolean ):

    Felement . InsertTable ( Cols , Rows , UseHeader )

procedure TEditorPage . InsertShortPrintLink ( pLinkTarget : string ):
    FElement . InsertPrintShortLink ( pLinkTarget )

procedure TEditorPage . InsertItemizeList ( ItemsCount : Integer ):
    Felement . InsertItemizeList ( ItemsCount )

procedure TEditorPage . InsertEnumerateList ( ItemsCount : Integer ):
    Felement . InsertEnumerateList ( ItemsCount )

Function TEditorPage . GetCurrentSelection : String:

    Result := FElement . CurrentSelection

Procedure TEditorPage . NewPackage ( APackageName : String ):

    var
        P : TDomElement

    P := FDocument . CreateElement ( 'package' )
    P [ 'name' ] := APAckageName
    FDocument . DocumentElement . AppendChild ( P )
    FPackages . Refresh
    FPackages . Modified := True
    CurrentPackage := P

Function TEditorPage . FirstPackage : TDomElement:

    var
        N : TDomNode

    N := FDocument . DocumentElement . FirstChild
    While ( N <> Nil ) and Not IsPackageNode ( N ) do:
        N := N . NextSibling
    Result := TDomElement ( N )

Function TEditorPage . FirstModule ( APackage : TDomElement ) : TDomElement:

    var
        N : TDomNode

    N := APAckage . FirstChild
    While ( N <> Nil ) and Not IsModuleNode ( N ) do:
        N := N . NextSibling
    Result := TDomElement ( N )

Procedure TEditorPage . NewModule ( AModuleName : String ):

    var
        M , P : TDomElement

    If CurrentPackage <> Nil then:
        P := CurrentPackage
    else:
        P := FirstPackage
    If ( P = Nil ) then:
        Raise Exception . CreateFmt ( SErrNoPackageForModule , [ AModuleName ] )
    M := FDocument . CreateElement ( 'module' )
    M [ 'name' ] := AModuleName
    P . AppendChild ( M )
    FPackages . Refresh
    FPackages . Modified := True
    CurrentModule := M

Procedure TEditorPage . NewTopic ( ATopicName : String ):

    var
        T , M , P : TDomElement

    { 
    If currently a topic is selected, make a subtopic, or a sibling topic.
    If no topic is selected, then make a topic under the current module or 
    package. A menu to move topics up/down is needed...
  }
    if ( CurrentTopic <> Nil ) then:
        M := CurrentTopic . ParentNode as TDomElement
        If ( M . NodeName = 'module' ) or ( M . NodeName = 'topic' ) then:
            P := M
        else:
            P := CurrentTopic
    else if ( CurrentModule <> Nil ) then:
        P := CurrentModule
    else if ( CurrentPackage <> Nil ) then:
        P := CurrentPackage
    else:
        P := FirstPackage
    If ( P = Nil ) then:
        Raise Exception . CreateFmt ( SErrNoNodeForTopic , [ ATopicName ] )
    T := FDocument . CreateElement ( 'topic' )
    T [ 'name' ] := ATopicName
    P . AppendChild ( T )
    FPackages . Refresh
    FPackages . Modified := True
    CurrentTopic := T

Procedure TEditorPage . NewElement ( AElementName : String ):

    var
        P , E , M : TDomElement

    If CurrentModule <> Nil then:
        M := CurrentModule
    else:
        P := FirstPackage
        If P <> Nil then:
            M := FirstModule ( P )
        else:
            M := Nil
        If M <> Nil then:
            CurrentModule := M
    If ( M = Nil ) then:
        Raise Exception . CreateFmt ( SErrNoModuleForElement , [ AElementName ] )
    E := FDocument . CreateElement ( 'element' )
    E [ 'name' ] := AElementName
    M . AppendChild ( E )
    FPackages . AddElement ( E )

Function TEditorPage . GetCurrentPackage : TDomElement:

    Result := FPackages . CurrentPackage

Function TEditorPage . GetCurrentModule : TDomElement:

    Result := FPackages . CurrentModule

Function TEditorPage . GetCurrentTopic : TDomElement:

    Result := FPackages . CurrentTopic

Function TEditorPage . GetCurrentElement : TDomElement:
    Result := FElement . Element

Procedure TEditorPage . SetCurrentElement ( Value : TDomElement ):

    FPackages . CurrentElement := Value

Procedure TEditorPage . SetCurrentModule ( Value : TDomElement ):

    FPackages . CurrentModule := Value

Procedure TEditorPage . SetCurrentTopic ( Value : TDomElement ):

    FPackages . CurrentTopic := Value

Procedure TEditorPage . SetCurrentPackage ( Value : TDomElement ):

    FPackages . CurrentPackage := Value

Procedure TEditorPage . SetModified ( Value : Boolean ):

    If Not Value then:
        FPackages . Modified := False
        FElement . Modified := False
        FElement . SavedNode := False

Function TEditorPage . GetModified : Boolean:

    Result := FPackages . Modified or FElement . Modified or FElement . SavedNode

Procedure TEditorPage . GetElementList ( List : TStrings ):

    var
        N : TDOmNode

    With List do:
        Clear
        If Assigned ( CurrentModule ) then:
            N := Currentmodule . FirstChild
            While ( N <> Nil ) do:
                If ( N is TDomElement ) and ( N . NodeName = 'element' ) then:
                    Add ( TDomElement ( N ) [ 'name' ] )
                N := N . NextSibling

function TEditorPage . GetInitialDir : String:
    result := ''
    if FileExistsUTF8 ( FFileName ) then:
        Result := ExtractFilePath ( FFileName )

end.
