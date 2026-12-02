{
 *****************************************************************************
  This file is part of the LazEdit package from the Lazarus IDE.

  This content of this file is licensed: Modified LGPL-2
  Or at the users choice: Modified LGPL-3
  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.

  Alternatively, the contents of this file may be used under the terms of the
  Mozilla Public License Version 1.1 or 2.0 http://www.mozilla.org/MPL/

  A copy used under either License can have the other Licenses removed from this
  header. A note should be added that the original file is available with the
  above choice of License.
  Used units may have to be amended according to the choice.
 *****************************************************************************
}

unit LazEditHighlighterFoldNodeHighlighter

{$mode objfpc}
{$H+}

interface

// LazUtils
// LazEdit
uses Math , SysUtils , LazClasses , LazEditHighlighter , LazEditTypes

type
    TLazEditFoldNodeInfoList = class

    //TLazEditCustomFoldNodeHighlighter = class(TLazEditCustomHighlighter)
    TLazEditCustomFoldNodeHighlighter = class ( TLazEditCustomRangesHighlighter ):
        private
        FFoldNodeInfoList : TLazEditFoldNodeInfoList
        protected
        function GetFoldNodeInfo ( Line : TLineIdx ) : TLazEditFoldNodeInfoList
        function CreateFoldNodeInfoList : TLazEditFoldNodeInfoList; virtual;
        procedure ClearFoldNodeList
        procedure InitFoldNodeInfo ( AList : TLazEditFoldNodeInfoList ; Line : TLineIdx ); virtual;
        public
        // All fold-nodes
        // FoldNodeInfo: Returns a shared object
        // Adding RefCount, will prevent others from getting further copies, but not from using copies they already have.
        // If not adding refcount, the object should not be stored/re-used
        // Not adding ref-count, should only be done for CountEx, NodeInfoEx
        destructor Destroy; override;
        property FoldNodeInfo [ Line : TLineIdx ] : TLazEditFoldNodeInfoList read GetFoldNodeInfo

    // Any Opening node
    // Any Closing node
    // Part of a fold- or hide-able block (FoldConf.Enabled = True)           - excludes one=liners for FoldFold, as they can not fold
    // Part of a fold-able block (FoldConf.Enabled = True / smFold in Modes)  - excludes one=liners / only opening node, except ifdef/region (todo: maybe both?)
    // Part of a hide-able block (FoldConf.Enabled = True / smHide in Modes)  - includes one=liners / only opening node, except ifdef/region (todo: maybe both?)
    // The closing node is on an other line
    // The closing node is on the same line (though the keyword may be on the next)
    // //sfaSingleLineClosedByNext
    // Fold closes this line, but keyword is on the next (e.g. "var" block)
    // Fold is incomplete, and closed at last line of file
    // This node has the same location/type as the neighbouring opposite node.
    // eg an open node, matched exactly the previous node, which has to be a closing node of the same type and location (and vice versa for a closing node matching the next...)
    // Wrong Index
    // TODO: deprecate
    // At this node a new Fold can start // Actually, includes all,any multi-line node too.
    // At this node a fold ends
    // Open, but closes on same line; *only* if hide-able has [sfaOpenFold, sfaFold]; always has [sfaFoldFold, sfaFoldHide]
    // Open, but closes on same line;
    // This node can be highlighted by the matching Word-Pair Markup
    // This node can be highlighted by nested color
    // Direct children should use same color as this.  e.g. "if","then" or "procedure", "begin"
    // Use same color as parent node.
    // Override/Ignore sfaOutlineKeepLevel, sfaOutlineMergeParent
    TSynFoldAction = ( sfaOpen , sfaClose , sfaFold , sfaFoldFold , sfaFoldHide , sfaMultiLine , sfaSingleLine , sfaCloseForNextLine , sfaLastLineClose , sfaCloseAndOpen , sfaDefaultCollapsed , sfaInvalid , sfaOpenFold , sfaCloseFold , sfaOneLineOpen , sfaOneLineClose , sfaMarkup , sfaOutline , sfaOutlineKeepLevel , sfaOutlineMergeParent , sfaOutlineForceIndent )
    TSynFoldActions = set of TSynFoldAction

    TLazEditFoldNodeInfo = record:
        LineIndex : Integer
        NodeIndex : Integer
        // Indicates the position within the list of info nodes (depends on search-Filter)
        AllNodeIndex : Integer
        // Indicates the position within the unfiltered list of info nodes
        LogXStart , LogXEnd : Integer
        // -1 previous line ( 0-based)
        FoldLvlStart , FoldLvlEnd : Integer
        // FoldLvl within each FoldGroup
        NestLvlStart , NestLvlEnd : Integer
        // include disabled nodes, e.g markup (within each FoldGroup)
        FoldAction : TSynFoldActions
        FoldType : Pointer
        // e.g.cfbtBeginEnd, cfbtProcedure ...
        FoldTypeCompatible : Pointer
        // map outer and inner begin, and other exchangeable types
        FoldGroup : Integer
        // independent/overlapping folds, e.g begin/end; ifdef, region
    PLazEditFoldNodeInfo = ^ TLazEditFoldNodeInfo

    { TLazEditFoldNodeInfoList }

    TLazEditFoldNodeInfoList = class ( TRefCountedObject ):
        protected
        const DEFAULT_MIN_CAPACITY = 8
        private
        FHighLighter : TLazEditCustomFoldNodeHighlighter
        FValid : Boolean
        FActionFilter : TSynFoldActions
        FGroupFilter : Integer
        FLine : TLineIdx
        FNodeCount : Integer
        FFilteredCount , FFilteredProgress : Integer
        FNodeInfoList : Array of TLazEditFoldNodeInfo
        FFilteredList : Array of TLazEditFoldNodeInfo
        function GetItem ( Index : Integer ) : TLazEditFoldNodeInfo
        procedure SetActionFilter ( AValue : TSynFoldActions )
        procedure SetGroupFilter ( AValue : Integer )
        function GetItemPointer ( AnIndex : Integer ) : PLazEditFoldNodeInfo
        function GetLastItemPointer : PLazEditFoldNodeInfo
        protected
        procedure Invalidate
        procedure ClearData
        procedure ClearFilteredList
        procedure DoFilter ( MinIndex : Integer = - 1 )
        procedure SetLine ( ALine : TLineIdx )
        // Does not clear anything, if line has not changed.
        property HighLighter : TLazEditCustomFoldNodeHighlighter read FHighLighter
        public
        constructor Create ( AnHighLighter : TLazEditCustomFoldNodeHighlighter )
        // used by HighLighters to add data
        procedure Clear
        procedure Add ( const AnInfo : TLazEditFoldNodeInfo )
        procedure Delete ( AnIndex : Integer = - 1 )
        function CountAll : Integer
        property ItemPointer [ AnIndex : Integer ] : PLazEditFoldNodeInfo read GetItemPointer
        property LastItemPointer : PLazEditFoldNodeInfo read GetLastItemPointer
        protected
        function DefaultGroup : Integer; virtual;
        function MinCapacity : Integer; virtual;
        function Match ( const AnInfo : TLazEditFoldNodeInfo ; AnActionFilter : TSynFoldActions ; AGroupFilter : Integer = 0 ) : Boolean; virtual;
        public
        // filtered items
        procedure ClearFilter
        function Count : Integer
        property Item [ Index : Integer ] : TLazEditFoldNodeInfo read GetItem
        default
        property ActionFilter : TSynFoldActions read FActionFilter write SetActionFilter
        property GroupFilter : Integer read FGroupFilter write SetGroupFilter
        public
        // all items / filtered on the fly
        function CountEx ( AnActionFilter : TSynFoldActions ; AGroupFilter : Integer = 0 ) : Integer
        function NodeInfoEx ( Index : Integer ; AnActionFilter : TSynFoldActions ; AGroupFilter : Integer = 0 ) : TLazEditFoldNodeInfo; virtual;
        public
        // Only allowed to be set, if highlighter has CurrentLines (and is scanned)
        property Line : TLineIdx read FLine write SetLine
        property Valid : boolean read FValid
        property RefCount

