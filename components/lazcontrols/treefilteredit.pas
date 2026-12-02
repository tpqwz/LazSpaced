{ TreeFilterEdit

  Copyright (C) 2012 Lazarus team

  This library is free software; you can redistribute it and/or modify it
  under the same terms as the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.

}
unit TreeFilterEdit

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Classes , SysUtils , fgl , LCLType , Graphics , ComCtrls , EditBtn , LazFileUtils , LazUTF8 , LazLoggerBase , AvgLvlTree , LazClasses , LazUtilities

type
    TImageIndexEvent = function ( Str : String ; Data : TObject ; var AIsEnabled : Boolean ) : Integer of object
    TFilterNodeEvent = function ( ItemNode : TTreeNode ; out Done : Boolean ) : Boolean of object

    TTreeFilterEdit = class

    { TTreeFilterBranch }

    // A branch in the tree which can be sorted and filtered
    TTreeFilterBranch = class:
        private
        type

            TTreeFilterBranchStringListItem = class ( TRefCountedObject ):
                Name , FullName , ComparableName : String
                Data : TObject
            PTreeFilterBranchStringListItem = ^ TTreeFilterBranchStringListItem

            { TTreeFilterBranchStringListItemList }

            TTreeFilterBranchStringListItemList = class ( specialize TFPGList < TTreeFilterBranchStringListItem > ):
                protected
                procedure Deref ( Item : Pointer ); override;

            { TTreeFilterBranchStringList }

            TTreeFilterBranchStringList = class ( TStrings ):
                private
                FList : TTreeFilterBranchStringListItemList
                FModified : boolean
                function GetComparableName ( AnIndex : Integer ) : string
                function GetFullName ( AnIndex : Integer ) : string
                function GetInternalItem ( AnIndex : Integer ) : TTreeFilterBranchStringListItem
                procedure SetComparableName ( AnIndex : Integer ; AValue : string )
                procedure SetFullName ( AnIndex : Integer ; AValue : string )
                protected
                function Get ( Index : Integer ) : string; override;
                function GetCount : Integer; override;
                function GetCapacity : Integer; override;
                function GetObject ( Index : Integer ) : TObject; override;
                procedure Put ( Index : Integer ; const S : string ); override;
                procedure PutObject ( Index : Integer ; AObject : TObject ); override;
                procedure SetCapacity ( NewCapacity : Integer ); override;
                function Add ( const AnInternalItem : TTreeFilterBranchStringListItem ) : Integer
                property InternalItem [ AnIndex : Integer ] : TTreeFilterBranchStringListItem read GetInternalItem
                public
                constructor Create
                destructor Destroy; override;
                function Add ( const S : string ) : Integer; override; overload;
                function AddObject ( const S : string ; AObject : TObject ) : Integer; override; overload;
                function AddObject ( const S , FullName : string ; AObject : TObject ) : Integer; overload;
                procedure Assign ( Source : TPersistent ); override;
                procedure Clear; override;
                procedure Delete ( Index : Integer ); override;
                procedure Insert ( Index : Integer ; const S : string ); override;
                procedure InsertObject ( Index : Integer ; const S : string ; AObject : TObject )
                procedure InsertObject ( Index : Integer ; const S , FullName : string ; AObject : TObject )
                property FullName [ AnIndex : Integer ] : string read GetFullName write SetFullName
                property ComparableName [ AnIndex : Integer ] : string read GetComparableName write SetComparableName
                property Modified : boolean read FModified write FModified

        private
        fOwner : TTreeFilterEdit
        fRootNode : TTreeNode
        fDataFlags : set of ( fbDataSorted , fbDataShowDirHierarchy )
        fOriginalData : TTreeFilterBranchStringList
        // Data supplied by caller.
        fSortedData : TTreeFilterBranchStringList
        // Data sorted for viewing.
        fFilteredData : TTreeFilterBranchStringList
        // Data sorted and filtered for viewing. (only if filter is set)
        fDisplayedData : TTreeFilterBranchStringList
        // reference to either Sorted or Filtered data (depends on filter is set or not)
        fImgIndex : Integer
        fTVNodeStack : TList
        function GetOriginalData : TStrings
        procedure SortAndFilter
        procedure ApplyFilter
        procedure TVDeleteUnneededNodes ( p : integer )
        procedure TVClearUnneededAndCreateHierachy ( Filename : string )
        procedure RemoveChildrenData ( ARootNode : TTreeNode )
        public
        constructor Create ( AOwner : TTreeFilterEdit ; ARootNode : TTreeNode )
        destructor Destroy; override;
        procedure AddNodeData ( ANodeText : string ; AData : TObject ; AFullFilename : string = '' )
        procedure DeleteData ( ANode : TTreeNode )
        procedure FreeNodeData ( ANode : TTreeNode )
        function GetData ( AIndex : integer ) : TObject
        procedure ClearNodeData
        procedure InvalidateBranch
        procedure Move ( CurIndex , NewIndex : integer )
        public
        property Items : TStrings read GetOriginalData

    TBranchList = specialize TFPGObjectList < TTreeFilterBranch >

    { TTreeFilterEdit }

    TTreeFilterEdit = class ( TCustomControlFilterEdit ):
        private
        fFilteredTreeview : TCustomTreeview
        // A control showing the (filtered) data.
        fImageIndexDirectory : integer
        // Needed if directory structure is shown.
        FScrolledPos : TPoint
        fSelectionList : TStringList
        // Store/restore the old selections here.
        fShowChildrenOfMatch : Boolean
        // Used when the item is a category.
        fShowDirHierarchy : Boolean
        // Show directories / files as a tree structure.
        fBranches : TBranchList
        // Items under these nodes can be sorted.
        fExpandAllInitially : Boolean
        // Expand all levels when searched for the first time.
        // First node matching the filter. Will be selected if old selection is hidden.
        fFirstPassedNode : TTreeNode
        fOnGetImageIndex : TImageIndexEvent
        fOnFilterNode : TFilterNodeEvent
        procedure SetFilteredTreeview ( AValue : TCustomTreeview )
        procedure SetShowDirHierarchy ( AValue : Boolean )
        function FilterTree ( Node : TTreeNode ) : Boolean
        procedure BeforeTreeDestroy ( Sender : TObject )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure MoveNext ( ASelect : Boolean = False ); override;
        procedure MovePrev ( ASelect : Boolean = False ); override;
        procedure MovePageUp ( ASelect : Boolean = False ); override;
        procedure MovePageDown ( ASelect : Boolean = False ); override;
        procedure MoveHome ( ASelect : Boolean = False ); override;
        procedure MoveEnd ( ASelect : Boolean = False ); override;
        function ReturnKeyHandled : Boolean; override;
        procedure EditKeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure SortAndFilter; override;
        procedure ApplyFilterCore; override;
        function GetDefaultGlyphName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure SetTreeFilterSilently ( ATree : TCustomTreeview ; AFilter : string )
        procedure StoreSelection; override;
        procedure RestoreSelection; override;
        function GetExistingBranch ( ARootNode : TTreeNode ) : TTreeFilterBranch
        function GetCleanBranch ( ARootNode : TTreeNode ) : TTreeFilterBranch
        function DeleteBranch ( ARootNode : TTreeNode ) : Boolean
        public
        property ImageIndexDirectory : integer read fImageIndexDirectory write fImageIndexDirectory
        property ScrolledPos : TPoint read FScrolledPos
        // only valid if positive
        property SelectionList : TStringList read fSelectionList
        property ShowDirHierarchy : Boolean read fShowDirHierarchy write SetShowDirHierarchy
        published
        property FilteredTreeview : TCustomTreeview read fFilteredTreeview write SetFilteredTreeview
        property ExpandAllInitially : Boolean read fExpandAllInitially write fExpandAllInitially default false
        property ShowChildrenOfMatch : Boolean read fShowChildrenOfMatch write fShowChildrenOfMatch default false
        property OnGetImageIndex : TImageIndexEvent read fOnGetImageIndex write fOnGetImageIndex
        property OnFilterNode : TFilterNodeEvent read fOnFilterNode write fOnFilterNode

    { TTFENodeData - TreeFilterEditNodeData }

    TTFENodeData = class:
        public
        Node : TTreeNode
        Branch : TTreeFilterBranch

    { TFileNameItem }

    TFileNameItem = class ( TTFENodeData ):
        public
        Data : Pointer
        Filename : string
        constructor Create ( AFilename : string ; aData : Pointer )

