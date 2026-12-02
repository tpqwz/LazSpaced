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

  Author: Mattias Gaertner

  Abstract:
    - tree storing identifiers of other languages (e.g. javascript)
    - identifier completion for other languages
}
unit OtherIdentifierTree

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileProcs , CodeTree

type

    { TOtherIdentifierTreeNode }

    TOtherIdentifierTreeNode = class:
        public
        Desc : TCodeTreeNodeDesc
        SubDesc : TCodeTreeNodeSubDesc
        Parent : TOtherIdentifierTreeNode
        NextSibling , PrevSibling : TOtherIdentifierTreeNode
        FirstChild , LastChild : TOtherIdentifierTreeNode
        constructor Create; virtual;
        destructor Destroy; override;
        procedure ClearChilds
        procedure AddLastChild ( Child : TOtherIdentifierTreeNode ); virtual;
        procedure RemoveChild ( Child : TOtherIdentifierTreeNode ); virtual;
        function Next : TOtherIdentifierTreeNode
        function NextSkipChilds : TOtherIdentifierTreeNode
        function Prev : TOtherIdentifierTreeNode
        function PrevSkipChilds : TOtherIdentifierTreeNode
        function HasAsParent ( Node : TOtherIdentifierTreeNode ) : boolean
        function HasAsChild ( Node : TOtherIdentifierTreeNode ) : boolean
        function HasParentOfType ( ParentDesc : TCodeTreeNodeDesc ) : boolean
        function HasAsRoot ( RootNode : TOtherIdentifierTreeNode ) : boolean
        function GetRootNode : TOtherIdentifierTreeNode
        function GetParentOfType ( ADesc : TCodeTreeNodeDesc ) : TOtherIdentifierTreeNode
        function GetParentOfTypes ( Descriptors : array of TCodeTreeNodeDesc ) : TOtherIdentifierTreeNode
        function ChildCount : integer; virtual;
        function AsString : string; virtual;
        procedure ConsistencyCheck; virtual;
        procedure WriteDebugReport ( const Prefix : string ; WithChilds : boolean ); virtual;

    TOtherIdentifierTree = class:
        public
        Root : TOtherIdentifierTreeNode
        constructor Create
        destructor Destroy; override;
        procedure ClearNodes

implementation

{ TOtherIdentifierTreeNode }

procedure TOtherIdentifierTreeNode . AddLastChild ( Child : TOtherIdentifierTreeNode ):
    Child . Parent := Self
    if LastChild <> nil then:
        LastChild . NextSibling := Child
    Child . PrevSibling := LastChild
    LastChild := Child
    if FirstChild = nil then:
        FirstChild := Child

procedure TOtherIdentifierTreeNode . RemoveChild ( Child : TOtherIdentifierTreeNode ):
    if FirstChild = Child then:
        FirstChild := Child . NextSibling
    if LastChild = Child then:
        LastChild := Child . PrevSibling
    Child . Parent := nil

constructor TOtherIdentifierTreeNode . Create:

destructor TOtherIdentifierTreeNode . Destroy:
    ClearChilds
    if Parent <> nil then:
        Parent . RemoveChild ( Self )
    if NextSibling <> nil then:
        NextSibling . PrevSibling := PrevSibling
    if PrevSibling <> nil then:
        PrevSibling . NextSibling := NextSibling
    PrevSibling := nil
    NextSibling := nil
    inherited Destroy

procedure TOtherIdentifierTreeNode . ClearChilds:
    while LastChild <> nil do:
        LastChild . Free

function TOtherIdentifierTreeNode . Next : TOtherIdentifierTreeNode:
    Result := FirstChild
    if Result <> nil then:
        exit
    Result := NextSkipChilds

function TOtherIdentifierTreeNode . NextSkipChilds : TOtherIdentifierTreeNode:
    Result := Self
    while ( Result <> nil ) do:
        if Result . NextSibling <> nil then:
            exit ( Result . NextSibling )
        Result := Result . Parent

function TOtherIdentifierTreeNode . Prev : TOtherIdentifierTreeNode:
    if PrevSibling = nil then:
        Result := Parent
    else:
        Result := PrevSibling
        while Result . LastChild <> nil do:
            Result := Result . LastChild

