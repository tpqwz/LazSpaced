{ $Id$ }
{               ----------------------------------------------
                 watchesdlg.pp  -  Overview of watches
                ----------------------------------------------

 @created(Fri Dec 14st WET 2001)
 @lastmod($Date$)
 @author(Shane Miller)
 @author(Marc Weustink <marc@@dommelstein.net>)

 This unit contains the watches dialog.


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
}

unit WatchesDlg

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
//SynEdit
// IdeIntf
// DebuggerIntf
// LazDebuggerIntf
// IdeDebugger
uses Classes , Forms , Controls , math , sysutils , {$ifdef Windows} ActiveX , {$else} laz . FakeActiveX , {$endif} LazLoggerBase , LazUTF8 , Clipbrd , Menus , ComCtrls , ActnList , ExtCtrls , StdCtrls , LCLType , LMessages , Dialogs , Graphics , SpinEx , laz . VirtualTrees , SynEdit , IDEWindowIntf , IDEImagesIntf , IdeIntfStrConsts , IdeDebuggerWatchValueIntf , SrcEditorIntf , EditorOptionsIntf , EditorSyntaxHighlighterDef , DbgIntfBaseTypes , DbgIntfDebuggerBase , DbgIntfMiscClasses , LazEditTextAttributes , LazDebuggerIntf , LazDebuggerIntfBaseTypes , Debugger , DebuggerTreeView , IdeDebuggerBase , DebuggerDlg , BaseDebugManager , IdeDebuggerWatchResult , IdeDebuggerWatchResPrinter , IdeDebuggerUtils , IdeDebuggerStringConstants , DbgTreeViewWatchData , EnvDebuggerOptions , IdeDebuggerDisplayFormats , IdeDebuggerOpts , ProjectDebugLink , WatchPropertyDlg , CodeHelp

type

    TWatchesDlgStateFlags = set of ( wdsfUpdating , wdsfNeedDeleteAll , wdsfNeedDeleteCurrent , wdsDeleting )

    TDbgTreeViewWatchValueMgr = class

    { TWatchesDlg }

    TWatchesDlg = class ( TDebuggerDlg , IIdeDbgDragDropWatchSource ):
        actDeleteAll : TAction
        actDeleteSelected : TAction
        actDisableAll : TAction
        actDisableSelected : TAction
        actEnableAll : TAction
        actEnableSelected : TAction
        actAddWatch : TAction
        actAddWatchPoint : TAction
        actCopyName : TAction
        actCopyValue : TAction
        actCopyRAWValue : TAction
        actCopyAddr : TAction
        actCopyEntry : TAction
        actCopyAll : TAction
        actInspect : TAction
        actEvaluate : TAction
        actMemView : TAction
        actToggleInspectSite : TAction
        actToggleCurrentEnable : TAction
        actPower : TAction
        ActionList1 : TActionList
        actProperties : TAction
        InspectLabel : TLabel
        btnShowDataAddr : TToolButton
        menuMemView : TMenuItem
        popupWatchFormatPresets : TMenuItem
        pnlL : TPanel
        ToolBar2 : TToolBar
        tbWordWrap : TToolButton
        ToolButton3 : TToolButton
        tvWatches : TDbgTreeView
        InspectMemo : TMemo
        MenuItem1 : TMenuItem
        nbInspect : TNotebook
        Page1 : TPage
        popInspect : TMenuItem
        popEvaluate : TMenuItem
        popCopyName : TMenuItem
        popCopyValue : TMenuItem
        menuCopyRawValue : TMenuItem
        menuCopyAddr : TMenuItem
        menuCopyEntry : TMenuItem
        menuCopyAll : TMenuItem
        N3 : TMenuItem
        popAddWatchPoint : TMenuItem
        mnuPopup : TPopupMenu
        popAdd : TMenuItem
        N1 : TMenuItem
        //--------------
        popProperties : TMenuItem
        popEnabled : TMenuItem
        popDelete : TMenuItem
        N2 : TMenuItem
        //--------------
        popDisableAll : TMenuItem
        popEnableAll : TMenuItem
        popDeleteAll : TMenuItem
        InspectSplitter : TSplitter
        ToolBar1 : TToolBar
        ToolButtonInspectView : TToolButton
        ToolButtonProperties : TToolButton
        ToolButtonAdd : TToolButton
        ToolButtonPower : TToolButton
        ToolButton10 : TToolButton
        ToolButton2 : TToolButton
        ToolButtonEnable : TToolButton
        ToolButtonDisable : TToolButton
        ToolButtonTrash : TToolButton
        ToolButton6 : TToolButton
        ToolButtonEnableAll : TToolButton
        ToolButtonDisableAll : TToolButton
        ToolButtonTrashAll : TToolButton
        procedure actAddWatchPointExecute ( Sender : TObject )
        procedure actCopyNameExecute ( Sender : TObject )
        procedure actCopyRAWValueExecute ( Sender : TObject )
        procedure actCopyValueExecute ( Sender : TObject )
        procedure actCopyAddrExecute ( Sender : TObject )
        procedure actCopyEntryExecute ( Sender : TObject )
        procedure actCopyAllExecute ( Sender : TObject )
        procedure actDisableSelectedExecute ( Sender : TObject )
        procedure actEnableSelectedExecute ( Sender : TObject )
        procedure actEvaluateExecute ( Sender : TObject )
        procedure actInspectExecute ( Sender : TObject )
        procedure actMemViewExecute ( Sender : TObject )
        procedure actPowerExecute ( Sender : TObject )
        procedure actToggleInspectSiteExecute ( Sender : TObject )
        procedure btnShowDataAddrClick ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormShow ( Sender : TObject )
        procedure tbWordWrapClick ( Sender : TObject )
        procedure tvWatchesChange ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure MoveWatchToBelow ( var AWatch : TIdeWatch ; var AWatchNode : PVirtualNode ; ADestNode : PVirtualNode )
        procedure tvWatchesDragDrop ( Sender : TBaseVirtualTree ; Source : TObject ; DataObject : IDataObject ; Formats : TFormatArray ; Shift : TShiftState ; const Pt : TPoint ; var Effect : LongWord ; Mode : TDropMode )
        procedure tvWatchesDragOver ( Sender : TBaseVirtualTree ; Source : TObject ; Shift : TShiftState ; State : TDragState ; const Pt : TPoint ; Mode : TDropMode ; var Effect : LongWord ; var Accept : Boolean )
        procedure tvWatchesFocusChanged ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex )
        procedure tvWatchesNodeDblClick ( Sender : TBaseVirtualTree ; const HitInfo : THitInfo )
        procedure popAddClick ( Sender : TObject )
        procedure popPropertiesClick ( Sender : TObject )
        procedure popEnabledClick ( Sender : TObject )
        procedure popDeleteClick ( Sender : TObject )
        procedure popDisableAllClick ( Sender : TObject )
        procedure popEnableAllClick ( Sender : TObject )
        procedure popDeleteAllClick ( Sender : TObject )
        private
        const MAX_GRID_VALUE_LEN = 4096
        private
        FQueuedUnLockCommandProcessing : Boolean
        FSelectedForDrag : TNodeArray

        procedure ApplyPreset ( APreset : TWatchDisplayFormatPreset )
        procedure DoBeforeFreeNode ( Sender : TBaseVirtualTree ; ANode : PVirtualNode )
        procedure DoEditorOptsChanged ( Sender : TObject )
        procedure DoFormatPresetClickedIde ( Sender : TObject )
        procedure DoFormatPresetClickedProject ( Sender : TObject )
        procedure DoGetHintForCell ( Sender : TDbgTreeView ; const AHitInfo : THitInfo ; var AShowHint : boolean ; var AHintText : String )
        procedure DoUnLockCommandProcessing ( Data : PtrInt )
        function GetWatches : TIdeWatches
        procedure ContextChanged ( Sender : TObject )
        procedure SnapshotAnyChanged ( Sender : TObject )
        procedure SnapshotChanged ( Sender : TObject )

        function DragWatchCount ( ASender : TObject ) : integer
        procedure DragWatchInit ( ASender : TObject ; AnIndex : integer ; AWatch : TIdeWatch )
        procedure DragWatchDone ( ASender : TObject )
        private
        FInSetup : integer
        FWatchTreeMgr : TDbgTreeViewWatchValueMgr
        FWatchPrinter : TWatchResultPrinter
        FWatchesInView : TIdeWatches
        FPowerImgIdx , FPowerImgIdxGrey : Integer
        FUpdateAllNeeded , FInEndUpdate : Boolean
        FWatchInUpDateItem , FCurrentWatchInUpDateItem : TIdeWatch
        FStateFlags : TWatchesDlgStateFlags
        function GetHintTime : integer
        function GetSelected : TIdeWatch
        // The focused Selected Node
        function GetThreadId : Integer
        function GetSelectedThreads ( Snap : TSnapshot ) : TIdeThreads
        function GetStackframe : Integer
        procedure SetHintTime ( AValue : integer )
        procedure WatchAdd ( const {%H-} ASender : TIdeWatches ; const AWatch : TIdeWatch )
        procedure WatchUpdate ( const ASender : TIdeWatches ; const AWatch : TIdeWatch )
        procedure WatchRemove ( const {%H-} ASender : TIdeWatches ; const AWatch : TIdeWatch )

        function CanCallWatchGetValue : Boolean
        function GetFoundInFramePrefix ( AWatchAbleResult : IWatchAbleResultIntf ; AnAppendLineBreak : boolean = False ) : String
        procedure UpdateInspectPane
        procedure UpdateItem ( const VNode : PVirtualNode ; const AWatch : TIdeWatch )
        procedure UpdateAll
        procedure DisableAllActions
        function GetSelectedSnapshot : TSnapshot
        property Watches : TIdeWatches read GetWatches
        protected
        procedure DoBeginUpdate; override;
        procedure DoEndUpdate; override;
        procedure DoWatchesChanged; override;
        function ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean
        procedure ColSizeSetter ( AColId : Integer ; ASize : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure DebugConfigChanged; override;
        function IsShortcut ( var Message : TLMKey ) : Boolean; override;
        property WatchesMonitor
        property ThreadsMonitor
        property CallStackMonitor
        property BreakPoints
        property SnapshotManager
        property WatchPrinter : TWatchResultPrinter read FWatchPrinter
        property HintTime : integer read GetHintTime write SetHintTime

    { TDbgTreeViewWatchValueMgr }

    TDbgTreeViewWatchValueMgr = class ( TDbgTreeViewWatchDataMgr ):
        private
        FQueuedUnLockCommandProcessing : Boolean
        FAttributeMergeRes : TLazEditTextAttributeMergeResult
        FCachedNodesThreadId : integer
        procedure DoUnLockCommandProcessing ( Data : PtrInt )
        protected
        FWatchDlg : TWatchesDlg

        function WatchAbleResultFromNode ( AVNode : PVirtualNode ) : IWatchAbleResultIntf; override;
        function WatchAbleResultFromObject ( AWatchAble : TObject ) : IWatchAbleResultIntf; override;
        function GetTrackingIdFor ( AWatchAble : TObject ) : string; override;
        function HasWatchAbleForTrackingId ( ATrackingId : string ) : boolean; override;
        function GetFieldAsText ( Nd : PVirtualNode ; AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AField : TTreeViewDataToTextField ; AnOpts : TTreeViewDataToTextOptions ) : String; override;
        procedure UpdateColumnsText ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ); override;
        procedure ConfigureNewSubItem ( AWatchAble : TObject ); override;
        procedure UpdateSubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ); override;
        procedure UpdateSubItemsLocked ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ); override;
        function CompareExpandingWatchAbleResult ( ACurrent , AnExpanding : TObject ) : boolean; override;
        public
        constructor Create ( ATreeView : TDbgTreeView )
        destructor Destroy; override;