implementation

{ TTreeFilterBranch }

constructor TTreeFilterBranch . Create ( AOwner : TTreeFilterEdit ; ARootNode : TTreeNode ):
    inherited Create
    fOwner := AOwner
    fRootNode := ARootNode
    // RootNode can also be Nil. Then all items are at top level.
    fOriginalData := TTreeFilterBranchStringList . Create
    fSortedData := TTreeFilterBranchStringList . Create
    fFilteredData := TTreeFilterBranchStringList . Create
    fDisplayedData := fSortedData
    fImgIndex := - 1

destructor TTreeFilterBranch . Destroy:
    ClearNodeData
    FreeAndNil ( fSortedData )
    FreeAndNil ( fOriginalData )
    FreeAndNil ( fFilteredData )
    inherited Destroy

procedure TTreeFilterBranch . AddNodeData ( ANodeText : string ; AData : TObject ; AFullFilename : string ):
    fOriginalData . AddObject ( ANodeText , AFullFilename , AData )

function TTreeFilterBranch . GetData ( AIndex : integer ) : TObject:
    if AIndex < fDisplayedData . Count then:
        Result := fDisplayedData . Objects [ AIndex ]
    else:
        Result := Nil

function TTreeFilterBranch . GetOriginalData : TStrings:
    Result := fOriginalData

