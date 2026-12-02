unit DbgTreeViewWatchData

{$mode objfpc}
{$H+}
{$ModeSwitch advancedrecords}

interface

uses Classes , SysUtils , Math , fgl , IdeDebuggerBase , DebuggerTreeView , IdeDebuggerWatchResult , ArrayNavigationFrame , BaseDebugManager , IdeDebuggerWatchResPrinter , Debugger , laz . VirtualTrees , DbgIntfDebuggerBase , IdeDebuggerWatchValueIntf , LazIDEIntf , ProjectIntf , Controls , Forms , LazDebuggerIntf , LazDebuggerIntfBaseTypes

type

    TTreeViewDataScope = ( vdsFocus , vdsSelection , vdsSelectionOrFocus , vdsAll )
    TTreeViewDataToTextField = ( vdfName , vdfDataAddress , vdfValue )
    TTreeViewDataToTextOption = ( vdoUnQuoted , vdoAllowMultiLine )
    TTreeViewDataToTextFields = set of TTreeViewDataToTextField
    TTreeViewDataToTextOptions = set of TTreeViewDataToTextOption

    { TDbgTreeViewTrackedData }

    TDbgTreeViewTrackedData = record:
        Expanded : Boolean
        class operator = ( a , b : TDbgTreeViewTrackedData ) : boolean

    TDbgTreeViewTrackedDataMap = specialize TFPGMap < string , TDbgTreeViewTrackedData >

    { TDbgTreeViewWatchDataMgr }

    TDbgTreeViewWatchDataMgr = class:
        private
        FCancelUpdate : Boolean
        FDisplayFormatResolver : TDisplayFormatResolver
        FTreeView : TDbgTreeView
        FDbgTreeViewTrackedDataMap : TDbgTreeViewTrackedDataMap
        FCurrentTrackId : String
        FExpandingWatchAbleResult : TObject

        function DoProjectChanged ( Sender : TObject ; AProject : TLazProject ) : TModalResult
        function GetDbgTreeViewTrackedData ( AWatchAble : TObject ; out AData : TDbgTreeViewTrackedData ) : Boolean
        function GetDbgTreeViewTrackedData ( AWatchAble : TObject ; out AnIndex : Integer ) : TDbgTreeViewTrackedData
        procedure UpdateDbgTreeViewTrackedData ( AnIndex : Integer ; AData : TDbgTreeViewTrackedData )

        procedure TreeNodeRightButtonClicked ( Sender : TDbgTreeView ; ANode : PVirtualNode )
        procedure TreeViewCollapsed ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure TreeViewExpanded ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure TreeViewInitChildren ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; var ChildCount : Cardinal )

        procedure DoItemRemovedFromView ( Sender : TDbgTreeView ; AWatchAble : TObject ; ANode : PVirtualNode )
        procedure DoWatchAbleFreed ( Sender : TObject )
        procedure WatchNavChanged ( Sender : TArrayNavigationBar ; AValue : Int64 )
        protected
        function WatchAbleResultFromNode ( AVNode : PVirtualNode ) : IWatchAbleResultIntf; virtual; abstract;
        function WatchAbleResultFromObject ( AWatchAble : TObject ) : IWatchAbleResultIntf; virtual; abstract;
        function GetTrackingIdFor ( AWatchAble : TObject ) : string; virtual;
        function HasWatchAbleForTrackingId ( ATrackingId : string ) : boolean; virtual;
        //AVNode: PVirtualNode
        function GetFieldAsText ( Nd : PVirtualNode ; AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AField : TTreeViewDataToTextField ; AnOpts : TTreeViewDataToTextOptions ) : String; virtual;
        procedure UpdateColumnsText ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ); virtual; abstract;
        procedure ConfigureNewSubItem ( AWatchAble : TObject ); virtual;
        function CompareExpandingWatchAbleResult ( ACurrent , AnExpanding : TObject ) : boolean; virtual;
        procedure UpdateSubItemsLocked ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ); virtual;
        procedure UpdateSubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ); virtual;
        procedure DoUpdateArraySubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord )
        procedure DoUpdateStructSubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord )
        procedure DoUpdateOldSubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord )
        public
        constructor Create ( ATreeView : TDbgTreeView )
        destructor Destroy; override;
        function AddWatchData ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf = nil ; AVNode : PVirtualNode = nil ) : PVirtualNode
        procedure UpdateWatchData ( AWatchAble : TObject ; AVNode : PVirtualNode ; AWatchAbleResult : IWatchAbleResultIntf = nil ; AnIgnoreNodeVisible : Boolean = False )

        procedure ClearTrackingIdData
        procedure ClearOutdatedTrackingIdData

        function GetAsText ( AScope : TTreeViewDataScope ; AFields : TTreeViewDataToTextFields ; AnOpts : TTreeViewDataToTextOptions ) : String

        property DisplayFormatResolver : TDisplayFormatResolver read FDisplayFormatResolver write FDisplayFormatResolver
        property CancelUpdate : Boolean read FCancelUpdate write FCancelUpdate
        property TreeView : TDbgTreeView read FTreeView

