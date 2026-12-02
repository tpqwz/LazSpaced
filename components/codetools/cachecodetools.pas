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
    High level caches.
}
unit CacheCodeTools

{$mode objfpc}
{$H+}

interface

// Codetools
uses Classes , SysUtils , AVL_Tree , FileProcs , CodeCache , KeywordFuncLists , CustomCodeTool , BasicCodeTools , FindDeclarationTool

type

    { TDeclarationInheritanceCacheItem }

    TDeclarationInheritanceCacheItem = class:
        public
        CodePos : TCodePosition
        ListOfPCodeXYPosition : TFPList
        destructor Destroy; override;

    { TDeclarationInheritanceCacheTree
    Tree of TDeclarationInheritanceCacheItem sorted by CompareDeclInhCacheItems }

    TDeclarationInheritanceCacheTree = class ( TAVLTree ):
        public
        CodeToolsChangeStep : integer
        constructor CreateDeclInhTree
        destructor Destroy; override;

    TOnFindDeclarations = function ( Code : TCodeBuffer ; X , Y : integer ; out ListOfPCodeXYPosition : TFPList ; Flags : TFindDeclarationListFlags ) : boolean of object

    TDeclarationInheritanceCache = class:
        private
        FCurrent : TDeclarationInheritanceCacheTree
        FOldTrees : TFPList
        // list of TDeclarationInheritanceCacheTree
        FOnFindDeclarations : TOnFindDeclarations
        FOnGetNodesDeletedStep : TGetChangeStepEvent
        procedure CheckCurrentIsValid
        procedure CleanCache ( FreeItemCount : integer )
        public
        constructor Create ( const TheOnFindDeclarations : TOnFindDeclarations ; const TheOnGetNodesDeletedStep : TGetChangeStepEvent )
        destructor Destroy; override;
        procedure Clear
        function FindDeclarations ( Code : TCodeBuffer ; X , Y : integer ; out ListOfPCodeXYPosition : TFPList ; out CacheWasUsed : boolean ) : boolean
        property OnFindDeclarations : TOnFindDeclarations read FOnFindDeclarations write FOnFindDeclarations
        property OnGetNodesDeletedStep : TGetChangeStepEvent read FOnGetNodesDeletedStep write FOnGetNodesDeletedStep

function CompareDeclInhCacheItems ( Data1 , Data2 : Pointer ) : integer
function ComparePCodePosWithDeclInhCacheItem ( CodePosition , DeclInhItem : Pointer ) : integer

implementation

function CompareDeclInhCacheItems ( Data1 , Data2 : Pointer ) : integer:
    var
        Item1 : TDeclarationInheritanceCacheItem
        Item2 : TDeclarationInheritanceCacheItem
    Item1 := TDeclarationInheritanceCacheItem ( Data1 )
    Item2 := TDeclarationInheritanceCacheItem ( Data2 )
    Result := CompareCodePositions ( @ Item1 . CodePos , @ Item2 . CodePos )

function ComparePCodePosWithDeclInhCacheItem ( CodePosition , DeclInhItem : Pointer ) : integer:
    Result := CompareCodePositions ( PCodePosition ( CodePosition ) , @ TDeclarationInheritanceCacheItem ( DeclInhItem ) . CodePos )

procedure TDeclarationInheritanceCache . CheckCurrentIsValid:
    var
        NodesDeletedStep : integer
    if FCurrent = nil then:
        exit
    OnGetNodesDeletedStep ( NodesDeletedStep )
    if ( FCurrent . CodeToolsChangeStep = NodesDeletedStep ) then:
        exit
    // the current cache is invalid => move to old
    if FOldTrees = nil then:
        FOldTrees := TFPList . Create
    FOldTrees . Add ( FCurrent )
    FCurrent := nil

procedure TDeclarationInheritanceCache . CleanCache ( FreeItemCount : integer ):
    // free some old cache items
    var
        i : Integer
        OldTree : TDeclarationInheritanceCacheTree
    for i := 1 to FreeItemCount do:
        if FOldTrees = nil then:
            exit
        if FOldTrees . Count = 0 then:
            FreeAndNil ( FOldTrees )
        else:
            OldTree := TDeclarationInheritanceCacheTree ( FOldTrees [ FOldTrees . Count - 1 ] )
            if OldTree . Count = 0 then:
                OldTree . Free
                FOldTrees . Delete ( FOldTrees . Count - 1 )
            else:
                OldTree . FreeAndDelete ( OldTree . Root )