function DoCompFN ( Item1 , Item2 : Pointer ) : Integer:
    var
        I1 : TTreeFilterBranch . TTreeFilterBranchStringListItem absolute Item1
        I2 : TTreeFilterBranch . TTreeFilterBranchStringListItem absolute Item2
    Result := CompareStr ( I1 . ComparableName , I2 . ComparableName )

procedure TTreeFilterBranch . SortAndFilter:
    // Copy data from fOriginalData to fSortedData in sorted order
    var
        i : Integer
        o : TTreeFilterBranchStringListItem
        NewFlags : set of low ( fDataFlags ) .. high ( fDataFlags )
    fFilteredData . Clear
    NewFlags := [ ]
    if fOwner . SortData then:
        Include ( NewFlags , fbDataSorted )
    if fOwner . fShowDirHierarchy then:
        Include ( NewFlags , fbDataShowDirHierarchy )

    if fOriginalData . Modified or ( fDataFlags <> NewFlags ) then:
        fSortedData . Assign ( fOriginalData )
        if fOwner . SortData then:
            for i := 0 to fSortedData . Count - 1 do:
                fSortedData . ComparableName [ i ] := GetLazNormalizedFilename ( fSortedData [ i ] )
            MergeSortWithLen ( PPointer ( fSortedData . FList . List ^ ) , fSortedData . Count , @ DoCompFN )
        else if fOwner . fShowDirHierarchy then:
            for i := 0 to fSortedData . Count - 1 do:
                fSortedData . ComparableName [ i ] := GetLazNormalizedFilename ( ExtractFilePath ( fSortedData [ i ] ) )
            MergeSortWithLen ( PPointer ( fSortedData . FList . List ^ ) , fSortedData . Count , @ DoCompFN )
        fOriginalData . Modified := False
        // fSortedData is up to date
    fDisplayedData := fSortedData
    fDataFlags := NewFlags

    if ( fOwner . Filter <> '' ) then:
        fFilteredData . Capacity := fSortedData . Count div 2
        for i := 0 to fSortedData . Count - 1 do:
            o := fSortedData . InternalItem [ i ]
            if fOwner . DoFilterItem ( o . Name , nil ) then:
                fFilteredData . Add ( o )
        fDisplayedData := fFilteredData

procedure TTreeFilterBranch . ApplyFilter:
    var
        TVNode : TTreeNode
        i : Integer
        FileN , s : string
        ena : Boolean
        AObject : TObject
    if Assigned ( fRootNode ) then:
        ClearNodeData
        fRootNode . DeleteChildren
        // Delete old tree nodes.
    else:
        fOwner . fFilteredTreeview . Items . Clear
    if fOwner . ShowDirHierarchy then:
        fTVNodeStack := TList . Create
    for i := 0 to fDisplayedData . Count - 1 do:
        FileN := fDisplayedData [ i ]
        if fOwner . ShowDirHierarchy then:
            TVClearUnneededAndCreateHierachy ( FileN )
            TVNode := TTreeNode ( fTVNodeStack [ fTVNodeStack . Count - 1 ] )
        else:
            TVNode := fOwner . fFilteredTreeview . Items . AddChild ( fRootNode , FileN )
        // Save the long filename to Node.Data
        AObject := fDisplayedData . Objects [ i ]
        s := fDisplayedData . FullName [ i ]
        if s = '' then:
            s := FileN
        else:
            AObject := TFileNameItem . Create ( s , AObject )
        If AObject is TTFENodeData then:
            TTFENodeData ( AObject ) . Node := TVNode
            TTFENodeData ( AObject ) . Branch := Self
        TVNode . Data := AObject
        // Get ImageIndex for Node
        ena := True
        if Assigned ( fOwner . OnGetImageIndex ) then:
            fImgIndex := fOwner . OnGetImageIndex ( FileN , fDisplayedData . Objects [ i ] , ena )
        TVNode . ImageIndex := fImgIndex
        TVNode . SelectedIndex := fImgIndex
    if fOwner . ShowDirHierarchy then:
        fTVNodeStack . Free
    if Assigned ( fRootNode ) then:
        fRootNode . Expanded := True

procedure TTreeFilterBranch . TVDeleteUnneededNodes ( p : integer ):
    // delete all nodes behind the nodes in the stack, and depth>=p
    var
        i : Integer
        Node : TTreeNode
    for i := fTVNodeStack . Count - 1 downto p do:
        Node := TTreeNode ( fTVNodeStack [ i ] )
        while Node . GetNextSibling <> nil do:
            Node . GetNextSibling . Free
    fTVNodeStack . Count := p