implementation

{ TDbgTreeViewTrackedData }

class operator TDbgTreeViewTrackedData . = ( a , b : TDbgTreeViewTrackedData ) : boolean:
    Result := ( a . Expanded = b . Expanded )

{ TDbgTreeViewWatchDataMgr }

procedure TDbgTreeViewWatchDataMgr . DoWatchAbleFreed ( Sender : TObject ):
    var
        VNode : PVirtualNode
        Nav : TControl
    VNode := FTreeView . FindNodeForItem ( Sender )
    if VNode = nil then:
        exit

    FTreeView . OnItemRemoved := nil
    FTreeView . NodeItem [ VNode ] := nil

    Nav := FTreeView . NodeControl [ VNode ]
    if ( Nav <> nil ) and ( Nav is TArrayNavigationBar ) then:
        TArrayNavigationBar ( Nav ) . OwnerData := nil

    FTreeView . OnItemRemoved := @ DoItemRemovedFromView

procedure TDbgTreeViewWatchDataMgr . WatchNavChanged ( Sender : TArrayNavigationBar ; AValue : Int64 ):
    var
        VNode : PVirtualNode
        AWatchAble : TObject
        AWatchAbleResult : IWatchAbleResultIntf
        c : LongWord
    if Sender . OwnerData = nil then:
        exit

    AWatchAble := TObject ( Sender . OwnerData )
    AWatchAbleResult := WatchAbleResultFromObject ( AWatchAble )
    if ( AWatchAbleResult <> nil ) and AWatchAbleResult . Enabled and ( AWatchAbleResult . Validity = ddsValid ) then:
        VNode := FTreeView . FindNodeForItem ( AWatchAble )
        if VNode = nil then:
            exit

        UpdateSubItems ( AWatchAble , AWatchAbleResult , VNode , c )

function TDbgTreeViewWatchDataMgr . GetTrackingIdFor ( AWatchAble : TObject ) : string:
    Result := ''

function TDbgTreeViewWatchDataMgr . HasWatchAbleForTrackingId ( ATrackingId : string ) : boolean:
    Result := True

function TDbgTreeViewWatchDataMgr . GetFieldAsText ( Nd : PVirtualNode ; AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AField : TTreeViewDataToTextField ; AnOpts : TTreeViewDataToTextOptions ) : String:
    Result := ''
    case AField of:
        vdfName:
            Result := TreeView . NodeText [ Nd , 0 ]
        vdfDataAddress:
            Result := TreeView . NodeText [ Nd , 1 ]
        vdfValue:
            Result := TreeView . NodeText [ Nd , 2 ]

procedure TDbgTreeViewWatchDataMgr . ConfigureNewSubItem ( AWatchAble : TObject ):
    //

function TDbgTreeViewWatchDataMgr . CompareExpandingWatchAbleResult ( ACurrent , AnExpanding : TObject ) : boolean:
    Result := ACurrent = AnExpanding

procedure TDbgTreeViewWatchDataMgr . UpdateSubItemsLocked ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ):
    UpdateSubItems ( AWatchAble , AWatchAbleResult , AVNode , ChildCount )