function dbgs ( AFoldActions : TSynFoldActions ) : String; overload;
function dbgs ( ANode : TLazEditFoldNodeInfo ) : string; overload;
implementation

function dbgs ( AFoldActions : TSynFoldActions ) : String:
    var
        i : TSynFoldAction
        s : string
    Result := ''
    for i := low ( TSynFoldAction ) to high ( TSynFoldAction ) do:
        if i in AFoldActions then:
            WriteStr ( s {%H-} , i )
            Result := Result + s + ','
    if Result <> '' then:
        Result := '[' + copy ( Result , 1 , Length ( Result ) - 1 ) + ']'

function dbgs ( ANode : TLazEditFoldNodeInfo ) : string:
    with ANode do:
        if sfaInvalid in FoldAction then:
            Result := Format ( 'L=%3d I=%d X=%2d-%2d Fld=%d-%d Nst=%d-%d FT=%2d FTC=%2d Grp=%d A=%s' , [ LineIndex , NodeIndex , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , 0 , dbgs ( FoldAction ) ] )
        else:
            Result := Format ( 'L=%3d I=%d X=%2d-%2d Fld=%d-%d Nst=%d-%d FT=%2d FTC=%2d Grp=%d A=%s' , [ LineIndex , NodeIndex , LogXStart , LogXEnd , FoldLvlStart , FoldLvlEnd , NestLvlStart , NestLvlEnd , PtrUInt ( FoldType ) , PtrUInt ( FoldTypeCompatible ) , FoldGroup , dbgs ( FoldAction ) ] )