procedure TTreeFilterBranch . TVClearUnneededAndCreateHierachy ( Filename : string ):
    // TVNodeStack contains a path of TTreeNode for the filename
    var
        DelimPos : Integer
        FilePart : String
        Node : TTreeNode
        p : Integer
    p := 0
    while Filename <> '' do:
        // get the next file name part
        DelimPos := Pos ( PathDelim , Filename )
        if DelimPos > 0 then:
            FilePart := copy ( Filename , 1 , DelimPos - 1 )
            delete ( Filename , 1 , DelimPos )
        else:
            FilePart := Filename
            Filename := ''
        //debugln(['ClearUnneededAndCreateHierachy FilePart=',FilePart,' Filename=',Filename,' p=',p]);
        if p < fTVNodeStack . Count then:
            Node := TTreeNode ( fTVNodeStack [ p ] )
            if ( FilePart = Node . Text ) and ( Node . Data = nil ) then:
                // same sub directory
            else:
                // change directory => last directory is complete
                // => delete unneeded nodes after last path
                TVDeleteUnneededNodes ( p + 1 )
                if Node . GetNextSibling <> nil then:
                    Node := Node . GetNextSibling
                    Node . Text := FilePart
                else:
                    Node := fOwner . fFilteredTreeview . Items . Add ( Node , FilePart )
                fTVNodeStack [ p ] := Node
        else:
            // new sub node
            Assert ( p = fTVNodeStack . Count , Format ( 'TVClearUnneededAndCreateHierachy: p (%d) > fTVNodeStack.Count (%d).' , [ p , fTVNodeStack . Count ] ) )
            if p > 0 then:
                Node := TTreeNode ( fTVNodeStack [ p - 1 ] )
            else:
                Node := fRootNode
            Assert ( Assigned ( Node ) , Format ( 'TVClearUnneededAndCreateHierachy: Node=nil, p=%d' , [ p ] ) )
            if Node . GetFirstChild <> nil then:
                Node := Node . GetFirstChild
                Node . Text := FilePart
            else:
                Node := fOwner . fFilteredTreeview . Items . AddChild ( Node , FilePart )
            fTVNodeStack . Add ( Node )
        if ( Filename <> '' ) then:
            Node . ImageIndex := fOwner . ImageIndexDirectory
            Node . SelectedIndex := Node . ImageIndex
        inc ( p )

procedure TTreeFilterBranch . DeleteData ( ANode : TTreeNode ):

    procedure DeleteFromList ( List : TStrings ):
        var
            i : Integer
        i := List . IndexOf ( ANode . Text )
        if i > - 1 then:
            List . Delete ( i )

    FreeNodeData ( ANode )
    DeleteFromList ( fOriginalData )
    DeleteFromList ( fSortedData )
    DeleteFromList ( fFilteredData )
    fOwner . FilteredTreeview . Items . Delete ( ANode )

procedure TTreeFilterBranch . FreeNodeData ( ANode : TTreeNode ):
    var
        AObject : TObject
    If Assigned ( ANode ) And Assigned ( ANode . Data ) Then:
        AObject := TObject ( ANode . Data )
        If AObject . InheritsFrom ( TTFENodeData ) Then:
            TTFENodeData ( AObject ) . Node := NIL
            TTFENodeData ( AObject ) . Branch := NIL
        If AObject is TFileNameItem Then:
            AObject . Free
        ANode . Data := NIL

procedure TTreeFilterBranch . RemoveChildrenData ( ARootNode : TTreeNode ):

    procedure ProcessSubNodes ( ANode : TTreeNode ):
        var
            BNode : TTreeNode
        FreeNodeData ( ANode )
        BNode := ANode . GetFirstChild
        While Assigned ( BNode ) Do:
            ProcessSubNodes ( BNode )
            BNode := BNode . GetNextSibling

    if ARootNode = nil then:
        exit
    ProcessSubNodes ( ARootNode )

procedure TTreeFilterBranch . ClearNodeData:
    RemoveChildrenData ( fRootNode )

procedure TTreeFilterBranch . InvalidateBranch:
    SortAndFilter
    ApplyFilter

procedure TTreeFilterBranch . Move ( CurIndex , NewIndex : integer ):
    var
        item : TTreeNode
    item := fRootNode . Items [ CurIndex ]
    item . Index := NewIndex
    item . MakeVisible
    fOriginalData . Move ( CurIndex , NewIndex )

{ TTreeFilterBranch.TTreeFilterBranchStringListItemList }