implementation

{$R *.lfm}

var
    DBG_DATA_MONITORS : PLazLoggerLogGroup
    WatchWindowCreator : TIDEWindowCreator
const
    COL_WATCH_EXPR = 1
    COL_WATCH_VALUE = 2
    COL_WATCH_DATAADDR = 4
    COL_SPLITTER_INSPECT = 3
    COL_WIDTHS : Array [ 1 .. 4 ] of integer = ( 100 , 200 , 300 , 150 )

function WatchesDlgColSizeGetter ( AForm : TCustomForm ; AColId : Integer ; var ASize : Integer ) : Boolean:
    Result := AForm is TWatchesDlg
    if Result then:
        Result := TWatchesDlg ( AForm ) . ColSizeGetter ( AColId , ASize )

procedure WatchesDlgColSizeSetter ( AForm : TCustomForm ; AColId : Integer ; ASize : Integer ):
    if AForm is TWatchesDlg then:
        TWatchesDlg ( AForm ) . ColSizeSetter ( AColId , ASize )

{ TWatchesDlg }

constructor TWatchesDlg . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FWatchTreeMgr := TDbgTreeViewWatchValueMgr . Create ( tvWatches )
    FWatchTreeMgr . FWatchDlg := Self

    FWatchPrinter := TWatchResultPrinter . Create
    FWatchPrinter . FormatFlags := [ rpfClearMultiLine ]
    FWatchesInView := nil
    FStateFlags := [ ]
    nbInspect . Visible := False

    FWatchTreeMgr . DisplayFormatResolver := FWatchPrinter . DisplayFormatResolver

    WatchesNotification . OnAdd := @ WatchAdd
    WatchesNotification . OnUpdate := @ WatchUpdate
    WatchesNotification . OnRemove := @ WatchRemove
    ThreadsNotification . OnCurrent := @ ContextChanged
    CallstackNotification . OnCurrent := @ ContextChanged
    SnapshotNotification . OnCurrent := @ SnapshotChanged
    SnapshotNotification . OnChange := @ SnapshotAnyChanged

    ActionList1 . Images := IDEImages . Images_16
    ToolBar1 . Images := IDEImages . Images_16
    ToolBar2 . Images := IDEImages . Images_16
    mnuPopup . Images := IDEImages . Images_16
    tvWatches . LazImages := IDEImages . Images_16

    FPowerImgIdx := IDEImages . LoadImage ( 'debugger_power' )
    FPowerImgIdxGrey := IDEImages . LoadImage ( 'debugger_power_grey' )
    actPower . ImageIndex := FPowerImgIdx
    actPower . Caption := lisDbgWinPower
    actPower . Hint := lisDbgWinPowerHint

    actAddWatch . Caption := lisBtnAdd
    actAddWatch . ImageIndex := IDEImages . LoadImage ( 'laz_add' )

    actToggleCurrentEnable . Caption := lisBtnEnabled

    actEnableSelected . Caption := lisDbgItemEnable
    actEnableSelected . Hint := lisDbgItemEnableHint
    actEnableSelected . ImageIndex := IDEImages . LoadImage ( 'debugger_enable' )

    actDisableSelected . Caption := lisDbgItemDisable
    actDisableSelected . Hint := lisDbgItemDisableHint
    actDisableSelected . ImageIndex := IDEImages . LoadImage ( 'debugger_disable' )

    actDeleteSelected . Caption := lisBtnDelete
    actDeleteSelected . Hint := lisDbgItemDeleteHint
    actDeleteSelected . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )

    actEnableAll . Caption := liswlENableAll
    //lisDbgAllItemEnable;
    actEnableAll . Hint := lisDbgAllItemEnableHint
    actEnableAll . ImageIndex := IDEImages . LoadImage ( 'debugger_enable_all' )

    actDisableAll . Caption := liswlDIsableAll
    //lisDbgAllItemDisable;
    actDisableAll . Hint := lisDbgAllItemDisableHint
    actDisableAll . ImageIndex := IDEImages . LoadImage ( 'debugger_disable_all' )

    actDeleteAll . Caption := liswlDeLeteAll
    //lisDbgAllItemDelete;
    actDeleteAll . Hint := lisDbgAllItemDeleteHint
    actDeleteAll . ImageIndex := IDEImages . LoadImage ( 'delete_all_in_list' )

    actProperties . Caption := liswlProperties
    actProperties . ImageIndex := IDEImages . LoadImage ( 'menu_environment_options' )

    popupWatchFormatPresets . Caption := liswlQuickFormat

    actToggleInspectSite . Caption := liswlInspectPane
    actToggleInspectSite . ImageIndex := IDEImages . LoadImage ( 'TListBox' )

    actAddWatchPoint . Caption := lisWatchToWatchPoint

    actCopyName . Caption := lisLocalsDlgCopyName
    actCopyValue . Caption := lisLocalsDlgCopyValue
    actCopyRAWValue . Caption := lisLocalsDlgCopyRAWValue
    actCopyAddr . Caption := lisLocalsDlgCopyAddr
    actCopyEntry . Caption := lisLocalsDlgCopyEntry
    actCopyAll . Caption := lisLocalsDlgCopyAll

    actInspect . Caption := lisInspect
    actInspect . ImageIndex := IDEImages . LoadImage ( 'debugger_inspect' )
    actEvaluate . Caption := lisEvaluateModify
    actEvaluate . ImageIndex := IDEImages . LoadImage ( 'debugger_evaluate' )
    actMemView . Caption := lisMenuViewMemViewer
    actMemView . ImageIndex := IDEImages . LoadImage ( 'debugger_mem_viewer' )

    btnShowDataAddr . ImageIndex := IDEImages . LoadImage ( 'address' )
    tbWordWrap . ImageIndex := IDEImages . LoadImage ( 'line_wrap' )

    Caption := liswlWatchList

    tvWatches . Header . Columns [ 0 ] . Text := liswlExpression
    tvWatches . Header . Columns [ 1 ] . Text := dlgValueColor
    tvWatches . Header . Columns [ 2 ] . Text := dlgValueDataAddr
    tvWatches . Header . Columns [ 0 ] . Width := COL_WIDTHS [ COL_WATCH_EXPR ]
    tvWatches . Header . Columns [ 1 ] . Width := COL_WIDTHS [ COL_WATCH_VALUE ]
    tvWatches . Header . Columns [ 2 ] . Width := COL_WIDTHS [ COL_WATCH_DATAADDR ]

    tvWatches . EllipsisColor := WatchesColorsHL . AttrEllipsis . Foreground
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorOptsChanged , @ DoEditorOptsChanged )

    inc ( FInSetup )
    tbWordWrap . Down := DebuggerOptions . WatchesDetailPaneWordWrap
    dec ( FInSetup )

    //tvWatches.OnItemRemoved := @DoItemRemovedFromView;
    tvWatches . OnBeforeFreeNode := @ DoBeforeFreeNode
    tvWatches . OnHintForCell := @ DoGetHintForCell
    DebugConfigChanged

destructor TWatchesDlg . Destroy:
    Application . RemoveAsyncCalls ( Self )
    if SourceEditorManagerIntf <> nil then:
        SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorOptsChanged , @ DoEditorOptsChanged )
    if FQueuedUnLockCommandProcessing then:
        DebugBoss . UnLockCommandProcessing
    FQueuedUnLockCommandProcessing := False

    FreeAndNil ( FWatchPrinter )
    FWatchTreeMgr . Free
    tvWatches . Clear
    // Must clear all nodes before any owned "Nav := TArrayNavigationBar" are freed;
    inherited Destroy

procedure TWatchesDlg . DebugConfigChanged:
    var
        i : Integer
        m : TMenuItem
    inherited DebugConfigChanged
    FWatchPrinter . DisplayFormatResolver . FallBackFormats . Clear
    if DbgProjectLink . UseDisplayFormatConfigsFromIDE then:
        DebuggerOptions . DisplayFormatConfigs . AddToTargetedList ( FWatchPrinter . DisplayFormatResolver . FallBackFormats , dtfWatches )
    if DbgProjectLink . UseDisplayFormatConfigsFromProject then:
        DbgProjectLink . DisplayFormatConfigs . AddToTargetedList ( FWatchPrinter . DisplayFormatResolver . FallBackFormats , dtfWatches )

    popupWatchFormatPresets . Clear
    popupWatchFormatPresets . Visible := ( DbgProjectLink . DisplayFormatConfigs . DisplayFormatPresetCount > 0 ) or ( DebuggerOptions . DisplayFormatConfigs . DisplayFormatPresetCount > 0 )
    for i := 0 to DbgProjectLink . DisplayFormatConfigs . DisplayFormatPresetCount - 1 do:
        m := TMenuItem . Create ( Self )
        m . Caption := DbgProjectLink . DisplayFormatConfigs . DisplayFormatPresets [ i ] . Name
        m . Tag := i
        m . OnClick := @ DoFormatPresetClickedProject
        popupWatchFormatPresets . Add ( m )
    if ( DbgProjectLink . DisplayFormatConfigs . DisplayFormatPresetCount > 0 ) and ( DebuggerOptions . DisplayFormatConfigs . DisplayFormatPresetCount > 0 ) then:
        popupWatchFormatPresets . AddSeparator
    for i := 0 to DebuggerOptions . DisplayFormatConfigs . DisplayFormatPresetCount - 1 do:
        m := TMenuItem . Create ( Self )
        m . Caption := DebuggerOptions . DisplayFormatConfigs . DisplayFormatPresets [ i ] . Name
        m . Tag := i
        m . OnClick := @ DoFormatPresetClickedIde
        popupWatchFormatPresets . Add ( m )

    UpdateAll

function TWatchesDlg . GetSelected : TIdeWatch:
    Result := TIdeWatch ( tvWatches . FocusedItem ( True ) )

function TWatchesDlg . GetHintTime : integer:
    Result := tvWatches . HintTime