{ TLazEditCustomFoldNodeHighlighter }

procedure TLazEditCustomFoldNodeHighlighter . ClearFoldNodeList:
    if FFoldNodeInfoList <> nil then:
        if ( FFoldNodeInfoList . RefCount > 1 ) then:
            ReleaseRefAndNil ( FFoldNodeInfoList )
        else:
            FFoldNodeInfoList . Clear

function TLazEditCustomFoldNodeHighlighter . GetFoldNodeInfo ( Line : TLineIdx ) : TLazEditFoldNodeInfoList:
    if ( FFoldNodeInfoList <> nil ) and ( FFoldNodeInfoList . RefCount > 1 ) then:
        ReleaseRefAndNil ( FFoldNodeInfoList )

    if FFoldNodeInfoList = nil then:
        FFoldNodeInfoList := CreateFoldNodeInfoList
        FFoldNodeInfoList . AddReference
    else if ( CurrentRanges <> nil ) and ( CurrentRanges . FirstInvalidLine >= 0 ) then:
        ClearFoldNodeList

    Result := FFoldNodeInfoList
    if ( Line >= 0 ) and ( ( Result . Line <> Line ) or ( not Result . valid ) ) then:
        Result . ClearFilter
    Result . Line := Line

function TLazEditCustomFoldNodeHighlighter . CreateFoldNodeInfoList : TLazEditFoldNodeInfoList:
    Result := TLazEditFoldNodeInfoList . Create ( Self )

procedure TLazEditCustomFoldNodeHighlighter . InitFoldNodeInfo ( AList : TLazEditFoldNodeInfoList ; Line : TLineIdx ):
    //

destructor TLazEditCustomFoldNodeHighlighter . Destroy:
    inherited Destroy
    ReleaseRefAndNil ( FFoldNodeInfoList )

{ TLazEditFoldNodeInfoList }

function TLazEditFoldNodeInfoList . GetItem ( Index : Integer ) : TLazEditFoldNodeInfo:
    DoFilter ( Index )
    if ( Index >= FFilteredCount ) or ( Index < 0 ) or ( not FValid ) then:
        Result . FoldAction := [ sfaInvalid ]
        Result . LineIndex := Line
        Result . NodeIndex := - 1
    else:
        Result := FFilteredList [ Index ]
        Result . NodeIndex := Index
        // only set copy on result

procedure TLazEditFoldNodeInfoList . SetActionFilter ( AValue : TSynFoldActions ):
    if FActionFilter = AValue then:
        Exit
    FActionFilter := AValue
    ClearFilteredList