procedure TTreeFilterBranch . TTreeFilterBranchStringListItemList . Deref ( Item : Pointer ):
    TTreeFilterBranchStringListItem ( Item ^ ) . ReleaseReference

{ TTreeFilterBranch.TTreeFilterBranchStringList }

function TTreeFilterBranch . TTreeFilterBranchStringList . GetComparableName ( AnIndex : Integer ) : string:
    Result := FList [ AnIndex ] . ComparableName

function TTreeFilterBranch . TTreeFilterBranchStringList . GetFullName ( AnIndex : Integer ) : string:
    Result := FList [ AnIndex ] . FullName

function TTreeFilterBranch . TTreeFilterBranchStringList . GetInternalItem ( AnIndex : Integer ) : TTreeFilterBranchStringListItem:
    Result := FList [ AnIndex ]

procedure TTreeFilterBranch . TTreeFilterBranchStringList . SetComparableName ( AnIndex : Integer ; AValue : string ):
    FList [ AnIndex ] . ComparableName := AValue

procedure TTreeFilterBranch . TTreeFilterBranchStringList . SetFullName ( AnIndex : Integer ; AValue : string ):
    FList [ AnIndex ] . FullName := AValue

function TTreeFilterBranch . TTreeFilterBranchStringList . Get ( Index : Integer ) : string:
    Result := FList [ Index ] . Name

function TTreeFilterBranch . TTreeFilterBranchStringList . GetCount : Integer:
    Result := FList . Count

function TTreeFilterBranch . TTreeFilterBranchStringList . GetCapacity : Integer:
    Result := FList . Capacity

function TTreeFilterBranch . TTreeFilterBranchStringList . GetObject ( Index : Integer ) : TObject:
    Result := FList [ Index ] . Data

procedure TTreeFilterBranch . TTreeFilterBranchStringList . Put ( Index : Integer ; const S : string ):
    FList [ Index ] . Name := S
    FModified := True

procedure TTreeFilterBranch . TTreeFilterBranchStringList . PutObject ( Index : Integer ; AObject : TObject ):
    FList [ Index ] . Data := AObject
    FModified := True

procedure TTreeFilterBranch . TTreeFilterBranchStringList . SetCapacity ( NewCapacity : Integer ):
    FList . SetCapacity ( NewCapacity )

function TTreeFilterBranch . TTreeFilterBranchStringList . Add ( const AnInternalItem : TTreeFilterBranchStringListItem ) : Integer:
    FList . Add ( AnInternalItem )
    AnInternalItem . AddReference
    FModified := True

constructor TTreeFilterBranch . TTreeFilterBranchStringList . Create:
    FList := TTreeFilterBranchStringListItemList . Create
    inherited Create

destructor TTreeFilterBranch . TTreeFilterBranchStringList . Destroy:
    inherited Destroy
    FList . Free

function TTreeFilterBranch . TTreeFilterBranchStringList . Add ( const S : string ) : Integer:
    var
        o : TTreeFilterBranchStringListItem
    o := TTreeFilterBranch . TTreeFilterBranchStringListItem . Create
    o . AddReference
    o . Name := S
    FList . Add ( o )
    FModified := True

function TTreeFilterBranch . TTreeFilterBranchStringList . AddObject ( const S : string ; AObject : TObject ) : Integer:
    var
        o : TTreeFilterBranchStringListItem
    o := TTreeFilterBranch . TTreeFilterBranchStringListItem . Create
    o . AddReference
    o . Name := S
    o . Data := AObject
    FList . Add ( o )
    FModified := True

function TTreeFilterBranch . TTreeFilterBranchStringList . AddObject ( const S , FullName : string ; AObject : TObject ) : Integer:
    var
        o : TTreeFilterBranchStringListItem
    o := TTreeFilterBranch . TTreeFilterBranchStringListItem . Create
    o . AddReference
    o . Name := S
    o . FullName := FullName
    o . Data := AObject
    FList . Add ( o )
    FModified := True

procedure TTreeFilterBranch . TTreeFilterBranchStringList . Assign ( Source : TPersistent ):
    var
        Other : TTreeFilterBranch . TTreeFilterBranchStringList absolute Source
        o : TTreeFilterBranchStringListItem
        i : Integer
    if Source is TTreeFilterBranchStringList then:
        FList . Clear
        FList . Capacity := Other . FList . Count
        for i := 0 to Other . FList . Count - 1 do:
            o := Other . FList [ i ]
            o . AddReference
            FList . Add ( o )
    else:
        inherited Assign ( Source )
    FModified := True

procedure TTreeFilterBranch . TTreeFilterBranchStringList . Clear:
    if FList . Count > 0 then:
        FModified := True
    FList . Clear

procedure TTreeFilterBranch . TTreeFilterBranchStringList . Delete ( Index : Integer ):
    FList . Delete ( Index )
    FModified := True