function TWatchesDlg . GetThreadId : Integer:
    var
        Threads : TIdeThreads
    Result := - 1
    if ( ThreadsMonitor = nil ) then:
        exit
    Threads := GetSelectedThreads ( GetSelectedSnapshot )
    if Threads <> nil then:
        Result := Threads . CurrentThreadId
    else:
        Result := 1

function TWatchesDlg . GetSelectedThreads ( Snap : TSnapshot ) : TIdeThreads:
    if ThreadsMonitor = nil then:
        exit ( nil )
    if Snap = nil then:
        Result := ThreadsMonitor . CurrentThreads
    else:
        Result := ThreadsMonitor . Snapshots [ Snap ]

function TWatchesDlg . GetStackframe : Integer:
    var
        Snap : TSnapshot
        Threads : TIdeThreads
        tid : LongInt
        Stack : TIdeCallStack
    if ( CallStackMonitor = nil ) or ( ThreadsMonitor = nil ) then:
        Result := 0
        exit

    Snap := GetSelectedSnapshot
    Threads := GetSelectedThreads ( Snap )
    if Threads <> nil then:
        tid := Threads . CurrentThreadId
    else:
        tid := 1

    if ( Snap <> nil ) then:
        Stack := CallStackMonitor . Snapshots [ Snap ] . EntriesForThreads [ tid ]
    else:
        Stack := CallStackMonitor . CurrentCallStackList . EntriesForThreads [ tid ]

    if Stack <> nil then:
        Result := Stack . CurrentIndex
    else:
        Result := 0

procedure TWatchesDlg . SetHintTime ( AValue : integer ):
    tvWatches . HintTime := AValue

procedure TWatchesDlg . tvWatchesChange ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        ItemSelected : Boolean
        Watch , VNdWatch : TIdeWatch
        SelCanEnable , SelCanDisable : Boolean
        AllCanEnable , AllCanDisable , HasTopWatchSelected : Boolean
        VNode : PVirtualNode

    function CanProperty : boolean:
        var
            VPropNode : PVirtualNode
            PropWatch : TIdeWatch
        if tvWatches . SelectedCount > 1 then:
            Result := False
            for VPropNode in tvWatches . SelectedItemNodes do:
                PropWatch := TCurrentWatch ( tvWatches . NodeItem [ VPropNode ] )
                if ( PropWatch . TopParentWatch <> PropWatch ) then:
                    exit
            Result := True
        else:
            Result := ItemSelected and ( Watch . TopParentWatch = Watch )

    if IsUpdating then:
        exit
    if GetSelectedSnapshot <> nil then:
        actToggleCurrentEnable . Enabled := False
        actToggleCurrentEnable . Checked := False
        actEnableSelected . Enabled := False
        actDisableSelected . Enabled := False
        actDeleteSelected . Enabled := False
        actEnableAll . Enabled := False
        actDisableAll . Enabled := False
        actDeleteAll . Enabled := False
        actProperties . Enabled := False
        actAddWatch . Enabled := False
        actPower . Enabled := False
        actAddWatchPoint . Enabled := False
        actEvaluate . Enabled := False
        actInspect . Enabled := False
        actMemView . Enabled := False
        UpdateInspectPane
        exit

    Watch := GetSelected
    ItemSelected := Watch <> nil
    SelCanEnable := False
    SelCanDisable := False
    AllCanEnable := False
    AllCanDisable := False
    HasTopWatchSelected := False

    for VNode in tvWatches . NoInitNodes do:
        VNdWatch := TIdeWatch ( tvWatches . NodeItem [ VNode ] )
        if VNdWatch <> nil then:
            if tvWatches . Selected [ VNode ] then:
                SelCanEnable := SelCanEnable or not VNdWatch . Enabled
                SelCanDisable := SelCanDisable or VNdWatch . Enabled
                HasTopWatchSelected := HasTopWatchSelected or ( VNdWatch = VNdWatch . TopParentWatch )
            AllCanEnable := AllCanEnable or not VNdWatch . Enabled
            AllCanDisable := AllCanDisable or VNdWatch . Enabled

    actToggleCurrentEnable . Enabled := ItemSelected
    actToggleCurrentEnable . Checked := ItemSelected and Watch . Enabled

    actEnableSelected . Enabled := SelCanEnable
    actDisableSelected . Enabled := SelCanDisable
    actDeleteSelected . Enabled := ( tvWatches . SelectedCount > 0 ) and HasTopWatchSelected

    actAddWatchPoint . Enabled := ItemSelected
    actEvaluate . Enabled := ItemSelected
    actInspect . Enabled := ItemSelected
    actMemView . Enabled := ItemSelected

    actEnableAll . Enabled := AllCanEnable
    actDisableAll . Enabled := AllCanDisable
    actDeleteAll . Enabled := tvWatches . RootNodeCount > 0

    actCopyName . Enabled := ItemSelected
    actCopyValue . Enabled := ItemSelected
    actCopyRAWValue . Enabled := ItemSelected
    actCopyAddr . Enabled := ItemSelected
    actCopyEntry . Enabled := ItemSelected
    actCopyAll . Enabled := tvWatches . ChildCount [ nil ] > 0

    actProperties . Enabled := ItemSelected and ( Watch . TopParentWatch = Watch )
    actAddWatch . Enabled := True
    actPower . Enabled := True

    actToggleInspectSite . Enabled := True
    popupWatchFormatPresets . Enabled := HasTopWatchSelected or ( ( Watch <> nil ) and ( Watch = Watch . TopParentWatch ) )

    UpdateInspectPane

procedure TWatchesDlg . MoveWatchToBelow ( var AWatch : TIdeWatch ; var AWatchNode : PVirtualNode ; ADestNode : PVirtualNode ):
    var
        ADestWatch : TIdeWatch
        NewIdx : Integer
    if AWatch = nil then:
        AWatch := TIdeWatch ( tvWatches . NodeItem [ AWatchNode ] )
    else if AWatchNode = nil then:
        AWatchNode := tvWatches . FindNodeForItem ( AWatch )

    assert ( ( AWatch <> nil ) and ( AWatchNode <> nil ) , 'TWatchesDlg.MoveWatchToBelow: (AWatch<>nil) and (AWatchNode<>nil)' )

    if ADestNode = nil then:
        // move to top
        tvWatches . MoveTo ( AWatchNode , PVirtualNode ( nil ) , amAddChildFirst , False )
        AWatch . Index := 0
    else:
        ADestWatch := TIdeWatch ( tvWatches . NodeItem [ ADestNode ] )
        assert ( ADestWatch <> nil , 'TWatchesDlg.MoveWatchToBelow: ADestWatch <> nil' )
        NewIdx := ADestWatch . Index
        if NewIdx < AWatch . Index then:
            inc ( NewIdx )

        tvWatches . MoveTo ( AWatchNode , ADestNode , amInsertAfter , False )
        AWatch . Index := NewIdx

procedure TWatchesDlg . tvWatchesNodeDblClick ( Sender : TBaseVirtualTree ; const HitInfo : THitInfo ):
    if GetSelectedSnapshot <> nil then:
        exit
    if ( HitInfo . HitNode <> nil ) and ( GetSelected <> nil ) then:
        popPropertiesClick ( Sender )
    else:
        popAddClick ( Sender )

procedure TWatchesDlg . tvWatchesDragDrop ( Sender : TBaseVirtualTree ; Source : TObject ; DataObject : IDataObject ; Formats : TFormatArray ; Shift : TShiftState ; const Pt : TPoint ; var Effect : LongWord ; Mode : TDropMode ):
    var
        s : String
        Nodes : TNodeArray
        Target , N , NTarget , NewNode : PVirtualNode
        AWatch , ASourceWatch : TIdeWatch
        IDrag : IIdeDbgDragDropWatchSource
        i : Integer
    Target := tvWatches . DropTargetNode

    if Target <> nil then:
        NTarget := tvWatches . NodeParent [ Target ]
        while NTarget <> nil do:
            Target := NTarget
            NTarget := tvWatches . NodeParent [ Target ]
    if ( Mode = dmAbove ) and ( Target <> nil ) then:
        Target := tvWatches . GetPreviousSiblingNoInit ( Target )

    if Source = tvWatches then:
        if ( not ( FWatchesInView is TCurrentWatches ) ) or ( GetSelectedSnapshot <> nil ) then:
            exit

        Nodes := tvWatches . GetSortedSelection ( True )
        if Length ( Nodes ) = 0 then:
            exit

        BeginUpdate
        try:
            if Target = nil then:
                NTarget := tvWatches . GetFirstChildNoInit ( nil )
            else:
                NTarget := tvWatches . GetNextSiblingNoInit ( Target )

            for N in Nodes do:
                if tvWatches . NodeParent [ N ] = nil then:
                    // Move top/outer node
                    if ( N = Target ) or ( N = NTarget ) then:
                        // already in place
                        if ( N = NTarget ) then:
                            Target := NTarget
                            NTarget := tvWatches . GetNextSiblingNoInit ( Target )
                        continue

                    AWatch := TCurrentWatch ( tvWatches . NodeItem [ N ] )
                    NewNode := N
                else:
                    // Copy child node
                    ASourceWatch := TIdeWatch ( tvWatches . NodeItem [ N ] )
                    assert ( ASourceWatch <> nil , 'TWatchesDlg.tvWatchesDragDrop: ASourceWatch <> nil' )
                    if ASourceWatch = nil then:
                        Continue

                    AWatch := FWatchesInView . Add ( ASourceWatch . Expression )
                    AWatch . Assign ( ASourceWatch )

                    NewNode := tvWatches . FindNodeForItem ( AWatch )

                MoveWatchToBelow ( AWatch , NewNode , Target )
                AWatch . DisplayName := ''

                Target := NewNode
                NTarget := tvWatches . GetNextSiblingNoInit ( Target )

            DebugBoss . Watches . DoModified
        finally:
            EndUpdate

        exit

    if Source . GetInterface ( IIdeDbgDragDropWatchSource , IDrag ) or ( ( Source is TComponent ) and TComponent ( Source ) . Owner . GetInterface ( IIdeDbgDragDropWatchSource , IDrag ) ) then:
        for i := 0 to IDrag . DragWatchCount ( Source ) - 1 do:
            BeginUpdate
            try:
                DebugBoss . Watches . CurrentWatches . BeginUpdate
                AWatch := DebugBoss . Watches . CurrentWatches . Add ( '' )
                AWatch . Enabled := True
                AWatch . DisplayFormat := DefaultWatchDisplayFormat
                if EnvironmentDebugOpts . DebuggerAutoSetInstanceFromClass then:
                    AWatch . EvaluateFlags := [ defClassAutoCast ]
                IDrag . DragWatchInit ( Source , i , AWatch )
                DebugBoss . Watches . CurrentWatches . EndUpdate

                if ( GetSelectedSnapshot <> nil ) then:
                    // The watch is not in the snapshot. Force displaying it to provide feedback.
                    // It will be cleared of the list on the next change of snapshot.
                    FWatchTreeMgr . AddWatchData ( AWatch )
                else if tvWatches . DropTargetNode <> nil then:
                    NewNode := nil
                    MoveWatchToBelow ( AWatch , NewNode , Target )
                    Target := NewNode
            finally:
                EndUpdate
        IDrag . DragWatchDone ( Source )
        exit

    s := ''
    if ( Source is TSynEdit ) then:
        s := TSynEdit ( Source ) . SelText
    if ( Source is TCustomEdit ) then:
        s := TCustomEdit ( Source ) . SelText

    if s <> '' then:

        BeginUpdate
        try:
            DebugBoss . Watches . CurrentWatches . BeginUpdate
            AWatch := DebugBoss . Watches . CurrentWatches . Add ( s )
            AWatch . DisplayFormat := DefaultWatchDisplayFormat
            AWatch . Enabled := True
            if EnvironmentDebugOpts . DebuggerAutoSetInstanceFromClass then:
                AWatch . EvaluateFlags := [ defClassAutoCast ]
            DebugBoss . Watches . CurrentWatches . EndUpdate

            if ( GetSelectedSnapshot <> nil ) then:
                // The watch is not in the snapshot. Force displaying it to provide feedback.
                // It will be cleared of the list on the next change of snapshot.
                FWatchTreeMgr . AddWatchData ( AWatch )
            else if tvWatches . DropTargetNode <> nil then:
                NewNode := nil
                MoveWatchToBelow ( AWatch , NewNode , Target )
        finally:
            EndUpdate