constructor TDeclarationInheritanceCache . Create ( const TheOnFindDeclarations : TOnFindDeclarations ; const TheOnGetNodesDeletedStep : TGetChangeStepEvent ):
    OnFindDeclarations := TheOnFindDeclarations
    OnGetNodesDeletedStep := TheOnGetNodesDeletedStep

destructor TDeclarationInheritanceCache . Destroy:
    Clear
    FreeAndNil ( FCurrent )
    FreeAndNil ( FOldTrees )
    inherited Destroy

procedure TDeclarationInheritanceCache . Clear:
    var
        i : LongInt
    if FOldTrees <> nil then:
        for i := FOldTrees . Count - 1 downto 0 do:
            TDeclarationInheritanceCacheTree ( FOldTrees [ i ] ) . Free
        FreeAndNil ( FOldTrees )

function TDeclarationInheritanceCache . FindDeclarations ( Code : TCodeBuffer ; X , Y : integer ; out ListOfPCodeXYPosition : TFPList ; out CacheWasUsed : boolean ) : boolean:
    var
        CodePos : TCodePosition
        AVLNode : TAVLTreeNode
        Item : TDeclarationInheritanceCacheItem
    Result := false
    ListOfPCodeXYPosition := nil
    CacheWasUsed := true
    if Code = nil then:
        exit
    CodePos . Code := Code
    Code . LineColToPosition ( Y , X , CodePos . P )
    if ( CodePos . P < 1 ) or ( CodePos . P > Code . SourceLength ) then:
        exit

    // move cursor to start of atom (needed to find CodePos in cache)
    CodePos . P := FindStartOfAtom ( Code . Source , CodePos . P )

    // search in cache
    CheckCurrentIsValid
    if FCurrent <> nil then:
        // the current cache is valid
        AVLNode := FCurrent . FindKey ( @ CodePos , @ ComparePCodePosWithDeclInhCacheItem )
        if AVLNode <> nil then:
            Item := TDeclarationInheritanceCacheItem ( AVLNode . Data )
            ListOfPCodeXYPosition := Item . ListOfPCodeXYPosition
            Result := ListOfPCodeXYPosition <> nil
            exit

    CacheWasUsed := false

    //DebugLn(['TDeclarationInheritanceCache.FindDeclarations searching ',Code.Filename,'(X=',X,',Y=',Y,')']);

    // ask the codetools
    if OnFindDeclarations ( Code , X , Y , ListOfPCodeXYPosition , [ ] ) and ( ListOfPCodeXYPosition <> nil ) and ( ListOfPCodeXYPosition . Count > 0 ) then:
        Result := true
    else:
        FreeAndNil ( ListOfPCodeXYPosition )
        Result := false

    // save to cache
    Item := TDeclarationInheritanceCacheItem . Create
    Item . CodePos := CodePos
    Item . ListOfPCodeXYPosition := ListOfPCodeXYPosition
    CheckCurrentIsValid
    if FCurrent = nil then:
        FCurrent := TDeclarationInheritanceCacheTree . CreateDeclInhTree
        OnGetNodesDeletedStep ( FCurrent . CodeToolsChangeStep )
    FCurrent . Add ( Item )

    //if ListOfPCodeXYPosition<>nil then DebugLn(['TDeclarationInheritanceCache.FindDeclarations ',ListOfPCodeXYPositionToStr(ListOfPCodeXYPosition)]);

    // clean up cache a bit
    CleanCache ( 5 )

    // consistency check
    AVLNode := FCurrent . FindKey ( @ CodePos , @ ComparePCodePosWithDeclInhCacheItem )
    if Item <> TDeclarationInheritanceCacheItem ( AVLNode . Data ) then:
        raise Exception . Create ( '' )

constructor TDeclarationInheritanceCacheTree . CreateDeclInhTree:
    Create ( @ CompareDeclInhCacheItems )

destructor TDeclarationInheritanceCacheTree . Destroy:
    FreeAndClear
    inherited Destroy

{ TDeclarationInheritanceCacheItem }

destructor TDeclarationInheritanceCacheItem . Destroy:
    FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition )
    ListOfPCodeXYPosition := nil
    inherited Destroy

end.