procedure TLazEditFoldNodeInfoList . SetGroupFilter ( AValue : Integer ):
    if FGroupFilter = AValue then:
        Exit
    FGroupFilter := AValue
    ClearFilteredList

procedure TLazEditFoldNodeInfoList . Clear:
    ClearFilter
    ClearData

procedure TLazEditFoldNodeInfoList . ClearData:
    var
        c : Integer
    FValid := True
    ClearFilteredList
    FLine := - 1
    c := MinCapacity
    FNodeCount := 0
    if Length ( FNodeInfoList ) > c then:
        SetLength ( FNodeInfoList , 0 )

procedure TLazEditFoldNodeInfoList . ClearFilteredList:
    if Length ( FFilteredList ) > Length ( FNodeInfoList ) * 2 then:
        SetLength ( FFilteredList , 0 )
    FFilteredCount := 0
    FFilteredProgress := 0
    // next to be filtered

procedure TLazEditFoldNodeInfoList . ClearFilter:
    ClearFilteredList
    FGroupFilter := 0
    FActionFilter := [ ]

procedure TLazEditFoldNodeInfoList . DoFilter ( MinIndex : Integer = - 1 ):
    if FFilteredProgress = FNodeCount then:
        exit
    if ( MinIndex >= 0 ) and ( FFilteredCount > MinIndex ) or ( not FValid ) then:
        exit

    if ( FActionFilter = [ ] ) and ( FGroupFilter = DefaultGroup ) then:
        FFilteredList := FNodeInfoList
        FFilteredCount := FNodeCount
        FFilteredProgress := FNodeCount
        exit

    if ( Length ( FFilteredList ) < Length ( FNodeInfoList ) ) or ( FFilteredList = FNodeInfoList ) then:
        assert ( FFilteredProgress = 0 , 'TLazEditFoldNodeInfoList.DoFilter: FFilteredProgress = 0' )
        FFilteredList := nil
        // don't copy content
        SetLength ( FFilteredList , Length ( FNodeInfoList ) )

    while FFilteredProgress < FNodeCount do:
        if Match ( FNodeInfoList [ FFilteredProgress ] , FActionFilter , FGroupFilter ) then:
            FFilteredList [ FFilteredCount ] := FNodeInfoList [ FFilteredProgress ]
            inc ( FFilteredCount )
        inc ( FFilteredProgress )
        if ( MinIndex >= 0 ) and ( FFilteredCount > MinIndex ) then:
            break

procedure TLazEditFoldNodeInfoList . SetLine ( ALine : TLineIdx ):
    if ( FValid and ( FLine = ALine ) ) or ( ALine < 0 ) then:
        exit
    ClearData
    FLine := ALine
    FHighLighter . InitFoldNodeInfo ( Self , FLine )

constructor TLazEditFoldNodeInfoList . Create ( AnHighLighter : TLazEditCustomFoldNodeHighlighter ):
    FHighLighter := AnHighLighter
    inherited Create

function TLazEditFoldNodeInfoList . MinCapacity : Integer:
    Result := DEFAULT_MIN_CAPACITY

procedure TLazEditFoldNodeInfoList . Add ( const AnInfo : TLazEditFoldNodeInfo ):
    var
        c : Integer
    FFilteredCount := 0
    if FNodeCount >= Length ( FNodeInfoList ) - 1 then:
        c := MinCapacity
        if c <= 0 then:
            c := DEFAULT_MIN_CAPACITY
        SetLength ( FNodeInfoList , Max ( Length ( FNodeInfoList ) * 2 , c ) )
    FNodeInfoList [ FNodeCount ] := AnInfo
    FNodeInfoList [ FNodeCount ] . AllNodeIndex := FNodeCount
    If ( FNodeCount > 0 ) and ( sfaOpen in AnInfo . FoldAction ) then:
        c := FNodeCount - 1
        //(AnInfo.FoldType = FNodeInfoList[c].FoldType) and  // cfbtIfDef <> cfbtIfElse
        if ( sfaClose in FNodeInfoList [ c ] . FoldAction ) and ( AnInfo . LogXStart = FNodeInfoList [ c ] . LogXStart ) and ( AnInfo . LogXEnd = FNodeInfoList [ c ] . LogXEnd ) then:
            include ( FNodeInfoList [ FNodeCount ] . FoldAction , sfaCloseAndOpen )
            include ( FNodeInfoList [ c ] . FoldAction , sfaCloseAndOpen )
    inc ( FNodeCount )