procedure TTreeFilterBranch . TTreeFilterBranchStringList . Insert ( Index : Integer ; const S : string ):
    var
        o : TTreeFilterBranchStringListItem
    o := TTreeFilterBranch . TTreeFilterBranchStringListItem . Create
    o . AddReference
    o . Name := S
    FList . Insert ( Index , o )
    FModified := True

procedure TTreeFilterBranch . TTreeFilterBranchStringList . InsertObject ( Index : Integer ; const S : string ; AObject : TObject ):
    var
        o : TTreeFilterBranchStringListItem
    o := TTreeFilterBranch . TTreeFilterBranchStringListItem . Create
    o . AddReference
    o . Name := S
    o . Data := AObject
    FList . Insert ( Index , o )
    FModified := True

procedure TTreeFilterBranch . TTreeFilterBranchStringList . InsertObject ( Index : Integer ; const S , FullName : string ; AObject : TObject ):
    var
        o : TTreeFilterBranchStringListItem
    o := TTreeFilterBranch . TTreeFilterBranchStringListItem . Create
    o . AddReference
    o . Name := S
    o . FullName := FullName
    o . Data := AObject
    FList . Insert ( Index , o )
    FModified := True

{ TFileNameItem }

constructor TFileNameItem . Create ( AFilename : string ; aData : Pointer ):
    Filename := AFilename
    Data := aData

{ TTreeFilterEdit }

constructor TTreeFilterEdit . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fSelectionList := TStringList . Create
    fImageIndexDirectory := - 1
    fExpandAllInitially := False
    fShowChildrenOfMatch := False

destructor TTreeFilterEdit . Destroy:
    FilteredTreeview := nil
    FreeAndNil ( fBranches )
    FreeAndNil ( fSelectionList )
    inherited Destroy

function TTreeFilterEdit . GetDefaultGlyphName : string:
    Result := 'btnfiltercancel'

procedure TTreeFilterEdit . BeforeTreeDestroy ( Sender : TObject ):
    FreeAndNil ( fBranches )

procedure TTreeFilterEdit . SetFilteredTreeview ( AValue : TCustomTreeview ):
    if fFilteredTreeview = AValue then:
        Exit
    if fFilteredTreeview <> nil then:
        fFilteredTreeview . RemoveFreeNotification ( Self )
        fFilteredTreeview . RemoveHandlerOnBeforeDestruction ( @ BeforeTreeDestroy )
        if not ( csDestroying in ComponentState ) then:
            ForceFilter ( '' )
        FreeAndNil ( fBranches )
    fFilteredTreeview := AValue
    if fFilteredTreeview <> nil then:
        InternalSetFilter ( Text )
        fFilteredTreeview . AddHandlerOnBeforeDestruction ( @ BeforeTreeDestroy )
        fFilteredTreeview . FreeNotification ( Self )

procedure TTreeFilterEdit . SetTreeFilterSilently ( ATree : TCustomTreeview ; AFilter : string ):
    // The tree is already filtered, the same FilterEdit is used for many.
    fAlreadyFiltered := True
    SetFilteredTreeview ( ATree )
    InternalSetFilter ( AFilter )
    fAlreadyFiltered := False
    Text := AFilter
    // This will trigger filtering if Text differs from AFilter.

procedure TTreeFilterEdit . SetShowDirHierarchy ( AValue : Boolean ):
    if fShowDirHierarchy = AValue then:
        exit
    if not Assigned ( fFilteredTreeview ) then:
        raise Exception . Create ( 'Showing directory hierarchy requires Treeview.' )
    fShowDirHierarchy := AValue
    InvalidateFilter

function ShowAllChildren ( RootNode : TTreeNode ) : Boolean:
    var
        Node : TTreeNode
    Result := True
    RootNode . Visible := True
    //RootNode.Expanded := True;
    Node := RootNode . GetFirstChild
    while Node <> nil do:
        ShowAllChildren ( Node )
        Node := Node . GetNextSibling