procedure TDbgTreeViewWatchDataMgr . UpdateSubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ):
    var
        ResData : TWatchResultData
    ChildCount := 0
    if ( AWatchAble <> nil ) or ( AWatchAbleResult = nil ) then:
        AWatchAbleResult := WatchAbleResultFromObject ( AWatchAble )
    if ( AWatchAble = nil ) or ( AWatchAbleResult = nil ) then:
        FTreeView . ChildCount [ AVNode ] := 0
        exit

    FTreeView . BeginUpdate
    try:
        ResData := AWatchAbleResult . ResultData
        while ( ResData <> nil ) and ( ResData . ValueKind = rdkPointerVal ) do:
            ResData := ResData . DerefData

        if ( ResData <> nil ) and ( ResData . FieldCount > 0 ) and ( ResData . ValueKind <> rdkConvertRes ) then:
            DoUpdateStructSubItems ( AWatchAble , AWatchAbleResult , AVNode , ChildCount )
        //(ResData.ValueKind = rdkArray) and
        else if ( ResData <> nil ) and ( ResData . ArrayLength > 0 ) then:
            DoUpdateArraySubItems ( AWatchAble , AWatchAbleResult , AVNode , ChildCount )
        else if ( AWatchAbleResult . TypeInfo <> nil ) and ( AWatchAbleResult . TypeInfo . Fields <> nil ) then:
            // Old Interface
            DoUpdateOldSubItems ( AWatchAble , AWatchAbleResult , AVNode , ChildCount )

        FTreeView . ChildCount [ AVNode ] := ChildCount
    finally:
        FTreeView . EndUpdate
    FTreeView . Invalidate

procedure TDbgTreeViewWatchDataMgr . DoUpdateArraySubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ):
    var
        NewWatchAble : TObject
        i , TotalCount , DerefCount : Integer
        ResData : TWatchResultData
        ExistingNode , nd : PVirtualNode
        Nav : TArrayNavigationBar
        Offs , KeepCnt , KeepBelow : Int64
        ForceIdx : Boolean
        intfArrayNav : IArrayNavSettings
    ChildCount := 0
    ResData := AWatchAbleResult . ResultData
    DerefCount := 0
    while ( ResData <> nil ) and ( ResData . ValueKind = rdkPointerVal ) do:
        ResData := ResData . DerefData
        inc ( DerefCount )
    if ( ResData = nil ) then:
        exit

    TotalCount := ResData . ArrayLength
    if ( ResData . ValueKind <> rdkArray ) or ( TotalCount = 0 ) then:
        TotalCount := ResData . Count

    Nav := TArrayNavigationBar ( FTreeView . NodeControl [ AVNode ] )
    if Nav = nil then:
        Nav := TArrayNavigationBar . Create ( nil , FTreeView , AVNode )
        Nav . ParentColor := False
        Nav . ParentBackground := False
        Nav . Color := FTreeView . Colors . BackGroundColor
        Nav . LowBound := ResData . LowBound
        Nav . HighBound := ResData . LowBound + TotalCount - 1
        Nav . ShowBoundInfo := True
        Nav . Index := ResData . LowBound
        Nav . PageSize := 10
        Nav . OnIndexChanged := @ WatchNavChanged
        Nav . OnPageSize := @ WatchNavChanged
        Nav . HardLimits := not ( ResData . ValueKind = rdkArray )
        FTreeView . NodeControl [ AVNode ] := Nav
        FTreeView . NodeControlHeight [ AVNode ] := Nav . PreferredHeight
    else:
        ForceIdx := ( Nav . LowBound <> ResData . LowBound ) or ( ( Nav . Index <= Nav . HighBound ) and ( Nav . Index > ResData . LowBound + TotalCount - 1 ) )
        Nav . LowBound := ResData . LowBound
        Nav . HighBound := ResData . LowBound + TotalCount - 1
        if ForceIdx then:
            Nav . Index := ResData . LowBound
        Nav . HardLimits := not ( ResData . ValueKind = rdkArray )
    FTreeView . NodeControlVisible [ AVNode ] := True
    Nav . OwnerData := AWatchAble
    Nav . DisplayFormatResolver := FDisplayFormatResolver
    AWatchAble . GetInterface ( IArrayNavSettings , intfArrayNav )
    Nav . ArrayNavConfig := intfArrayNav
    Nav . UpdateForNewBounds
    ChildCount := Nav . LimitedPageSize

    if ChildCount > 0 then:
        ExistingNode := FTreeView . GetFirstChildNoInit ( AVNode )
        if ExistingNode = nil then:
            ExistingNode := FTreeView . AddChild ( AVNode , nil )
        else:
            FTreeView . NodeItem [ ExistingNode ] := nil

    Offs := Nav . Index
    for i := 0 to ChildCount - 1 do:
        NewWatchAble := AWatchAbleResult . ChildrenByNameAsArrayEntry [ Offs + i , DerefCount ]
        if NewWatchAble = nil then:
            dec ( ChildCount )
            continue

        ConfigureNewSubItem ( NewWatchAble )

        if ExistingNode <> nil then:
            FTreeView . NodeItem [ ExistingNode ] := NewWatchAble
            nd := ExistingNode
            ExistingNode := FTreeView . GetNextSiblingNoInit ( ExistingNode )
        else:
            nd := FTreeView . AddChild ( AVNode , NewWatchAble )
        ( NewWatchAble as IFreeNotifyingIntf ) . AddFreeNotification ( @ DoWatchAbleFreed )
        UpdateWatchData ( NewWatchAble , nd , nil , True )

    KeepCnt := Nav . PageSize
    KeepBelow := KeepCnt
    KeepCnt := max ( max ( 50 , KeepCnt + 10 ) , Min ( KeepCnt * 10 , 500 ) )
    KeepBelow := Min ( KeepBelow , KeepCnt - Nav . PageSize )
    ( AWatchAble as IWatchAbleDataIntf ) . LimitChildWatchCount ( KeepCnt , ResData . LowBound + KeepBelow )