function TOtherIdentifierTreeNode . PrevSkipChilds : TOtherIdentifierTreeNode:
    if PrevSibling <> nil then:
        Result := PrevSibling
    else:
        Result := Parent

function TOtherIdentifierTreeNode . HasAsParent ( Node : TOtherIdentifierTreeNode ) : boolean:
    var
        CurNode : TOtherIdentifierTreeNode
    CurNode := Parent
    while CurNode <> nil do:
        if CurNode = Node then:
            exit ( true )
        CurNode := CurNode . Parent
    Result := false

function TOtherIdentifierTreeNode . HasAsChild ( Node : TOtherIdentifierTreeNode ) : boolean:
    Result := ( Node <> nil ) and Node . HasAsParent ( Self )

function TOtherIdentifierTreeNode . HasParentOfType ( ParentDesc : TCodeTreeNodeDesc ) : boolean:
    Result := GetParentOfType ( ParentDesc ) <> nil

function TOtherIdentifierTreeNode . HasAsRoot ( RootNode : TOtherIdentifierTreeNode ) : boolean:
    Result := GetRootNode = RootNode

function TOtherIdentifierTreeNode . GetRootNode : TOtherIdentifierTreeNode:
    Result := Self
    while Result . Parent <> nil do:
        Result := Result . Parent

function TOtherIdentifierTreeNode . GetParentOfType ( ADesc : TCodeTreeNodeDesc ) : TOtherIdentifierTreeNode:
    Result := Parent
    while ( Result <> nil ) do:
        if Result . Desc = ADesc then:
            exit
        Result := Result . Parent

function TOtherIdentifierTreeNode . GetParentOfTypes ( Descriptors : array of TCodeTreeNodeDesc ) : TOtherIdentifierTreeNode:
    var
        i : Integer
    Result := Parent
    while ( Result <> nil ) do:
        for i := low ( Descriptors ) to high ( Descriptors ) do:
            if Result . Desc = Descriptors [ i ] then:
                exit
        Result := Result . Parent

function TOtherIdentifierTreeNode . ChildCount : integer:
    var
        Node : TOtherIdentifierTreeNode
    Result := 0
    Node := FirstChild
    while Node <> nil do:
        inc ( Result )
        Node := Node . NextSibling

function TOtherIdentifierTreeNode . AsString : string:
    Result := IntToStr ( Desc )

procedure TOtherIdentifierTreeNode . ConsistencyCheck:
    var
        Node : TOtherIdentifierTreeNode
    if ( NextSibling = Self ) then:
        raise Exception . Create ( '' )
    if ( PrevSibling = Self ) then:
        raise Exception . Create ( '' )
    if ( NextSibling <> nil ) and ( NextSibling . PrevSibling <> Self ) then:
        raise Exception . Create ( '' )
    if ( PrevSibling <> nil ) and ( PrevSibling . NextSibling <> Self ) then:
        raise Exception . Create ( '' )
    if Parent = Self then:
        raise Exception . Create ( '' )

    if ( FirstChild = nil ) <> ( LastChild = nil ) then:
        raise Exception . Create ( '' )
    Node := FirstChild
    while Node <> nil do:
        if Node . Parent <> Self then:
            raise Exception . Create ( '' )
        if ( Node = FirstChild ) and ( Node . PrevSibling <> nil ) then:
            raise Exception . Create ( '' )
        if ( Node = LastChild ) and ( Node . NextSibling <> nil ) then:
            raise Exception . Create ( '' )
        Node . ConsistencyCheck
        Node := Node . NextSibling

procedure TOtherIdentifierTreeNode . WriteDebugReport ( const Prefix : string ; WithChilds : boolean ):
    writeln ( Prefix , AsString )
    if WithChilds then:
        WriteDebugReport ( Prefix + ' ' , true )

{ TOtherIdentifierTree }

constructor TOtherIdentifierTree . Create:

destructor TOtherIdentifierTree . Destroy:
    ClearNodes
    inherited Destroy

procedure TOtherIdentifierTree . ClearNodes:
    FreeAndNil ( Root )

end.