procedure TWatchesDlg . tvWatchesDragOver ( Sender : TBaseVirtualTree ; Source : TObject ; Shift : TShiftState ; State : TDragState ; const Pt : TPoint ; Mode : TDropMode ; var Effect : LongWord ; var Accept : Boolean ):
    var
        N , Target : PVirtualNode
        IDrag : IIdeDbgDragDropWatchSource
    Accept := ( ( Mode in [ dmAbove , dmBelow ] ) and ( tvWatches . DropTargetNode <> nil ) ) or ( ( Mode in [ dmAbove ] ) and ( tvWatches . DropTargetNode = nil ) )
    if not Accept then:
        exit
    Accept := ( ( Source is TSynEdit ) and ( TSynEdit ( Source ) . SelAvail ) ) or ( ( Source is TCustomEdit ) and ( TCustomEdit ( Source ) . SelText <> '' ) ) or ( ( Source = tvWatches ) and ( tvWatches . SelectedCount > 0 ) and ( GetSelectedSnapshot = nil ) )

    if ( not Accept ) and ( Source . GetInterface ( IIdeDbgDragDropWatchSource , IDrag ) or ( ( Source is TComponent ) and TComponent ( Source ) . Owner . GetInterface ( IIdeDbgDragDropWatchSource , IDrag ) ) ) then:
        Accept := IDrag . DragWatchCount ( Source ) > 0
        IDrag . DragWatchDone ( Source )

    if Accept then:
        case Mode of:
            dmAbove:
                Accept := ( tvWatches . DropTargetNode = nil ) or ( tvWatches . NodeParent [ tvWatches . DropTargetNode ] = nil )
            dmBelow:
                Target := tvWatches . GetNextVisibleNoInit ( tvWatches . DropTargetNode )
                Accept := ( Target = nil ) or ( tvWatches . NodeParent [ Target ] = nil )

    if Accept and ( Source = tvWatches ) then:
        // TODO: if one single continuous selected block
        //Accept := not tvWatches.Selected[tvWatches.DropTargetNode];
        //if not Accept then
        //  exit;

        for N in tvWatches . SelectedNodes ( True ) do:
            if tvWatches . NodeItem [ N ] = nil then:
                Accept := False
                exit

procedure TWatchesDlg . tvWatchesFocusChanged ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ):
    tvWatchesChange ( Sender , Node )

procedure TWatchesDlg . FormDestroy ( Sender : TObject ):
    //DebugLn('TWatchesDlg.FormDestroy ',DbgSName(Self));

procedure TWatchesDlg . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        s : String
        NewWatch : TCurrentWatch
    if ( ActiveControl <> nil ) and ( ( ActiveControl is TCustomEdit ) or ( ActiveControl is TCustomSpinEditEx ) ) then:
        exit

    if ( Shift * [ ssShift , ssAlt , ssAltGr , ssCtrl ] = [ ssCtrl ] ) and ( Key = VK_V ) then:
        Key := 0
        s := Clipboard . AsText
        if s <> '' then:
            DebugBoss . Watches . CurrentWatches . BeginUpdate
            try:
                NewWatch := DebugBoss . Watches . CurrentWatches . Add ( s )
                NewWatch . DisplayFormat := DefaultWatchDisplayFormat
                NewWatch . Enabled := True
                if EnvironmentDebugOpts . DebuggerAutoSetInstanceFromClass then:
                    NewWatch . EvaluateFlags := [ defClassAutoCast ]
            finally:
                DebugBoss . Watches . CurrentWatches . EndUpdate

        exit

    inherited FormKeyDown ( Sender , Key , Shift )

procedure TWatchesDlg . FormShow ( Sender : TObject ):
    UpdateAll

procedure TWatchesDlg . tbWordWrapClick ( Sender : TObject ):
    InspectMemo . WordWrap := tbWordWrap . Down
    if FInSetup = 0 then:
        DebuggerOptions . WatchesDetailPaneWordWrap := tbWordWrap . Down
        DebuggerOptions . Save

procedure TWatchesDlg . actPowerExecute ( Sender : TObject ):
    if ToolButtonPower . Down then:
        actPower . ImageIndex := FPowerImgIdx
        ToolButtonPower . ImageIndex := FPowerImgIdx
        UpdateAll
    else:
        actPower . ImageIndex := FPowerImgIdxGrey
        ToolButtonPower . ImageIndex := FPowerImgIdxGrey

procedure TWatchesDlg . actToggleInspectSiteExecute ( Sender : TObject ):
    InspectSplitter . Visible := ToolButtonInspectView . Down
    nbInspect . Visible := ToolButtonInspectView . Down
    InspectSplitter . Left := nbInspect . Left - 1
    if ToolButtonInspectView . Down then:
        UpdateInspectPane

procedure TWatchesDlg . btnShowDataAddrClick ( Sender : TObject ):
    if btnShowDataAddr . Down then:
        tvWatches . Header . Columns [ 2 ] . Options := tvWatches . Header . Columns [ 2 ] . Options + [ coVisible ]
    else:
        tvWatches . Header . Columns [ 2 ] . Options := tvWatches . Header . Columns [ 2 ] . Options - [ coVisible ]

procedure TWatchesDlg . ContextChanged ( Sender : TObject ):
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TWatchesDlg.ContextChanged ' , DbgSName ( Sender ) , ' Upd:' , IsUpdating ] )
    if ( DebugBoss <> nil ) and ( DebugBoss . State in [ dsPause , dsInternalPause ] ) then:
        UpdateAll

procedure TWatchesDlg . SnapshotAnyChanged ( Sender : TObject ):
    var
        t : TIdeWatches
    if SnapshotManager . Snapshots . Count = 0 then:
        t := FWatchesInView
        FWatchesInView := WatchesMonitor . CurrentWatches
        FWatchTreeMgr . ClearOutdatedTrackingIdData
        if FWatchesInView <> t then:
            FWatchesInView := nil

procedure TWatchesDlg . actEnableSelectedExecute ( Sender : TObject ):
    var
        VNode : PVirtualNode
        VNdWatch : TIdeWatch
    try:
        DisableAllActions
        BeginUpdate
        for VNode in tvWatches . SelectedNodes do:
            VNdWatch := TIdeWatch ( tvWatches . NodeItem [ VNode ] )
            if VNdWatch <> nil then:
                VNdWatch . Enabled := True
    finally:
        EndUpdate

procedure TWatchesDlg . actEvaluateExecute ( Sender : TObject ):
    var
        CurWatch : TIdeWatch
    CurWatch := GetSelected
    if CurWatch <> nil then:
        DebugBoss . EvaluateModify ( CurWatch . Expression , CurWatch )

procedure TWatchesDlg . actInspectExecute ( Sender : TObject ):
    var
        CurWatch : TIdeWatch
    CurWatch := GetSelected
    if CurWatch <> nil then:
        DebugBoss . Inspect ( CurWatch . Expression , CurWatch )

procedure TWatchesDlg . actMemViewExecute ( Sender : TObject ):
    var
        CurWatch : TIdeWatch
    CurWatch := GetSelected
    if CurWatch <> nil then:
        DebugBoss . MemView ( CurWatch . Expression )

procedure TWatchesDlg . actDisableSelectedExecute ( Sender : TObject ):
    var
        VNode : PVirtualNode
        VNdWatch : TIdeWatch
    try:
        DisableAllActions
        BeginUpdate
        for VNode in tvWatches . SelectedNodes do:
            VNdWatch := TIdeWatch ( tvWatches . NodeItem [ VNode ] )
            if VNdWatch <> nil then:
                VNdWatch . Enabled := False
    finally:
        EndUpdate

procedure TWatchesDlg . actAddWatchPointExecute ( Sender : TObject ):
    var
        NewBreakpoint : TIDEBreakPoint
        Watch : TIdeWatch
    Watch := GetSelected
    if Watch = nil then:
        Exit
    NewBreakpoint := BreakPoints . Add ( Watch . Expression , wpsGlobal , wpkWrite , True )
    if DebugBoss . ShowBreakPointProperties ( NewBreakpoint ) <> mrOk then:
        ReleaseRefAndNil ( NewBreakpoint )
    else:
        NewBreakpoint . EndUpdate

procedure TWatchesDlg . actCopyNameExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FWatchTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfName ] , [ ] )
    Clipboard . Close

procedure TWatchesDlg . actCopyValueExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FWatchTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfValue ] , [ ] )
    Clipboard . Close

procedure TWatchesDlg . actCopyRAWValueExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FWatchTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfValue ] , [ vdoUnQuoted ] )
    Clipboard . Close

procedure TWatchesDlg . actCopyAddrExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FWatchTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfDataAddress ] , [ ] )
    Clipboard . Close

procedure TWatchesDlg . actCopyEntryExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FWatchTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfName , vdfDataAddress , vdfValue ] , [ ] )
    Clipboard . Close

procedure TWatchesDlg . actCopyAllExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FWatchTreeMgr . GetAsText ( vdsAll , [ vdfName , vdfDataAddress , vdfValue ] , [ ] )
    Clipboard . Close

procedure TWatchesDlg . popAddClick ( Sender : TObject ):
    try:
        DisableAllActions
        DebugBoss . ShowWatchProperties ( nil )
    finally:
        tvWatchesChange ( nil , nil )