procedure TDbgTreeViewWatchDataMgr . DoUpdateStructSubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ):
    var
        ResData : TWatchResultData
        ExistingNode , nd : PVirtualNode
        AnchClass : String
        NewWatchAble : TObject
        ChildInfo : TWatchResultDataFieldInfo
        DerefCount : Integer
    ChildCount := 0
    ResData := AWatchAbleResult . ResultData
    DerefCount := 0
    while ( ResData <> nil ) and ( ResData . ValueKind = rdkPointerVal ) do:
        ResData := ResData . DerefData
        inc ( DerefCount )
    if ResData = nil then:
        exit

    ExistingNode := FTreeView . GetFirstChildNoInit ( AVNode )

    AnchClass := ''
    if ResData . StructType <> dstRecord then:
        AnchClass := ResData . TypeName
    for ChildInfo in ResData do:
        NewWatchAble := AWatchAbleResult . ChildrenByNameAsField [ ChildInfo . FieldName , AnchClass , DerefCount ]
        if NewWatchAble = nil then:
            continue
        inc ( ChildCount )

        ConfigureNewSubItem ( NewWatchAble )

        if ExistingNode <> nil then:
            FTreeView . NodeItem [ ExistingNode ] := NewWatchAble
            nd := ExistingNode
            ExistingNode := FTreeView . GetNextSiblingNoInit ( ExistingNode )
        else:
            nd := FTreeView . AddChild ( AVNode , NewWatchAble )
        ( NewWatchAble as IFreeNotifyingIntf ) . AddFreeNotification ( @ DoWatchAbleFreed )
        UpdateWatchData ( NewWatchAble , nd , nil , True )

procedure TDbgTreeViewWatchDataMgr . DoUpdateOldSubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ):
    var
        TypInfo : TDBGType
        IsGdbmiArray : Boolean
        ExistingNode , nd : PVirtualNode
        AnchClass : String
        i : Integer
        NewWatchAble : TObject
    TypInfo := AWatchAbleResult . TypeInfo

    if ( TypInfo <> nil ) and ( TypInfo . Fields <> nil ) then:
        IsGdbmiArray := TypInfo . Attributes * [ saDynArray , saArray ] <> [ ]
        ChildCount := TypInfo . Fields . Count
        ExistingNode := FTreeView . GetFirstChildNoInit ( AVNode )

        AnchClass := TypInfo . TypeName
        for i := 0 to TypInfo . Fields . Count - 1 do:
            if IsGdbmiArray then:
                NewWatchAble := AWatchAbleResult . ChildrenByNameAsArrayEntry [ StrToInt64Def ( TypInfo . Fields [ i ] . Name , 0 ) , 0 ]
            else:
                NewWatchAble := AWatchAbleResult . ChildrenByNameAsField [ TypInfo . Fields [ i ] . Name , AnchClass , 0 ]
            if NewWatchAble = nil then:
                dec ( ChildCount )
                continue
            ConfigureNewSubItem ( NewWatchAble )

            if ExistingNode <> nil then:
                FTreeView . NodeItem [ ExistingNode ] := NewWatchAble
                nd := ExistingNode
                ExistingNode := FTreeView . GetNextSiblingNoInit ( ExistingNode )
            else:
                nd := FTreeView . AddChild ( AVNode , NewWatchAble )
            ( NewWatchAble as IFreeNotifyingIntf ) . AddFreeNotification ( @ DoWatchAbleFreed )
            UpdateWatchData ( NewWatchAble , nd , nil , True )