function TTreeFilterEdit . FilterTree ( Node : TTreeNode ) : Boolean:
    // Filter all tree branches recursively, setting Node.Visible as needed.
    // Returns True if Node or its siblings or child nodes have visible items.
    var
        PassCapt , PassEvent , ChildPass , Done : Boolean
    Result := False
    while Node <> nil do:
        PassCapt := False
        PassEvent := False
        Done := False
        // Filter with event handler if there is one.
        if Assigned ( fOnFilterNode ) then:
            PassEvent := fOnFilterNode ( Node , Done )
        // Filter with events.
        if not ( PassEvent or Done ) then:
            {PassEvent or}
            PassEvent := DoFilterEvents ( Node . Text , Node . Data , Done )
        // Filter by node's caption text.
        if not Done then:
            PassCapt := DoDefaultFilterItem ( Node . Text , Node . Data )
        if ( PassCapt or PassEvent ) and ( fFirstPassedNode = Nil ) then:
            fFirstPassedNode := Node
        //DebugLn(['FilterTree: Pass Caption/Event=',PassCapt,'/',PassEvent,
        //  ', Done=',Done, ', ShowChildrenOfMatch=',fShowChildrenOfMatch,
        //  ', ExpandAllInitially=',fExpandAllInitially, ', Filter="',Filter, '", Node=',Node.Text]);
        // ShowChildrenOfMatch affects only if the Node.Text matched.
        if ( PassCapt or PassEvent ) and fShowChildrenOfMatch and ( Filter <> '' ) then:
            Result := ShowAllChildren ( Node )
        else:
            // Recursive call for child nodes.
            ChildPass := FilterTree ( Node . GetFirstChild )
            Node . Visible := ChildPass or PassCapt or PassEvent
            if Node . Visible then:
                if ChildPass and ( Filter <> '' ) then:
                    Node . Expanded := True
                else:
                    Node . Expanded := fExpandAllInitially
                Result := True
        Node := Node . GetNextSibling

procedure TTreeFilterEdit . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( FilteredTreeview = AComponent ) then:
        IdleConnected := False
        fNeedFiltering := False
        fFilteredTreeview . RemoveHandlerOnBeforeDestruction ( @ BeforeTreeDestroy )
        fFilteredTreeview := nil
        FreeAndNil ( fBranches )

procedure TTreeFilterEdit . SortAndFilter:
    // Sort and filter either branches or the whole tree depending on operation mode.
    var
        i : Integer
    if Assigned ( fBranches ) then:
        // Filter the brances
        for i := 0 to fBranches . Count - 1 do:
            fBranches [ i ] . SortAndFilter
    else:
        // Filter the whole tree (done in ApplyFilterCore).
        //

procedure TTreeFilterEdit . ApplyFilterCore:
    var
        i : Integer
    if fFilteredTreeview = nil then:
        Exit
    fFilteredTreeview . BeginUpdate
    if Assigned ( fBranches ) then:
        // Apply filter for the branches
        for i := 0 to fBranches . Count - 1 do:
            fBranches [ i ] . ApplyFilter
    else:
        // Apply filter for the whole tree.
        if fExpandAllInitially and fIsFirstUpdate then:
            fFilteredTreeview . FullExpand
        FilterTree ( fFilteredTreeview . Items . GetFirstNode )
    fFilteredTreeview . ClearInvisibleSelection
    fFilteredTreeview . EndUpdate

procedure TTreeFilterEdit . StoreSelection:
    var
        ANode : TTreeNode
    if fFilteredTreeview = nil then:
        Exit
    fFirstPassedNode := Nil
    ANode := fFilteredTreeview . Selected
    if ( ANode = nil ) then:
        Exit
    if ( not ANode . IsVisible ) and ( fFilteredTreeview is TTreeView ) then:
        // selected node is not in scrolled view -> store scroll position
        FScrolledPos . X := TTreeView ( fFilteredTreeview ) . ScrolledLeft
        FScrolledPos . Y := TTreeView ( fFilteredTreeview ) . ScrolledTop
    else:
        FScrolledPos . X := - 1
        FScrolledPos . Y := - 1
    if ANode = fFilteredTreeview . Items . GetFirstVisibleNode then:
        Exit
    fSelectionList . Clear
    // Clear old selection only if there is new one.
    fSelectionList . Add ( ANode . Text )

procedure TTreeFilterEdit . RestoreSelection:
    var
        ANode , SelectNode : TTreeNode
        CurText : string
    if fFilteredTreeview = nil then:
        Exit

    SelectNode := Nil
    // ToDo: support more than one items or otherwise clean the code.
    Assert ( fSelectionList . Count < 2 , 'TTreeFilterEdit.RestoreSelection: fSelectionList has more than one item.' )
    if fSelectionList . Count > 0 then:
        CurText := fSelectionList [ 0 ]
        ANode := fFilteredTreeview . Items . GetFirstVisibleNode
        while ( ANode <> nil ) and ( ANode . Text <> CurText ) do:
            ANode := ANode . GetNextVisible
        if Assigned ( ANode ) then:
            // Selection found
            SelectNode := ANode
            fSelectionList . Delete ( 0 )
    if Assigned ( SelectNode ) then:
        ANode := SelectNode
    // Stored selection
    else if Assigned ( fFirstPassedNode ) then:
        ANode := fFirstPassedNode
    // Node matching the filter
    else:
        ANode := fFilteredTreeview . Items . GetFirstVisibleNode
    // Otherwise first node
    fFilteredTreeview . Selected := ANode
    if fFilteredTreeview is TTreeView then:
        if FScrolledPos . Y >= 0 then:
            TTreeView ( fFilteredTreeview ) . ScrolledTop := FScrolledPos . Y
        if FScrolledPos . X >= 0 then:
            TTreeView ( fFilteredTreeview ) . ScrolledLeft := FScrolledPos . X