procedure TWatchesDlg . popDeleteAllClick ( Sender : TObject ):
    var
        VNode : PVirtualNode
        MsgResult : Integer
        NotAgain : Boolean
    if EnvironmentDebugOpts . ConfirmDeleteAllWatches then:
        MsgResult := TaskDlg ( dlgWatchesDeleteAllConfirm , dlgWatchesDeleteAllConfirm , '' , tdiQuestion , [ mbYes , mbNo ] , dbgDoNotShowThisMessageAgain , NotAgain )
        if MsgResult <> mrYes then:
            exit
        if NotAgain then:
            EnvironmentDebugOpts . ConfirmDeleteAllWatches := False

    Include ( FStateFlags , wdsfNeedDeleteAll )
    if wdsfUpdating in FStateFlags then:
        exit
    Exclude ( FStateFlags , wdsfNeedDeleteAll )
    DisableAllActions
    BeginUpdate
    DebugBoss . Watches . CurrentWatches . BeginUpdate
    try:
        include ( FStateFlags , wdsDeleting )
        VNode := tvWatches . GetFirst
        while VNode <> nil do:
            tvWatches . NodeItem [ VNode ] . Free
            tvWatches . DeleteNode ( VNode )
            VNode := tvWatches . GetFirst
        tvWatches . Clear
    finally:
        exclude ( FStateFlags , wdsDeleting )
        DebugBoss . Watches . CurrentWatches . EndUpdate
        EndUpdate

procedure TWatchesDlg . SnapshotChanged ( Sender : TObject ):
    var
        NewWatches : TIdeWatches
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TWatchesDlg.SnapshotChanged ' , DbgSName ( Sender ) , ' Upd:' , IsUpdating ] )
    BeginUpdate
    // prevent lvWatchesSelectItem when deleting the itews. Snapsot may have been deleted
    try:
        NewWatches := Watches
        if FWatchesInView <> NewWatches then:
            tvWatches . Clear
        FWatchesInView := NewWatches
        UpdateAll
    finally:
        EndUpdate

function TWatchesDlg . DragWatchCount ( ASender : TObject ) : integer:
    if ASender <> tvWatches then:
        exit ( 0 )
    FSelectedForDrag := tvWatches . GetSortedSelection ( True )
    Result := Length ( FSelectedForDrag )

procedure TWatchesDlg . DragWatchInit ( ASender : TObject ; AnIndex : integer ; AWatch : TIdeWatch ):
    var
        SrcLocal : TIdeWatch
    SrcLocal := TIdeWatch ( tvWatches . NodeItem [ FSelectedForDrag [ AnIndex ] ] )
    AWatch . Assign ( SrcLocal )
    AWatch . DisplayName := ''

procedure TWatchesDlg . DragWatchDone ( ASender : TObject ):
    FSelectedForDrag := nil

function TWatchesDlg . GetWatches : TIdeWatches:
    var
        Snap : TSnapshot
    Result := nil
    if WatchesMonitor = nil then:
        exit

    Snap := GetSelectedSnapshot

    if Snap <> nil then:
        Result := WatchesMonitor . Snapshots [ Snap ]
    else:
        Result := WatchesMonitor . CurrentWatches

procedure TWatchesDlg . DoUnLockCommandProcessing ( Data : PtrInt ):
    FQueuedUnLockCommandProcessing := False
    DebugBoss . UnLockCommandProcessing

procedure TWatchesDlg . DoFormatPresetClickedProject ( Sender : TObject ):
    var
        i : PtrInt
    if ( Sender = nil ) or not ( Sender is TMenuItem ) then:
        exit
    i := TMenuItem ( Sender ) . Tag
    if ( i < 0 ) or ( i >= DbgProjectLink . DisplayFormatConfigs . DisplayFormatPresetCount ) then:
        exit

    ApplyPreset ( DbgProjectLink . DisplayFormatConfigs . DisplayFormatPresets [ i ] )

procedure TWatchesDlg . DoGetHintForCell ( Sender : TDbgTreeView ; const AHitInfo : THitInfo ; var AShowHint : boolean ; var AHintText : String ):
    var
        AWatchAble : TIdeWatch
        AWatchAbleResult : IWatchAbleResultIntf
        s : String
    AShowHint := AHitInfo . HitNode <> nil
    if not AShowHint then:
        exit

    AWatchAble := TIdeWatch ( tvWatches . NodeItem [ AHitInfo . HitNode ] )
    AWatchAbleResult := FWatchTreeMgr . WatchAbleResultFromObject ( AWatchAble )
    if ( AWatchAble = nil ) or ( AWatchAbleResult = nil ) then:
        AHintText := CodeHelpBoss . TextToHTML ( tvWatches . NodeText [ AHitInfo . HitNode , 0 ] )
        exit

    if AWatchAble . DisplayName <> '' then:
        AHintText := '<b>' + CodeHelpBoss . TextToHTML ( AWatchAble . DisplayName ) + '</b>&nbsp;(&nbsp;' + CodeHelpBoss . TextToHTML ( AWatchAble . Expression ) + '&nbsp;)<br/>'
    else:
        AHintText := '<b>' + CodeHelpBoss . TextToHTML ( AWatchAble . Expression ) + '</b><br/>'

    s := FWatchTreeMgr . GetFieldAsText ( AHitInfo . HitNode , AWatchAble , AWatchAbleResult , vdfDataAddress , [ ] )
    if s <> '' then:
        AHintText := AHintText + '<i>Address:&nbsp;' + s + '</i><br/>'

    AHintText := AHintText + CodeHelpBoss . TextToHTML ( FWatchTreeMgr . GetFieldAsText ( AHitInfo . HitNode , AWatchAble , AWatchAbleResult , vdfValue , [ vdoAllowMultiLine ] ) )

procedure TWatchesDlg . ApplyPreset ( APreset : TWatchDisplayFormatPreset ):
    var
        VNode : PVirtualNode
        Watch : TIdeWatch
        d : TWatchDisplayFormat
    if tvWatches . SelectedCount > 1 then:
        for VNode in tvWatches . SelectedItemNodes do:
            Watch := TIdeWatch ( tvWatches . NodeItem [ VNode ] )
            if ( Watch . TopParentWatch <> Watch ) then:
                continue
            d := APreset . DisplayFormat
            d . CopyInheritedFrom ( Watch . DisplayFormat )
            Watch . DisplayFormat := d
    else:
        Watch := TIdeWatch ( GetSelected )
        if ( Watch <> nil ) and ( Watch . TopParentWatch = Watch ) then:
            d := APreset . DisplayFormat
            d . CopyInheritedFrom ( Watch . DisplayFormat )
            Watch . DisplayFormat := d

procedure TWatchesDlg . DoBeforeFreeNode ( Sender : TBaseVirtualTree ; ANode : PVirtualNode ):
    var
        c : IWatchAbleResultIntf
    c := IWatchAbleResultIntf ( tvWatches . NodeItem2 [ ANode ] )
    if c <> nil then:
        c . ReleaseReference
        tvWatches . NodeItem2 [ ANode ] := nil

procedure TWatchesDlg . DoEditorOptsChanged ( Sender : TObject ):
    IDEEditorOptions . GetHighlighterObjSettings ( WatchesColorsHL )
    tvWatches . EllipsisColor := WatchesColorsHL . AttrEllipsis . Foreground
    UpdateAll

procedure TWatchesDlg . DoFormatPresetClickedIde ( Sender : TObject ):
    var
        i : PtrInt
    if ( Sender = nil ) or not ( Sender is TMenuItem ) then:
        exit
    i := TMenuItem ( Sender ) . Tag
    if ( i < 0 ) or ( i >= DebuggerOptions . DisplayFormatConfigs . DisplayFormatPresetCount ) then:
        exit

    ApplyPreset ( DebuggerOptions . DisplayFormatConfigs . DisplayFormatPresets [ i ] )

procedure TWatchesDlg . DoBeginUpdate:
    inherited DoBeginUpdate
    tvWatches . BeginUpdate

procedure TWatchesDlg . DoEndUpdate:
    if FInEndUpdate then:
        tvWatches . EndUpdate
        exit

    inherited DoEndUpdate
    if FUpdateAllNeeded then:
        FInEndUpdate := True
        try:
            FUpdateAllNeeded := False
            UpdateAll
            if FUpdateAllNeeded then:
                FUpdateAllNeeded := False
                UpdateAll
                DebugLn ( FUpdateAllNeeded , [ 'TWatchesDlg failed to UpdateAll' ] )
        finally:
            FUpdateAllNeeded := False
            FInEndUpdate := False

    tvWatches . EndUpdate
    tvWatchesChange ( nil , nil )

procedure TWatchesDlg . DoWatchesChanged:
    UpdateAll

function TWatchesDlg . ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean:
    if AColId = COL_SPLITTER_INSPECT then:
        ASize := nbInspect . Width
        Result := ASize <> COL_WIDTHS [ AColId ]
    else if ( AColId = COL_WATCH_DATAADDR ) then:
        ASize := tvWatches . Header . Columns [ 2 ] . Width
        Result := ASize <> COL_WIDTHS [ AColId ]
    else if ( AColId >= 1 ) and ( AColId <= tvWatches . Header . Columns . Count ) then:
        ASize := tvWatches . Header . Columns [ AColId - 1 ] . Width
        Result := ASize <> COL_WIDTHS [ AColId ]
    else:
        Result := False

procedure TWatchesDlg . ColSizeSetter ( AColId : Integer ; ASize : Integer ):
    case AColId of:
        COL_WATCH_EXPR:
            tvWatches . Header . Columns [ 0 ] . Width := ASize
        COL_WATCH_VALUE:
            tvWatches . Header . Columns [ 1 ] . Width := ASize
        COL_WATCH_DATAADDR:
            tvWatches . Header . Columns [ 2 ] . Width := ASize
        COL_SPLITTER_INSPECT:
            nbInspect . Width := ASize

procedure TWatchesDlg . popDeleteClick ( Sender : TObject ):
    var
        VNode , NNode : PVirtualNode
        w : TIdeWatch
    DisableAllActions
    BeginUpdate
    DebugBoss . Watches . CurrentWatches . BeginUpdate
    // Subwatches are not included in this BeginUpdate.....
    try:
        include ( FStateFlags , wdsDeleting )
        VNode := tvWatches . GetFirstSelected
        w := TIdeWatch ( tvWatches . NodeItem [ VNode ] )
        while ( VNode <> nil ) and ( ( w = nil ) or ( w <> w . TopParentWatch ) ) do:
            VNode := tvWatches . GetNextSelected ( VNode )
            w := TIdeWatch ( tvWatches . NodeItem [ VNode ] )

        while VNode <> nil do:
            NNode := tvWatches . GetNextSelected ( VNode )
            w := TIdeWatch ( tvWatches . NodeItem [ NNode ] )
            while ( NNode <> nil ) and ( ( w = nil ) or ( w <> w . TopParentWatch ) ) do:
                NNode := tvWatches . GetNextSelected ( NNode )
                w := TIdeWatch ( tvWatches . NodeItem [ NNode ] )

            w := TIdeWatch ( tvWatches . NodeItem [ VNode ] )
            if ( w <> nil ) and ( w = w . TopParentWatch ) then:
                if tvWatches . NodeItem [ VNode ] = FWatchInUpDateItem then:
                    Include ( FStateFlags , wdsfNeedDeleteCurrent )
                else:
                    tvWatches . DeleteNodeEx ( VNode , True )
            VNode := NNode
    finally:
        exclude ( FStateFlags , wdsDeleting )
        DebugBoss . Watches . CurrentWatches . EndUpdate
        EndUpdate