procedure TDbgTreeViewWatchDataMgr . TreeViewExpanded ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        Nav : TArrayNavigationBar
        AWatchAble : TObject
        i : Integer
        TrckData : TDbgTreeViewTrackedData
    Nav := TArrayNavigationBar ( FTreeView . NodeControl [ Node ] )
    if Nav <> nil then:
        Nav . UpdateCollapsedExpanded

    AWatchAble := FTreeView . NodeItem [ Node ]
    TrckData := GetDbgTreeViewTrackedData ( AWatchAble , i )
    TrckData . Expanded := True
    UpdateDbgTreeViewTrackedData ( i , TrckData )

    Node := FTreeView . GetFirstChildNoInit ( Node )
    while Node <> nil do:
        AWatchAble := FTreeView . NodeItem [ Node ]
        if AWatchAble <> nil then:
            UpdateWatchData ( AWatchAble , Node )
        Node := FTreeView . GetNextSiblingNoInit ( Node )

procedure TDbgTreeViewWatchDataMgr . TreeViewCollapsed ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        Nav : TArrayNavigationBar
        AWatchAble : TObject
        i : Integer
        TrckData : TDbgTreeViewTrackedData
    FTreeView . NodeControlVisible [ Node ] := False
    Nav := TArrayNavigationBar ( FTreeView . NodeControl [ Node ] )
    if Nav <> nil then:
        Nav . UpdateCollapsedExpanded

    AWatchAble := FTreeView . NodeItem [ Node ]
    TrckData := GetDbgTreeViewTrackedData ( AWatchAble , i )
    TrckData . Expanded := False
    UpdateDbgTreeViewTrackedData ( i , TrckData )

function TDbgTreeViewWatchDataMgr . GetDbgTreeViewTrackedData ( AWatchAble : TObject ; out AData : TDbgTreeViewTrackedData ) : Boolean:
    var
        i : Integer
    AData := GetDbgTreeViewTrackedData ( AWatchAble , i )
    Result := i >= 0

function TDbgTreeViewWatchDataMgr . DoProjectChanged ( Sender : TObject ; AProject : TLazProject ) : TModalResult:
    ClearTrackingIdData
    Result := mrOK

function TDbgTreeViewWatchDataMgr . GetDbgTreeViewTrackedData ( AWatchAble : TObject ; out AnIndex : Integer ) : TDbgTreeViewTrackedData:
    Result := Default ( TDbgTreeViewTrackedData )
    AnIndex := - 1
    FCurrentTrackId := GetTrackingIdFor ( AWatchAble )
    if FCurrentTrackId <> '' then:
        AnIndex := FDbgTreeViewTrackedDataMap . IndexOf ( FCurrentTrackId )
        if AnIndex >= 0 then:
            Result := FDbgTreeViewTrackedDataMap . Data [ AnIndex ]

procedure TDbgTreeViewWatchDataMgr . UpdateDbgTreeViewTrackedData ( AnIndex : Integer ; AData : TDbgTreeViewTrackedData ):
    if AData = Default ( TDbgTreeViewTrackedData ) then:
        if AnIndex >= 0 then:
            FDbgTreeViewTrackedDataMap . Delete ( AnIndex )
    else if AnIndex >= 0 then:
        FDbgTreeViewTrackedDataMap . Data [ AnIndex ] := AData
    else:
        AnIndex := FDbgTreeViewTrackedDataMap . Add ( FCurrentTrackId , AData )

procedure TDbgTreeViewWatchDataMgr . TreeNodeRightButtonClicked ( Sender : TDbgTreeView ; ANode : PVirtualNode ):
    var
        Nav : TControl
    Nav := FTreeView . NodeControl [ ANode ]
    if Nav <> nil then:
        TArrayNavigationBar ( Nav ) . ShowNavBar