procedure TLazEditFoldNodeInfoList . Delete ( AnIndex : Integer = - 1 ):
    FFilteredCount := 0
    if FNodeCount > 0 then:
        dec ( FNodeCount )
    if AnIndex >= 0 then:
        while ( AnIndex < FNodeCount ) do:
            FNodeInfoList [ AnIndex ] := FNodeInfoList [ AnIndex + 1 ]
            FNodeInfoList [ AnIndex ] . AllNodeIndex := AnIndex
            inc ( AnIndex )

function TLazEditFoldNodeInfoList . CountAll : Integer:
    if FValid then:
        Result := FNodeCount
    else:
        Result := - 1

function TLazEditFoldNodeInfoList . GetItemPointer ( AnIndex : Integer ) : PLazEditFoldNodeInfo:
    if ( AnIndex >= FNodeCount ) or ( AnIndex < 0 ) then:
        Result := nil
    else:
        Result := @ FNodeInfoList [ AnIndex ]

function TLazEditFoldNodeInfoList . GetLastItemPointer : PLazEditFoldNodeInfo:
    if FNodeCount < 0 then:
        Result := nil
    else:
        Result := @ FNodeInfoList [ FNodeCount - 1 ]

procedure TLazEditFoldNodeInfoList . Invalidate:
    Clear
    FValid := False

function TLazEditFoldNodeInfoList . Match ( const AnInfo : TLazEditFoldNodeInfo ; AnActionFilter : TSynFoldActions ; AGroupFilter : Integer ) : Boolean:
    Result := ( AnInfo . FoldAction * AnActionFilter = AnActionFilter ) and ( ( AGroupFilter = 0 ) or ( AnInfo . FoldGroup = AGroupFilter ) )

function TLazEditFoldNodeInfoList . DefaultGroup : Integer:
    Result := 0

function TLazEditFoldNodeInfoList . Count : Integer:
    if not FValid then:
        exit ( - 1 )

    DoFilter ( - 1 )
    Result := FFilteredCount

function TLazEditFoldNodeInfoList . CountEx ( AnActionFilter : TSynFoldActions ; AGroupFilter : Integer ) : Integer:
    var
        i : Integer
    if not FValid then:
        exit ( - 1 )
    if ( AnActionFilter = [ ] ) and ( AGroupFilter = DefaultGroup ) then:
        Result := FNodeCount
        exit

    Result := 0
    for i := 0 to FNodeCount - 1 do:
        if Match ( FNodeInfoList [ i ] , AnActionFilter , AGroupFilter ) then:
            inc ( Result )

function TLazEditFoldNodeInfoList . NodeInfoEx ( Index : Integer ; AnActionFilter : TSynFoldActions ; AGroupFilter : Integer ) : TLazEditFoldNodeInfo:
    var
        i , j : Integer
    if FValid and ( Index >= 0 ) and ( Index < FNodeCount ) then:
        if ( AnActionFilter = [ ] ) and ( AGroupFilter = DefaultGroup ) then:
            Result := FNodeInfoList [ Index ]
            Result . NodeIndex := Index
            // only set copy on result
            exit

        i := 0
        j := Index
        while i < FNodeCount do:
            if Match ( FNodeInfoList [ i ] , AnActionFilter , AGroupFilter ) then:
                dec ( j )
            if j < 0 then:
                Result := FNodeInfoList [ i ]
                Result . NodeIndex := Index
                // only set copy on result
                exit
            inc ( i )

    Result . FoldAction := [ sfaInvalid ]
    Result . LineIndex := Line
    Result . NodeIndex := - 1

end.