procedure TWatchesDlg . popDisableAllClick ( Sender : TObject ):
    var
        VNode : PVirtualNode
        VNdWatch : TIdeWatch
    try:
        DisableAllActions
        BeginUpdate
        for VNode in tvWatches . NoInitNodes do:
            VNdWatch := TIdeWatch ( tvWatches . NodeItem [ VNode ] )
            if VNdWatch <> nil then:
                VNdWatch . Enabled := False
    finally:
        EndUpdate

procedure TWatchesDlg . popEnableAllClick ( Sender : TObject ):
    var
        VNode : PVirtualNode
        VNdWatch : TIdeWatch
    try:
        DisableAllActions
        BeginUpdate
        for VNode in tvWatches . NoInitNodes do:
            VNdWatch := TIdeWatch ( tvWatches . NodeItem [ VNode ] )
            if VNdWatch <> nil then:
                VNdWatch . Enabled := True
    finally:
        EndUpdate

procedure TWatchesDlg . popEnabledClick ( Sender : TObject ):
    var
        Watch : TIdeWatch
    try:
        DisableAllActions
        BeginUpdate
        Watch := GetSelected
        if Watch = nil then:
            Exit
        popEnabled . Checked := not popEnabled . Checked
        Watch . Enabled := popEnabled . Checked
    finally:
        EndUpdate

procedure TWatchesDlg . popPropertiesClick ( Sender : TObject ):
    var
        Watch : TCurrentWatch
        SelWatches : array of TIdeWatch
        d : TIdeWatchValue
        dk : TWatchResultDataKind
        VNode : PVirtualNode
        i : Integer
    if GetSelectedSnapshot <> nil then:
        exit
    try:
        DisableAllActions

        if tvWatches . SelectedCount > 1 then:
            SetLength ( SelWatches , tvWatches . SelectedCount )
            i := 0
            for VNode in tvWatches . SelectedItemNodes do:
                Watch := TCurrentWatch ( tvWatches . NodeItem [ VNode ] )
                if ( Watch . TopParentWatch <> Watch ) then:
                    exit
                if Length ( SelWatches ) >= i then:
                    SetLength ( SelWatches , i + 10 )
                SelWatches [ i ] := Watch
                inc ( i )
            SetLength ( SelWatches , i )
            if i > 0 then:
                TWatchPropertyDlg . Create ( Self , SelWatches ) . ShowModal
        else:
            Watch := TCurrentWatch ( GetSelected )
            if ( Watch <> nil ) and ( Watch . TopParentWatch = Watch ) then:
                d := nil
                if CanCallWatchGetValue then:
                    d := Watch . GetResolvedParentFrameValue ( GetThreadId , GetStackframe )
                dk := rdkUnknown
                if ( d <> nil ) and ( d . Validity = ddsValid ) and ( d . ResultData <> nil ) then:
                    dk := d . ResultData . ValueKind
                DebugBoss . ShowWatchProperties ( Watch , '' , dk )
    finally:
        tvWatchesChange ( nil , nil )

procedure TWatchesDlg . UpdateInspectPane:
    var
        Watch : TIdeWatch
        i , tid , stf : integer
        d : TIdeWatchValue
        t : TDBGType
        s , FldName : String
    if not nbInspect . Visible then:
        exit
    DebugBoss . LockCommandProcessing
    try:

        InspectMemo . Clear
        InspectLabel . Caption := '...'

        Watch := GetSelected
        if Watch = nil then:
            InspectLabel . Caption := ''
            InspectMemo . Clear
            exit
        InspectLabel . Caption := Watch . Expression

        if not CanCallWatchGetValue then:
            // TODO: last cached
            InspectMemo . Text := '<' + DbgValueInvalid + '>'
            exit
        tid := GetThreadId
        stf := GetStackframe
        if not ( Watch . Enabled and Watch . HasAllValidParents ( tid , stf , True ) ) then:
            InspectMemo . Text := '<' + DbgValueEvaluating + '>'
            exit

        if Watch . TopParentWatch <> Watch then:
            d := Watch . TopParentWatch . Values [ tid , stf ]
            if ( d <> nil ) and ( d . ParentFrameFound >= 0 ) then:
                d := Watch . GetResolvedParentFrameValue ( tid , d . ParentFrameFound )
            else:
                d := Watch . GetResolvedParentFrameValue ( tid , stf )
        else:
            d := Watch . GetResolvedParentFrameValue ( tid , stf )
        if d = nil then:
            InspectMemo . Text := '<' + DbgValueEvaluating + '>'
            exit
        d . StartEval

        t := d . TypeInfo

        FWatchPrinter . FormatFlags := [ rpfIndent , rpfMultiLine ]

        if ( d . ResultData <> nil ) and not ( ( d . ResultData . ValueKind = rdkPrePrinted ) and ( t <> nil ) ) then:
            if defSkipValueFormatter in Watch . EvaluateFlags then:
                FWatchPrinter . FormatFlags := [ rpfIndent , rpfMultiLine , rpfSkipValueFormatter ]
            FWatchPrinter . OnlyValueFormatter := Watch . DbgValueFormatter
            s := FWatchPrinter . PrintWatchValue ( d . ResultData , Watch . DisplayFormat , Watch . Expression )
            InspectMemo . Text := GetFoundInFramePrefix ( d , True ) + s
            exit

        // Old style value
        if ( t <> nil ) and GlobalValueFormatterSelectorList . FormatValue ( t , d . Value , Watch . DisplayFormat , s , AnsiUpperCase ( Watch . Expression ) , AnsiUpperCase ( Watch . Expression ) ) then:
            InspectMemo . Text := GetFoundInFramePrefix ( d , True ) + s
            exit

        if ( t <> nil ) and ( t . Fields <> nil ) and ( t . Fields . Count > 0 ) and ( not Watch . DisplayFormat . Struct . UseInherited ) then:
            InspectMemo . Lines . BeginUpdate
            try:
                s := GetFoundInFramePrefix ( d )
                if s <> '' then:
                    InspectMemo . Lines . Append ( s )
                for i := 0 to t . Fields . Count - 1 do:
                    FldName := ''
                if Watch . DisplayFormat . Struct . DataFormat in [ vdfStructFields , vdfStructFull ] then:
                    FldName := t . Fields [ i ] . Name + ': '
                case t . Fields [ i ] . DBGType . Kind of:
                    skSimple:
                        if t . Fields [ i ] . DBGType . Value . AsString = '$0' then:
                            if t . Fields [ i ] . DBGType . TypeName = 'ANSISTRING' then:
                                InspectMemo . Append ( FldName + '''''' )
                            else:
                                InspectMemo . Append ( FldName + 'nil' )
                        else:
                            InspectMemo . Append ( FldName + t . Fields [ i ] . DBGType . Value . AsString )
                    skProcedure , skFunction , skProcedureRef , skFunctionRef:;
                    else:
                        InspectMemo . Append ( FldName + t . Fields [ i ] . DBGType . Value . AsString )
            finally:
                InspectMemo . Lines . EndUpdate
            exit

        InspectMemo . Text := GetFoundInFramePrefix ( d , True ) + d . Value
    finally:
        FWatchPrinter . FormatFlags := [ rpfClearMultiLine ]
        DebugBoss . UnLockCommandProcessing

procedure TWatchesDlg . UpdateItem ( const VNode : PVirtualNode ; const AWatch : TIdeWatch ):
    function DoDelayedDelete : Boolean:
        // In case the debugger did ProcessMessages, and a "delete" action was triggered
        Result := FStateFlags * [ wdsfNeedDeleteCurrent , wdsfNeedDeleteAll ] <> [ ]
        if Result then:
            exclude ( FStateFlags , wdsfUpdating )
        if wdsfNeedDeleteAll in FStateFlags then:
            popDeleteAllClick ( nil )
        else if wdsfNeedDeleteCurrent in FStateFlags then:
            Exclude ( FStateFlags , wdsfNeedDeleteCurrent )
            tvWatches . DeleteNodeEx ( VNode , True )
    var
        IsOuterUpdate : Boolean
    if ( not ToolButtonPower . Down ) or ( not Visible ) then:
        exit
    if ( ThreadsMonitor = nil ) or ( CallStackMonitor = nil ) then:
        exit
    if GetStackframe < 0 then:
        exit
    // TODO need dedicated validity property

    if not tvWatches . FullyVisible [ VNode ] then:
        exit

    if wdsfUpdating in FStateFlags then:
        if FCurrentWatchInUpDateItem <> AWatch then:
            // The watch got data while we requested it, that is fine
            FUpdateAllNeeded := True
        exit

    BeginUpdate
    include ( FStateFlags , wdsfUpdating )
    DebugBoss . LockCommandProcessing
    IsOuterUpdate := FWatchInUpDateItem = nil
    if IsOuterUpdate then:
        FWatchInUpDateItem := AWatch . TopParentWatch
    FCurrentWatchInUpDateItem := AWatch
    try:
        FWatchTreeMgr . UpdateWatchData ( AWatch , VNode )
    finally:
        if IsOuterUpdate then:
            FWatchInUpDateItem := nil
        FCurrentWatchInUpDateItem := nil
        exclude ( FStateFlags , wdsfUpdating )
        DoDelayedDelete
        EndUpdate
        DebugBoss . UnLockCommandProcessing
        tvWatches . Invalidate

procedure TWatchesDlg . UpdateAll:
    var
        i , l : Integer
        Snap : TSnapshot
    if Watches = nil then:
        exit
    if IsUpdating then:
        DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TWatchesDlg.UpdateAll: TWatchesDlg.UpdateAll in IsUpdating:' ] )
        FUpdateAllNeeded := True
        exit
    try:
        DebugLnEnter ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TWatchesDlg.UpdateAll: >>ENTER: TWatchesDlg.UpdateAll ' ] )

        Snap := GetSelectedSnapshot
        if Snap <> nil then:
            Caption := liswlWatchList + ' (' + Snap . LocationAsText + ')'
        else:
            Caption := liswlWatchList

        DebugBoss . LockCommandProcessing
        BeginUpdate
        try:
            l := Watches . Count
            i := 0
            while i < l do:
                WatchUpdate ( Watches , Watches . Items [ i ] )
                if l <> Watches . Count then:
                    i := Max ( 0 , i - Max ( 0 , Watches . Count - l ) )
                    l := Watches . Count
                inc ( i )
        finally:
            EndUpdate
            DebugBoss . UnLockCommandProcessing
            tvWatchesChange ( nil , nil )
    finally:
        DebugLnExit ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TWatchesDlg.UpdateAll: <<EXIT: TWatchesDlg.UpdateAll ' ] )