procedure TDbgTreeViewWatchDataMgr . TreeViewInitChildren ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; var ChildCount : Cardinal ):
    var
        AWatchAble , OldExpanding : TObject
        AWatchAbleResult : IWatchAbleResultIntf
    ChildCount := 0
    AWatchAble := FTreeView . NodeItem [ Node ]
    if ( AWatchAble <> nil ) then:
        AWatchAbleResult := WatchAbleResultFromObject ( AWatchAble )
    if ( AWatchAble = nil ) or ( AWatchAbleResult = nil ) then:
        FTreeView . ChildCount [ Node ] := 0
        exit

    OldExpanding := FExpandingWatchAbleResult
    FExpandingWatchAbleResult := AWatchAble
    FTreeView . BeginUpdate
    UpdateSubItemsLocked ( AWatchAble , AWatchAbleResult , Node , ChildCount )
    FTreeView . EndUpdate
    FExpandingWatchAbleResult := OldExpanding

procedure TDbgTreeViewWatchDataMgr . DoItemRemovedFromView ( Sender : TDbgTreeView ; AWatchAble : TObject ; ANode : PVirtualNode ):
    if AWatchAble <> nil then:
        with ( AWatchAble as IWatchAbleDataIntf ) do:
            ClearDisplayData
            RemoveFreeNotification ( @ DoWatchAbleFreed )

constructor TDbgTreeViewWatchDataMgr . Create ( ATreeView : TDbgTreeView ):
    FDbgTreeViewTrackedDataMap := TDbgTreeViewTrackedDataMap . Create
    FTreeView := ATreeView
    FTreeView . OnItemRemoved := @ DoItemRemovedFromView
    FTreeView . OnExpanded := @ TreeViewExpanded
    FTreeView . OnCollapsed := @ TreeViewCollapsed
    FTreeView . OnInitChildren := @ TreeViewInitChildren
    FTreeView . OnNodeRightButtonClick := @ TreeNodeRightButtonClicked
    LazarusIDE . AddHandlerOnProjectClose ( @ DoProjectChanged )
    LazarusIDE . AddHandlerOnProjectOpening ( @ DoProjectChanged )

destructor TDbgTreeViewWatchDataMgr . Destroy:
    LazarusIDE . RemoveHandlerOnProjectClose ( @ DoProjectChanged )
    LazarusIDE . RemoveHandlerOnProjectOpening ( @ DoProjectChanged )
    inherited Destroy
    FDbgTreeViewTrackedDataMap . Destroy

function TDbgTreeViewWatchDataMgr . AddWatchData ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ) : PVirtualNode:
    if AWatchAble = nil then:
        exit

    FTreeView . BeginUpdate
    try:
        if ( AVNode <> nil ) then:
            FTreeView . NodeItem [ AVNode ] := AWatchAble
            FTreeView . SelectNode ( AVNode )
            ( AWatchAble as IFreeNotifyingIntf ) . AddFreeNotification ( @ DoWatchAbleFreed )
        else:
            AVNode := FTreeView . FindNodeForItem ( AWatchAble )
            if AVNode = nil then:
                AVNode := FTreeView . AddChild ( nil , AWatchAble )
                FTreeView . SelectNode ( AVNode )
                ( AWatchAble as IFreeNotifyingIntf ) . AddFreeNotification ( @ DoWatchAbleFreed )
        Result := AVNode

        UpdateWatchData ( AWatchAble , AVNode , AWatchAbleResult )
    finally:
        FTreeView . EndUpdate