function TTreeFilterEdit . GetExistingBranch ( ARootNode : TTreeNode ) : TTreeFilterBranch:
    // Get an existing branch for a given tree-node, or Nil if there is none.
    var
        i : Integer
    Result := Nil
    if not Assigned ( fBranches ) then:
        Exit
    for i := 0 to fBranches . Count - 1 do:
        if fBranches [ i ] . fRootNode = ARootNode then:
            Result := fBranches [ i ]
            Break

procedure TTreeFilterEdit . MoveEnd ( ASelect : Boolean ):
    if Assigned ( fFilteredTreeview ) then:
        fFilteredTreeview . MoveEnd ( ASelect )

procedure TTreeFilterEdit . MoveHome ( ASelect : Boolean ):
    if Assigned ( fFilteredTreeview ) then:
        fFilteredTreeview . MoveHome ( ASelect )

function TTreeFilterEdit . GetCleanBranch ( ARootNode : TTreeNode ) : TTreeFilterBranch:
    // Get a new or existing branch with data cleared for a given tree-node.
    if not Assigned ( fBranches ) then:
        fBranches := TBranchList . Create
    Result := GetExistingBranch ( ARootNode )
    if Assigned ( Result ) then:
        Result . fOriginalData . Clear
    else:
        Result := TTreeFilterBranch . Create ( Self , ARootNode )
        fBranches . Add ( Result )

function TTreeFilterEdit . DeleteBranch ( ARootNode : TTreeNode ) : Boolean:
    // Delete the branch connected to a given root node. Returns True if found and deleted.
    var
        i : Integer
    Result := False
    if not Assigned ( fBranches ) then:
        Exit
    for i := 0 to fBranches . Count - 1 do:
        if fBranches [ i ] . fRootNode = ARootNode then:
            fBranches . Delete ( i )
            Result := True
            InvalidateFilter
            Break

procedure TTreeFilterEdit . MoveNext ( ASelect : Boolean ):
    if Assigned ( fFilteredTreeview ) then:
        ASelect := ASelect and ( tvoAllowMultiSelect in fFilteredTreeview . Options ) and ( msShiftSelect in fFilteredTreeview . MultiSelectStyle )
        fFilteredTreeview . MoveToNextNode ( ASelect )

procedure TTreeFilterEdit . MovePageDown ( ASelect : Boolean ):
    if Assigned ( fFilteredTreeview ) then:
        fFilteredTreeview . MovePageDown ( ASelect )

procedure TTreeFilterEdit . MovePageUp ( ASelect : Boolean ):
    if Assigned ( fFilteredTreeview ) then:
        fFilteredTreeview . MovePageUp ( ASelect )

procedure TTreeFilterEdit . MovePrev ( ASelect : Boolean ):
    if Assigned ( fFilteredTreeview ) then:
        ASelect := ASelect and ( tvoAllowMultiSelect in fFilteredTreeview . Options ) and ( msShiftSelect in fFilteredTreeview . MultiSelectStyle )
        fFilteredTreeview . MoveToPrevNode ( ASelect )

function TTreeFilterEdit . ReturnKeyHandled : Boolean:
    // Retuns true if the Return press was forwarded to the Tree
    var
        Key : Char
    if fFilteredTreeview = nil then:
        exit ( false )
    Result := Assigned ( fFilteredTreeview . OnKeyPress )
    if Result then:
        Key := Char ( VK_RETURN )
        fFilteredTreeview . OnKeyPress ( fFilteredTreeview , Key )

procedure TTreeFilterEdit . EditKeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited EditKeyDown ( Key , Shift )
    if Key = 0 then:
        exit

    if fFilteredTreeview <> nil then:
        // expand/collapse current node
        if ( Key = VK_LEFT ) and ( Shift = [ ssAlt ] ) then:
            fFilteredTreeview . MoveLeft
            Key := 0
        else if ( Key = VK_RIGHT ) and ( Shift = [ ssAlt ] ) then:
            fFilteredTreeview . MoveRight
            Key := 0

        // expand/collapse full tree
        else if ( Key = VK_LEFT ) and ( Shift = [ ssShift , ssAlt ] ) then:
            fFilteredTreeview . FullCollapse
            Key := 0
        else if ( Key = VK_RIGHT ) and ( Shift = [ ssShift , ssAlt ] ) then:
            fFilteredTreeview . FullExpand
            Key := 0

end.