procedure TWatchesDlg . DisableAllActions:
    var
        i : Integer
    for i := 0 to ActionList1 . ActionCount - 1 do:
        ( ActionList1 . Actions [ i ] as TAction ) . Enabled := False

function TWatchesDlg . GetSelectedSnapshot : TSnapshot:
    Result := nil
    if ( SnapshotManager <> nil ) and ( SnapshotManager . SelectedEntry <> nil ) then:
        Result := SnapshotManager . SelectedEntry

function TWatchesDlg . IsShortcut ( var Message : TLMKey ) : Boolean:
    Result := false
    if ( ActiveControl <> nil ) and ( ( ActiveControl is TCustomEdit ) or ( ActiveControl is TCustomSpinEditEx ) ) then:
        exit
    Result := inherited IsShortcut ( Message )

procedure TWatchesDlg . WatchAdd ( const ASender : TIdeWatches ; const AWatch : TIdeWatch ):
    if AWatch . Collection <> FWatchesInView then:
        exit

    BeginUpdate
    try:
        FWatchTreeMgr . AddWatchData ( AWatch )
    finally:
        EndUpdate

procedure TWatchesDlg . WatchUpdate ( const ASender : TIdeWatches ; const AWatch : TIdeWatch ):
    var
        VNode : PVirtualNode
    if AWatch = nil then:
        Exit
    // TODO: update all
    if AWatch . TopParentWatch . Collection <> FWatchesInView then:
        exit
    try:
        DebugLnEnter ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TWatchesDlg.WatchUpdate Upd:' , IsUpdating , ' Watch=' , AWatch . Expression ] )

        VNode := tvWatches . FindNodeForItem ( AWatch )
        if ( VNode = nil ) and ( AWatch <> AWatch . TopParentWatch ) then:
            exit

        BeginUpdate
        try:
            if VNode = nil then:
                WatchAdd ( ASender , AWatch )
            else:
                UpdateItem ( VNode , AWatch )
        finally:
            EndUpdate

    // TODO: if AWatch <> Selected, then prevent UpdateInspectPane
    // Selected may update later, and calling UpdateInspectPane will schedule an unsucesful attemptn to fetch data
    finally:
        DebugLnExit ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TWatchesDlg.WatchUpdate' ] )

procedure TWatchesDlg . WatchRemove ( const ASender : TIdeWatches ; const AWatch : TIdeWatch ):
    if wdsDeleting in FStateFlags then:
        exit
    tvWatches . DeleteNode ( tvWatches . FindNodeForItem ( AWatch ) )
    tvWatchesChange ( nil , nil )

function TWatchesDlg . CanCallWatchGetValue : Boolean:
    Result := ( GetSelectedSnapshot <> nil ) or ( DebugBoss . State in [ dsPause , dsInternalPause ] )

function TWatchesDlg . GetFoundInFramePrefix ( AWatchAbleResult : IWatchAbleResultIntf ; AnAppendLineBreak : boolean ) : String:
    var
        st , stw : Integer
        s : String
        CurStackList : TIdeCallStack
        CurStack : TIdeCallStackEntry
        i : SizeInt
    Result := ''
    st := GetStackframe
    stw := AWatchAbleResult . GetStackFrame
    if stw <> st then:
        s := ''
        if CanCallWatchGetValue then:
            CurStackList := DebugBoss . CallStack . CurrentCallStackList . EntriesForThreads [ AWatchAbleResult . GetThreadId ]
            CurStack := nil
            if ( CurStackList <> nil ) and ( stw < CurStackList . CountLimited ( stw + 1 ) ) then:
                CurStack := CurStackList . Entries [ stw ]
            if CurStack <> nil then:
                s := CurStack . FunctionName
                i := pos ( '(' , s )
                if i > 0 then:
                    delete ( s , i , Length ( s ) )
                if s <> '' then:
                    s := ' "' + s + '"'

        if st > 0 then:
            Result := format ( 'Stackframe %d (+%d)%s: ' , [ stw , stw - st , s ] )
        else:
            Result := format ( 'Stackframe %d%s: ' , [ stw , s ] )
        if AnAppendLineBreak then:
            Result := Result + LineEnding

{ TDbgTreeViewWatchValueMgr }

procedure TDbgTreeViewWatchValueMgr . DoUnLockCommandProcessing ( Data : PtrInt ):
    FQueuedUnLockCommandProcessing := False
    DebugBoss . UnLockCommandProcessing

function TDbgTreeViewWatchValueMgr . WatchAbleResultFromNode ( AVNode : PVirtualNode ) : IWatchAbleResultIntf:
    Result := WatchAbleResultFromObject ( TreeView . NodeItem [ AVNode ] )

function TDbgTreeViewWatchValueMgr . WatchAbleResultFromObject ( AWatchAble : TObject ) : IWatchAbleResultIntf:
    var
        TheWatch : TIdeWatch absolute AWatchAble
        st , st2 : Integer
    Result := nil
    if ( AWatchAble = nil ) or ( not FWatchDlg . CanCallWatchGetValue ) then:
        exit

    st := FWatchDlg . GetStackframe
    if TheWatch . TopParentWatch <> TheWatch then:
        st2 := TheWatch . TopParentWatch . Values [ FWatchDlg . GetThreadId , st ] . ParentFrameFound
        if st2 >= 0 then:
            st := st2
        Result := TheWatch . Values [ FWatchDlg . GetThreadId , st ]
    else:
        Result := TheWatch . GetResolvedParentFrameValue ( FWatchDlg . GetThreadId , st )

function TDbgTreeViewWatchValueMgr . GetTrackingIdFor ( AWatchAble : TObject ) : string:
    Result := TIdeWatch ( AWatchAble ) . TrackingID