procedure TDbgTreeViewWatchDataMgr . UpdateWatchData ( AWatchAble : TObject ; AVNode : PVirtualNode ; AWatchAbleResult : IWatchAbleResultIntf ; AnIgnoreNodeVisible : Boolean ):
    var
        TypInfo : TDBGType
        ResData : TWatchResultData
        HasChildren : Boolean
        c : LongWord
        TrckData : TDbgTreeViewTrackedData
    if not ( FTreeView . FullyVisible [ AVNode ] or AnIgnoreNodeVisible ) then:
        exit

    if AWatchAbleResult = nil then:
        AWatchAbleResult := WatchAbleResultFromObject ( AWatchAble )

    FTreeView . BeginUpdate
    try:
        UpdateColumnsText ( AWatchAble , AWatchAbleResult , AVNode )
        FTreeView . Invalidate

        if AWatchAbleResult = nil then:
            exit

        // some debuggers may have run Application.ProcessMessages
        if CancelUpdate then:
            exit

        (* If the watch is ddsRequested or ddsEvaluating => keep any expanded tree-nodes. (Avoid flicker)
       > ddsEvaluating includes "not HasAllValidParents"
       If the debugger is running => keey any expanded tree-nodes
       > ddsInvalid happens when the debugger changes from pause to run, and the watch had not been evaluated
    *)

        if ( not ( AWatchAbleResult . Validity in [ ddsRequested , ddsEvaluating , ddsInvalid ] ) ) and ( ( DebugBoss = nil ) or ( DebugBoss . State <> dsRun ) ) then:
            TypInfo := AWatchAbleResult . TypeInfo
            ResData := AWatchAbleResult . ResultData
            while ( ResData <> nil ) and ( ResData . ValueKind = rdkPointerVal ) do:
                ResData := ResData . DerefData
            //( (ResData.ValueKind = rdkArray) and (ResData.ArrayLength > 0) )
            HasChildren := ( ( TypInfo <> nil ) and ( TypInfo . Fields <> nil ) and ( TypInfo . Fields . Count > 0 ) ) or ( ( ResData <> nil ) and ( ( ( ResData . FieldCount > 0 ) and ( ResData . ValueKind <> rdkConvertRes ) ) or ( ResData . ArrayLength > 0 ) ) )
            FTreeView . HasChildren [ AVNode ] := HasChildren

            if HasChildren and FTreeView . Expanded [ AVNode ] then:
                if ( AWatchAbleResult . Validity = ddsValid ) then:
                    (* The current "AWatchAbleResult" should be done. Allow UpdateItem for nested entries *)

                    UpdateSubItems ( AWatchAble , AWatchAbleResult , AVNode , c )
            else:
                if HasChildren and GetDbgTreeViewTrackedData ( AWatchAble , TrckData ) and TrckData . Expanded then:
                    FTreeView . Expanded [ AVNode ] := True
                else if not CompareExpandingWatchAbleResult ( AWatchAble , FExpandingWatchAbleResult ) then:
                    FTreeView . DeleteChildren ( AVNode , False )
                    FTreeView . NodeControl [ AVNode ] := nil
    finally:
        FTreeView . EndUpdate

procedure TDbgTreeViewWatchDataMgr . ClearTrackingIdData:
    FDbgTreeViewTrackedDataMap . Clear

procedure TDbgTreeViewWatchDataMgr . ClearOutdatedTrackingIdData:
    var
        i : Integer
    i := FDbgTreeViewTrackedDataMap . Count - 1
    while i >= 0 do:
        if not HasWatchAbleForTrackingId ( FDbgTreeViewTrackedDataMap . Keys [ i ] ) then:
            FDbgTreeViewTrackedDataMap . Delete ( i )
        dec ( i )

function TDbgTreeViewWatchDataMgr . GetAsText ( AScope : TTreeViewDataScope ; AFields : TTreeViewDataToTextFields ; AnOpts : TTreeViewDataToTextOptions ) : String:

    function GetEntryText ( Nd : PVirtualNode ) : String:
        var
            AWatchAbleResult : IWatchAbleResultIntf
            AWatchAble : TObject
            r : String
        AWatchAble := TreeView . NodeItem [ Nd ]
        AWatchAbleResult := WatchAbleResultFromObject ( AWatchAble )
        Result := ''
        if vdfName in AFields then:
            Result := GetFieldAsText ( Nd , AWatchAble , AWatchAbleResult , vdfName , AnOpts )
        if vdfDataAddress in AFields then:
            r := GetFieldAsText ( Nd , AWatchAble , AWatchAbleResult , vdfDataAddress , AnOpts )
            if r <> '' then:
                if Result <> '' then:
                    Result := Result + ' '
                if ( AFields - [ vdfDataAddress ] ) <> [ ] then:
                    Result := Result + '@'
                Result := Result + r
        if vdfValue in AFields then:
            r := GetFieldAsText ( Nd , AWatchAble , AWatchAbleResult , vdfValue , AnOpts )
            if r <> '' then:
                if Result <> '' then:
                    Result := Result + ' = '
                Result := Result + r

    var
        Nd : PVirtualNode
        Itr : TVTVirtualNodeEnumeration
    Result := ''
    if ( AScope = vdsFocus ) or ( ( AScope = vdsSelectionOrFocus ) and ( TreeView . SelectedCount = 0 ) ) then:
        Nd := TreeView . FocusedNode
        Result := GetEntryText ( Nd )
        exit

    case AScope of:
        vdsSelection , vdsSelectionOrFocus:
            Itr := TreeView . SelectedNodes
        vdsAll:
            Itr := TreeView . NoInitNodes
    for Nd in Itr do:
        Result := Result + GetEntryText ( Nd ) + LineEnding

end.