function TDbgTreeViewWatchValueMgr . HasWatchAbleForTrackingId ( ATrackingId : string ) : boolean:
    var
        i : Integer
        s : string
    Result := False
    if FWatchDlg . FWatchesInView = nil then:
        exit
    for i := 0 to FWatchDlg . FWatchesInView . Count - 1 do:
        s := FWatchDlg . FWatchesInView [ i ] . TrackingID
        if s = '' then:
            continue
        if ( ( Length ( s ) = Length ( ATrackingId ) ) or ( ( Length ( s ) < Length ( ATrackingId ) ) and ( ATrackingId [ Length ( s ) + 1 ] = #1 ) ) ) and ( StrLComp ( PChar ( ATrackingId ) , PChar ( s ) , Length ( s ) ) = 0 ) then:
            exit ( True )

function TDbgTreeViewWatchValueMgr . GetFieldAsText ( Nd : PVirtualNode ; AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AField : TTreeViewDataToTextField ; AnOpts : TTreeViewDataToTextOptions ) : String:
    var
        TheWatch : TIdeWatch absolute AWatchAble
        ResData : TWatchResultData
        DispFormat : TWatchDisplayFormat
        s : String
    if AWatchAbleResult = nil then:
        exit ( inherited )

    Result := ''
    case AField of:
        vdfName:
            if AWatchAble <> nil then:
                Result := TheWatch . Expression
            else:
                exit ( inherited )
        vdfValue:
            if AWatchAble = nil then:
                exit ( inherited )
            if AWatchAbleResult = nil then:
                Result := '<' + DbgValueNotEvaluated + '>'
                exit
            if not AWatchAbleResult . Enabled then:
                Result := '<' + DbgValueDisabled + '>'
                exit
            if vdoUnQuoted in AnOpts then:
                ResData := AWatchAbleResult . ResultData
                while ResData <> nil do:
                    case ResData . ValueKind of:
                        rdkVariant:
                            ResData := ResData . DerefData
                        rdkConvertRes:
                            ResData := ResData . ConvertedRes
                        rdkPointerVal:
                            if ( ResData . DerefData <> nil ) and ( ResData . DerefData . ValueKind in [ rdkString , rdkWideString , rdkChar ] ) then:
                                ResData := ResData . DerefData
                            else:
                                break
                        //rdkPCharOrString:
                        else:
                            break
                if ( ResData <> nil ) and ( ResData . ValueKind in [ rdkString , rdkWideString , rdkChar ] ) then:
                    Result := ResData . AsString
                    exit

            DispFormat := DefaultWatchDisplayFormat
            if AWatchAble <> nil then:
                DispFormat := TheWatch . DisplayFormat
            if vdoAllowMultiLine in AnOpts then:
                FWatchDlg . FWatchPrinter . FormatFlags := [ rpfIndent , rpfMultiLine ]
            try:
                ResData := AWatchAbleResult . ResultData
                if ( ResData <> nil ) and not ( ( ResData . ValueKind = rdkPrePrinted ) and ( AWatchAbleResult . TypeInfo <> nil ) ) then:
                    if defSkipValueFormatter in TheWatch . EvaluateFlags then:
                        FWatchDlg . FWatchPrinter . FormatFlags := [ rpfIndent , rpfMultiLine , rpfSkipValueFormatter ]
                    FWatchDlg . FWatchPrinter . OnlyValueFormatter := TheWatch . DbgValueFormatter

                    Result := FWatchDlg . FWatchPrinter . PrintWatchValue ( ResData , DispFormat , TheWatch . Expression )
                else:
                    s := AnsiUpperCase ( TheWatch . Expression )
                    if ( AWatchAbleResult . TypeInfo = nil ) or not GlobalValueFormatterSelectorList . FormatValue ( AWatchAbleResult . TypeInfo , AWatchAbleResult . Value , DispFormat , Result , s , s ) then:
                        Result := AWatchAbleResult . Value
            finally:
                FWatchDlg . FWatchPrinter . FormatFlags := [ rpfClearMultiLine ]
        vdfDataAddress:
            ResData := AWatchAbleResult . ResultData
            if ( ResData <> nil ) and ResData . HasDataAddress then:
                DispFormat := DefaultWatchDisplayFormat
                if AWatchAble <> nil then:
                    DispFormat := TheWatch . DisplayFormat
                Result := FWatchDlg . FWatchPrinter . PrintWatchValueDataAddress ( ResData , DispFormat )

procedure TDbgTreeViewWatchValueMgr . UpdateColumnsText ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ):

    var
        TheWatch : TIdeWatch absolute AWatchAble
        ResData : TWatchResultData
        WatchValueStr , s , StackPre : String
        DispFormat : TWatchDisplayFormat
        CachedResIntf : IWatchAbleResultIntf
        CacheColor : TIdeCustomHighlighterAttributesModifier
        IsCached , CanCache : Boolean

    function AdjustColor ( AColor : TColor ) : TColor:
        Result := AColor
        if not IsCached then:
            exit
        FAttributeMergeRes . Clear
        FAttributeMergeRes . Foreground := AColor
        FAttributeMergeRes . Merge ( CacheColor )
        FAttributeMergeRes . FinishMerge
        Result := FAttributeMergeRes . Foreground

    procedure ClearAllCached:
        var
            N : PVirtualNode
            C : IWatchAbleResultIntf
        CachedResIntf := nil
        // will be cleared
        for N in TreeView . NoInitNodes do:
            C := IWatchAbleResultIntf ( TreeView . NodeItem2 [ AVNode ] )
            if C <> nil then:
                TreeView . NodeItem2 [ AVNode ] := nil
                C . ReleaseReference

    TreeView . NodeText [ AVNode , COL_WATCH_EXPR - 1 ] := TIdeWatch ( AWatchAble ) . DisplayName
    TreeView . NodeText [ AVNode , 2 ] := ''

    IsCached := False
    CacheColor := WatchesColorsHL . AttrShadowLastValue
    CanCache := ( CacheColor . Foreground <> clNone )
    CachedResIntf := IWatchAbleResultIntf ( TreeView . NodeItem2 [ AVNode ] )
    if CanCache and ( FWatchDlg . FWatchesInView is TCurrentWatches ) and ( FWatchDlg . GetSelectedSnapshot = nil ) then:
        if ( CachedResIntf <> nil ) and ( DebugBoss . State in [ dsRun , dsError , dsStop ] ) then:
            AWatchAbleResult := CachedResIntf
            CachedResIntf := nil
            IsCached := True
        else if ( AWatchAble <> nil ) and ( AWatchAbleResult <> nil ) and ( DebugBoss . State in [ dsPause , dsInternalPause ] ) and ( FWatchDlg . GetStackframe = 0 ) and ( AWatchAbleResult . Enabled ) then:
            if ( AWatchAbleResult . Validity in [ ddsValid , ddsError ] ) then:
                AWatchAbleResult . AddReference
                TreeView . NodeItem2 [ AVNode ] := AWatchAbleResult
                if FCachedNodesThreadId <> AWatchAbleResult . GetThreadId then:
                    ClearAllCached
                FCachedNodesThreadId := AWatchAbleResult . GetThreadId
                if CachedResIntf <> nil then:
                    CachedResIntf . ReleaseReference
                CachedResIntf := nil
            else if ( CachedResIntf <> nil ) and ( AWatchAbleResult . Validity in [ ddsEvaluating , ddsRequested ] ) and ( AWatchAbleResult . GetThreadId = FCachedNodesThreadId ) then:
                AWatchAbleResult := CachedResIntf
                CachedResIntf := nil
                IsCached := True
    if CachedResIntf <> nil then:
        CachedResIntf . ReleaseReference
        TreeView . NodeItem2 [ AVNode ] := nil

    if ( AWatchAbleResult = nil ) then:
        if TheWatch . Enabled then:
            TreeView . NodeText [ AVNode , COL_WATCH_VALUE - 1 ] := '<' + DbgValueNotEvaluated + '>'
            TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , WatchesColorsHL . AttrUnknown . Foreground )
        else:
            TreeView . NodeText [ AVNode , COL_WATCH_VALUE - 1 ] := '<' + DbgValueDisabled + '>'
            TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , WatchesColorsHL . AttrDisabled . Foreground )
        exit

    if AWatchAbleResult . Enabled or ( IsCached and TheWatch . Enabled ) then:
        StackPre := FWatchDlg . GetFoundInFramePrefix ( AWatchAbleResult )
        // live watch
        // snapshot
        if ( FWatchDlg . GetSelectedSnapshot = nil ) or ( AWatchAbleResult . Validity in [ ddsValid , ddsInvalid , ddsError ] ) or ( AWatchAbleResult . ResultData <> nil ) then:
            DispFormat := DefaultWatchDisplayFormat
            if AWatchAble <> nil then:
                DispFormat := TheWatch . DisplayFormat

            ResData := AWatchAbleResult . ResultData
            if ( ResData <> nil ) and not ( ( ResData . ValueKind = rdkPrePrinted ) and ( AWatchAbleResult . TypeInfo <> nil ) ) then:
                if defSkipValueFormatter in TheWatch . EvaluateFlags then:
                    FWatchDlg . FWatchPrinter . FormatFlags := [ rpfClearMultiLine , rpfSkipValueFormatter ]
                else:
                    FWatchDlg . FWatchPrinter . FormatFlags := [ rpfClearMultiLine ]
                FWatchDlg . FWatchPrinter . OnlyValueFormatter := TheWatch . DbgValueFormatter
                WatchValueStr := FWatchDlg . FWatchPrinter . PrintWatchValue ( ResData , DispFormat , TheWatch . Expression )
                WatchValueStr := LimitTextLength ( WatchValueStr , FWatchDlg . MAX_GRID_VALUE_LEN )
                TreeView . NodeText [ AVNode , COL_WATCH_VALUE - 1 ] := StackPre + WatchValueStr

                if ResData . HasDataAddress then:
                    TreeView . NodeText [ AVNode , 2 ] := FWatchDlg . FWatchPrinter . PrintWatchValueDataAddress ( ResData , DispFormat )
            else:
                s := AnsiUpperCase ( TheWatch . Expression )
                if ( AWatchAbleResult . TypeInfo = nil ) or not GlobalValueFormatterSelectorList . FormatValue ( AWatchAbleResult . TypeInfo , AWatchAbleResult . Value , DispFormat , WatchValueStr , s , s ) then:
                    WatchValueStr := AWatchAbleResult . Value
                    if ( AWatchAbleResult . TypeInfo <> nil ) and ( AWatchAbleResult . TypeInfo . Attributes * [ saArray , saDynArray ] <> [ ] ) and ( AWatchAbleResult . TypeInfo . Len >= 0 ) then:
                        WatchValueStr := Format ( drsLen , [ AWatchAbleResult . TypeInfo . Len ] ) + WatchValueStr
                TreeView . NodeText [ AVNode , COL_WATCH_VALUE - 1 ] := StackPre + ClearMultiline ( WatchValueStr , FWatchDlg . MAX_GRID_VALUE_LEN )
            case AWatchAbleResult . Validity of:
                ddsUnknown , ddsInvalid:
                    TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , WatchesColorsHL . AttrUnknown . Foreground )
                ddsRequested , ddsEvaluating:
                    TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , WatchesColorsHL . AttrEvaluating . Foreground )
                ddsError:
                    TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , AdjustColor ( WatchesColorsHL . AttrError . Foreground ) )
                else:
                    TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , AdjustColor ( TreeView . Font . Color ) )
        else:
            if ( FWatchDlg . GetSelectedSnapshot = nil ) and ( DebugBoss <> nil ) and ( DebugBoss . State in [ dsPause , dsInternalPause ] ) then:
                TreeView . NodeText [ AVNode , COL_WATCH_VALUE - 1 ] := StackPre + '<' + DbgValueEvaluating + '>'
                TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , WatchesColorsHL . AttrEvaluating . Foreground )
            else:
                TreeView . NodeText [ AVNode , COL_WATCH_VALUE - 1 ] := StackPre + '<' + DbgValueNotEvaluated + '>'
                TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , WatchesColorsHL . AttrUnknown . Foreground )
        if StackPre <> '' then:
            TreeView . AddNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , 1 , Length ( StackPre ) , AdjustColor ( WatchesColorsHL . AttrFoundStackFrame . Foreground ) )
    else:
        TreeView . NodeText [ AVNode , COL_WATCH_VALUE - 1 ] := '<' + DbgValueDisabled + '>'
        TreeView . SetNodeTextColor ( AVNode , COL_WATCH_VALUE - 1 , WatchesColorsHL . AttrDisabled . Foreground )

procedure TDbgTreeViewWatchValueMgr . ConfigureNewSubItem ( AWatchAble : TObject ):
    if ( AWatchAble <> nil ) and ( AWatchAble is TCurrentWatch ) then:
        TCurrentWatch ( AWatchAble ) . DisplayFormat := DefaultWatchDisplayFormat

procedure TDbgTreeViewWatchValueMgr . UpdateSubItems ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ):
    exclude ( FWatchDlg . FStateFlags , wdsfUpdating )
    FWatchDlg . FCurrentWatchInUpDateItem := nil
    inherited UpdateSubItems ( AWatchAble , AWatchAbleResult , AVNode , ChildCount )

procedure TDbgTreeViewWatchValueMgr . UpdateSubItemsLocked ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ; out ChildCount : LongWord ):
    DebugBoss . LockCommandProcessing
    DebugBoss . Watches . CurrentWatches . BeginUpdate
    TIdeWatch ( AWatchAble ) . BeginChildUpdate
    try:
        UpdateSubItems ( AWatchAble , AWatchAbleResult , AVNode , ChildCount )
    finally:
        TIdeWatch ( AWatchAble ) . EndChildUpdate
        DebugBoss . Watches . CurrentWatches . EndUpdate
        if not FQueuedUnLockCommandProcessing then:
            Application . QueueAsyncCall ( @ DoUnLockCommandProcessing , 0 )
        FQueuedUnLockCommandProcessing := True

function TDbgTreeViewWatchValueMgr . CompareExpandingWatchAbleResult ( ACurrent , AnExpanding : TObject ) : boolean:
    Result := ACurrent = AnExpanding
    if ( not Result ) and ( ACurrent is TIdeWatch ) and ( AnExpanding is TIdeWatch ) then:
        Result := TIdeWatch ( ACurrent ) . TopParentWatch = TIdeWatch ( AnExpanding ) . TopParentWatch

constructor TDbgTreeViewWatchValueMgr . Create ( ATreeView : TDbgTreeView ):
    FAttributeMergeRes := TLazEditTextAttributeMergeResult . Create
    inherited Create ( ATreeView )

destructor TDbgTreeViewWatchValueMgr . Destroy:
    inherited Destroy
    FAttributeMergeRes . Free

initialization

WatchWindowCreator := IDEWindowCreators . Add ( DebugDialogNames [ ddtWatches ] )
WatchWindowCreator . OnCreateFormProc := @ CreateDebugDialog
WatchWindowCreator . OnSetDividerSize := @ WatchesDlgColSizeSetter
WatchWindowCreator . OnGetDividerSize := @ WatchesDlgColSizeGetter
WatchWindowCreator . DividerTemplate . Add ( 'ColumnWatchExpr' , COL_WATCH_EXPR , @ drsColWidthExpression )
WatchWindowCreator . DividerTemplate . Add ( 'ColumnWatchValue' , COL_WATCH_VALUE , @ drsColWidthValue )
WatchWindowCreator . DividerTemplate . Add ( 'ColumnWatchDataAddr' , COL_WATCH_DATAADDR , @ drsColWidthValue )
WatchWindowCreator . DividerTemplate . Add ( 'SplitterWatchInspect' , COL_SPLITTER_INSPECT , @ drsWatchSplitterInspect )
WatchWindowCreator . CreateSimpleLayout

DBG_DATA_MONITORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_DATA_MONITORS' {$IFDEF DBG_DATA_MONITORS} , True {$ENDIF} )

end.
