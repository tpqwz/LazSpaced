{ $Id$ }
{               ----------------------------------------------
                 breakpointsdlg.pp  -  Overview of breakpoints
                ----------------------------------------------

 @created(Fri Dec 14st WET 2001)
 @lastmod($Date$)
 @author(Shane Miller)
 @author(Marc Weustink <marc@@dommelstein.net>)

 This unit contains the Breakpoint dialog.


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

unit BreakPointsDlg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazFileUtils , Forms , Controls , Dialogs , IDEWindowIntf , Menus , ComCtrls , Debugger , DebuggerDlg , ActnList , ExtCtrls , StdCtrls , IDEImagesIntf , {$ifdef Windows} ActiveX , {$else} laz . FakeActiveX , {$endif} DbgIntfDebuggerBase , DbgIntfMiscClasses , BaseDebugManager , IdeDebuggerStringConstants , DebuggerTreeView , breakpointgroupframe , IdeDebuggerOpts , EnvDebuggerOptions , IdeIntfStrConsts , SrcEditorIntf , laz . VirtualTrees

type
    TBreakPointsDlgState = ( bpdsItemsNeedUpdate , bpdsInEndUpdate )
    TBreakPointsDlgStates = set of TBreakPointsDlgState

    { TBreakPointsDlg }

    TBreakPointsDlg = class ( TBreakPointsDlgBase , IFPObserver ):
        actAddSourceBP : TAction
        actAddAddressBP : TAction
        actAddWatchPoint : TAction
        actGroupSetNone : TAction
        actGroupSetNew : TAction
        actAddException : TAction
        actPowerExcept : TAction
        actPowerBreak : TAction
        actShow : TAction
        actProperties : TAction
        actToggleCurrentEnable : TAction
        actDeleteAllInSrc : TAction
        actEnableSelected : TAction
        actDisableSelected : TAction
        actDeleteSelected : TAction
        actEnableAll : TAction
        actDisableAll : TAction
        actDeleteAll : TAction
        actEnableAllInSrc : TAction
        actDisableAllInSrc : TAction
        ActionList1 : TActionList
        popAddException : TMenuItem
        tbGroupByBrkGroup : TToolButton
        ToolButton1 : TToolButton
        tbShowBreakPoints : TToolButton
        tbShowException : TToolButton
        tbShowDivider : TToolButton
        tbExceptIgnoreAll : TToolButton
        tbBreakIgnoreAll : TToolButton
        tbIgnoreDivider : TToolButton
        tbShowBreakAndExcept : TToolButton
        ToolButton2 : TToolButton
        tvBreakPoints : TDbgTreeView
        popGroupSep : TMenuItem
        popGroupSetNew : TMenuItem
        popGroupSetNone : TMenuItem
        popGroup : TMenuItem
        popAddWatchPoint : TMenuItem
        popAddAddressBP : TMenuItem
        N0 : TMenuItem
        popShow : TMenuItem
        mnuPopup : TPopupMenu
        popAdd : TMenuItem
        popAddSourceBP : TMenuItem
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
        N3 : TMenuItem
        //--------------
        popDisableAllSameSource : TMenuItem
        popEnableAllSameSource : TMenuItem
        popDeleteAllSameSource : TMenuItem
        ToolBar1 : TToolBar
        ToolButtonAdd : TToolButton
        ToolButtonProperties : TToolButton
        ToolSep2 : TToolButton
        ToolButtonEnable : TToolButton
        ToolButtonDisable : TToolButton
        ToolButtonTrash : TToolButton
        ToolSep1 : TToolButton
        ToolButtonEnableAll : TToolButton
        ToolButtonDisableAll : TToolButton
        ToolButtonTrashAll : TToolButton
        procedure actAddAddressBPExecute ( Sender : TObject )
        procedure actAddExceptionExecute ( Sender : TObject )
        procedure actAddSourceBPExecute ( Sender : TObject )
        procedure actAddWatchPointExecute ( Sender : TObject )
        procedure actDisableSelectedExecute ( Sender : TObject )
        procedure actEnableSelectedExecute ( Sender : TObject )
        procedure actGroupSetNoneExecute ( Sender : TObject )
        procedure actGroupSetNewExecute ( Sender : TObject )
        procedure actShowExecute ( Sender : TObject )
        procedure BreakpointsDlgCREATE ( Sender : TObject )
        procedure mnuPopupPopup ( Sender : TObject )
        procedure popDeleteAllSameSourceCLICK ( Sender : TObject )
        procedure popDisableAllSameSourceCLICK ( Sender : TObject )
        procedure popEnableAllSameSourceCLICK ( Sender : TObject )
        procedure popPropertiesClick ( Sender : TObject )
        procedure popEnabledClick ( Sender : TObject )
        procedure popDeleteClick ( Sender : TObject )
        procedure popDisableAllClick ( Sender : TObject )
        procedure popEnableAllClick ( Sender : TObject )
        procedure popDeleteAllClick ( Sender : TObject )
        procedure tbBreakIgnoreAllClick ( Sender : TObject )
        procedure tbExceptIgnoreAllClick ( Sender : TObject )
        procedure tbGroupByBrkGroupClick ( Sender : TObject )
        procedure tbShowBreakPointsClick ( Sender : TObject )
        procedure tvBreakPointsChange ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure tvBreakPointsCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer )
        procedure tvBreakPointsDragDrop ( Sender : TBaseVirtualTree ; Source : TObject ; DataObject : IDataObject ; Formats : TFormatArray ; Shift : TShiftState ; const Pt : TPoint ; var Effect : LongWord ; Mode : TDropMode )
        procedure tvBreakPointsDragOver ( Sender : TBaseVirtualTree ; Source : TObject ; Shift : TShiftState ; State : TDragState ; const Pt : TPoint ; Mode : TDropMode ; var Effect : LongWord ; var Accept : Boolean )
        procedure tvBreakPointsStartDrag ( Sender : TObject ; var DragObject : TDragObject )
        procedure tvBreakPointsEndDrag ( Sender , Target : TObject ; X , Y : Integer )
        procedure tvBreakPointsFocusChanged ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex )
        procedure tvBreakPointsHeaderClick ( Sender : TVTHeader ; HitInfo : TVTHeaderHitInfo )
        procedure tvBreakPointsNodeDblClick ( Sender : TBaseVirtualTree ; const HitInfo : THitInfo )
        private
        FSecondarySortCol , FCurrentSortCol : TColumnIndex
        FSecondarySortDir : TSortDirection
        FBaseDirectory : string
        FStates : TBreakPointsDlgStates
        FUngroupedHeader , FAddGroupedHeader : TBreakpointGroupFrame
        FDragSource : Boolean
        FLastTargetHeader : TBreakpointGroupFrame
        FBreakPowerImgIdx , FExceptPowerImgIdx : array [ boolean ] of integer

        function GetDropTargetGroup ( ANode : PVirtualNode ) : TBreakpointGroupFrame
        procedure DoDetermineDropMode ( const P : TPoint ; var HitInfo : THitInfo ; var NodeRect : TRect ; var DropMode : TDropMode )
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure BreakPointAdd ( const {%H-} ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint )
        procedure BreakPointUpdate ( const ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint )
        procedure BreakPointRemove ( const {%H-} ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint )
        procedure ExceptionAdd ( const ASender : TIDEExceptions ; const AnException : TIDEException )
        procedure ExceptionRemove ( const ASender : TIDEExceptions ; const AnException : TIDEException )
        procedure ExceptionUpdate ( const ASender : TIDEExceptions ; const AnException : TIDEException )
        procedure DoGroupDeleteBtnClicked ( Sender : TBreakpointGroupFrame ; BrkGroup : TIDEBreakPointGroup )
        procedure FPOObservedChanged ( ASender : TObject ; Operation : TFPObservedOperation ; Data : Pointer )
        procedure ClearTree
        procedure DoItemRemoved ( Sender : TDbgTreeView ; AnItem : TObject ; ANode : PVirtualNode )
        function GetNodeForBrkGroup ( const ABrkGroup : TIDEBreakPointGroup ; AOnlyExisting : Boolean = False ) : PVirtualNode
        procedure SetBaseDirectory ( const AValue : string )
        procedure popSetGroupItemClick ( Sender : TObject )
        procedure SetGroup ( const NewGroup : TIDEBreakPointGroup )

        function FindParentNode ( const ABreakpoint : TIdeTracePoint ) : PVirtualNode
        procedure ChangeParentNode ( const ANode , ANewParentNode : PVirtualNode )
        function GetGroupFrame ( const ANode : PVirtualNode ) : TBreakpointGroupFrame; inline;
        procedure UpdateItem ( const AVNode : PVirtualNode ; const ABreakpoint : TIdeTracePoint )
        procedure UpdateAll

        procedure DeleteSelectedBreakpoints
        procedure JumpToCurrentBreakPoint
        procedure ShowProperties
        protected
        function IsShowingBreaks : boolean; inline;
        function IsShowingExcepts : boolean; inline;
        procedure AcceptGroupHeaderDrop ( ADroppedGroupFrame : TBreakpointGroupFrame ; ATargetNode : PVirtualNode ); override;
        procedure DoBreakPointsChanged; override;
        procedure DoExceptionsChanged; override;
        procedure DoBeginUpdate; override;
        procedure DoEndUpdate; override;
        procedure DisableAllActions
        function ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean
        procedure ColSizeSetter ( AColId : Integer ; ASize : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        public
        property BaseDirectory : string read FBaseDirectory write SetBaseDirectory
        property BreakPoints
        property Exceptions

function GetBreakPointStateDescription ( ABreakpoint : TBaseBreakpoint ) : string
function GetBreakPointActionsDescription ( ABreakpoint : TBaseBreakpoint ) : string

implementation

{$R *.lfm}

var
    BreakPointDlgWindowCreator : TIDEWindowCreator

const
    COL_BREAK_STATE = 1
    COL_BREAK_FILE = 2
    COL_BREAK_LINE = 3
    COL_BREAK_CONDITION = 4
    COL_BREAK_ACTION = 5
    COL_BREAK_PASS = 6
    COL_BREAK_GROUP = 7
    COL_WIDTHS : Array [ 0 .. 6 ] of integer = ( 60 , 150 , 100 , 75 , 150 , 100 , 80 )

function BreakPointDlgColSizeGetter ( AForm : TCustomForm ; AColId : Integer ; var ASize : Integer ) : Boolean:
    Result := AForm is TBreakPointsDlg
    if Result then:
        Result := TBreakPointsDlg ( AForm ) . ColSizeGetter ( AColId , ASize )

procedure BreakPointDlgColSizeSetter ( AForm : TCustomForm ; AColId : Integer ; ASize : Integer ):
    if AForm is TBreakPointsDlg then:
        TBreakPointsDlg ( AForm ) . ColSizeSetter ( AColId , ASize )

function GetBreakPointStateDescription ( ABreakpoint : TBaseBreakpoint ) : string:
    var
        DEBUG_STATE : array [ Boolean , TValidState ] of ShortString
    DEBUG_STATE [ false , vsUnknown ] := lisOff
    DEBUG_STATE [ false , vsValid ] := lisBPSDisabled
    DEBUG_STATE [ false , vsInvalid ] := lisInvalidOff
    DEBUG_STATE [ false , vsPending ] := lisInvalidOff
    DEBUG_STATE [ true , vsUnknown ] := lisOn
    DEBUG_STATE [ true , vsValid ] := lisBPSEnabled
    DEBUG_STATE [ true , vsInvalid ] := lisInvalidOn
    DEBUG_STATE [ true , vsPending ] := lisPendingOn
    if ABreakpoint is TIDEException then:
        Result := DEBUG_STATE [ ABreakpoint . Enabled , vsValid ]
    else:
        Result := DEBUG_STATE [ ABreakpoint . Enabled , ABreakpoint . Valid ]

function GetBreakPointActionsDescription ( ABreakpoint : TBaseBreakpoint ) : string:
    var
        DEBUG_ACTION : array [ TIDEBreakPointAction ] of ShortString
        CurBreakPoint : TIdeTracePoint
        Action : TIDEBreakPointAction
    Result := ''

    if ABreakpoint is TIDEException then:
        DEBUG_ACTION [ bpaStop ] := lisSkipException
    else:
        DEBUG_ACTION [ bpaStop ] := lisBreak
    DEBUG_ACTION [ bpaEnableGroup ] := lisEnableGroups
    DEBUG_ACTION [ bpaDisableGroup ] := lisDisableGroups
    DEBUG_ACTION [ bpaLogMessage ] := lisLogMessage
    DEBUG_ACTION [ bpaEValExpression ] := lisLogEvalExpression
    DEBUG_ACTION [ bpaLogCallStack ] := lisLogCallStack
    DEBUG_ACTION [ bpaTakeSnapshot ] := lisTakeSnapshot

    if ABreakpoint is TIdeTracePoint then:
        CurBreakPoint := TIdeTracePoint ( ABreakpoint )
        for Action := Low ( TIDEBreakPointAction ) to High ( TIDEBreakPointAction ) do:
            if Action in CurBreakpoint . Actions then:
                if Result <> '' then:
                    Result := Result + ', '
                Result := Result + DEBUG_ACTION [ Action ]

procedure TBreakPointsDlg . BreakPointAdd ( const ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint ):
    var
        VNode , p : PVirtualNode
        g : TBreakpointGroupFrame
    if not ( tbShowBreakPoints . Down or tbShowBreakAndExcept . Down ) then:
        exit
    BeginUpdate
    try:
        VNode := tvBreakPoints . FindNodeForItem ( ABreakpoint )
        if VNode = nil then:
            p := FindParentNode ( ABreakpoint )
            VNode := tvBreakPoints . AddChild ( p , ABreakpoint )
            g := GetGroupFrame ( p )
            if g <> nil then:
                g . UpdateDisplay
            tvBreakPoints . SelectNode ( VNode )
        UpdateItem ( VNode , ABreakPoint )
    finally:
        EndUpdate

procedure TBreakPointsDlg . BreakPointUpdate ( const ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint ):
    var
        VNode : PVirtualNode
    if BreakPoints <> nil then:
        actPowerBreak . Checked := not BreakPoints . IgnoreAll
        tbBreakIgnoreAll . ImageIndex := FBreakPowerImgIdx [ actPowerBreak . Checked ]

    if ABreakpoint = nil then:
        UpdateAll
        exit

    BeginUpdate
    try:
        VNode := tvBreakPoints . FindNodeForItem ( ABreakpoint )
        if VNode = nil then:
            BreakPointAdd ( ASender , ABreakPoint )
        else:
            if UpdateCount > 0 then:
                Include ( FStates , bpdsItemsNeedUpdate )
                exit
            UpdateItem ( VNode , ABreakPoint )

    finally:
        EndUpdate

procedure TBreakPointsDlg . BreakPointRemove ( const ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint ):
    BeginUpdate
    try:
        tvBreakPoints . DeleteNode ( tvBreakPoints . FindNodeForItem ( ABreakpoint ) )
    finally:
        EndUpdate

procedure TBreakPointsDlg . ExceptionAdd ( const ASender : TIDEExceptions ; const AnException : TIDEException ):
    var
        VNode , p : PVirtualNode
        g : TBreakpointGroupFrame
    if not ( tbShowException . Down or tbShowBreakAndExcept . Down ) then:
        exit
    BeginUpdate
    try:
        VNode := tvBreakPoints . FindNodeForItem ( AnException )
        if VNode = nil then:
            p := FindParentNode ( AnException )
            VNode := tvBreakPoints . AddChild ( p , AnException )
            g := GetGroupFrame ( p )
            if g <> nil then:
                g . UpdateDisplay
            tvBreakPoints . SelectNode ( VNode )

        UpdateItem ( VNode , AnException )
    finally:
        EndUpdate

procedure TBreakPointsDlg . ExceptionRemove ( const ASender : TIDEExceptions ; const AnException : TIDEException ):
    BeginUpdate
    try:
        tvBreakPoints . DeleteNode ( tvBreakPoints . FindNodeForItem ( AnException ) )
    finally:
        EndUpdate

procedure TBreakPointsDlg . ExceptionUpdate ( const ASender : TIDEExceptions ; const AnException : TIDEException ):
    var
        VNode : PVirtualNode
    if Exceptions <> nil then:
        actPowerExcept . Checked := not Exceptions . IgnoreAll
        tbExceptIgnoreAll . ImageIndex := FExceptPowerImgIdx [ actPowerExcept . Checked ]

    if AnException = nil then:
        Exit

    BeginUpdate
    try:
        VNode := tvBreakPoints . FindNodeForItem ( AnException )
        if VNode = nil then:
            ExceptionAdd ( ASender , AnException )
        else:
            if UpdateCount > 0 then:
                Include ( FStates , bpdsItemsNeedUpdate )
                exit
            UpdateItem ( VNode , AnException )
    finally:
        EndUpdate

procedure TBreakPointsDlg . DoGroupDeleteBtnClicked ( Sender : TBreakpointGroupFrame ; BrkGroup : TIDEBreakPointGroup ):
    var
        ConfirmDeleteDlg : TTaskDialog
        DlgResult : TModalResult
        i : Integer
    if BrkGroup . Count = 0 then:
        BrkGroup . Free
        exit

    ConfirmDeleteDlg := TTaskDialog . Create ( Self )
    try:
        ConfirmDeleteDlg . Flags := [ tfAllowDialogCancellation ]
        ConfirmDeleteDlg . Caption := 'Delete breakpoint group'
        ConfirmDeleteDlg . Title := Format ( 'The breakpoint group "%s" will be deleted.' , [ BrkGroup . Name ] )
        ConfirmDeleteDlg . Text := 'Please choose what to do with the breakpoints in the group:'
        ConfirmDeleteDlg . MainIcon := tdiWarning

        with ConfirmDeleteDlg . RadioButtons . Add do:
            ModalResult := 1
            Default := True
            Caption := 'Keep Breakpoints'
        with ConfirmDeleteDlg . RadioButtons . Add do:
            ModalResult := 2
            Caption := 'Delete Breakpoints'

        if not ConfirmDeleteDlg . Execute ( ) then:
            exit
        DlgResult := ConfirmDeleteDlg . ModalResult
        if ( DlgResult = mrOK ) and ( nil <> ConfirmDeleteDlg . RadioButton ) then:
            if ConfirmDeleteDlg . RadioButton . ModalResult = 2 then:
                for i := BrkGroup . Count - 1 downto 0 do:
                    BrkGroup . Breakpoints [ i ] . ReleaseReference
            BrkGroup . Free
    finally:
        ConfirmDeleteDlg . free

procedure TBreakPointsDlg . FPOObservedChanged ( ASender : TObject ; Operation : TFPObservedOperation ; Data : Pointer ):
    var
        GrpHeader : TBreakpointGroupFrame
        VNode : PVirtualNode
    if ASender <> DebugBoss . BreakPointGroups then:
        exit
    BeginUpdate
    try:
        case Operation of:
            ooChange:
                if Data = nil then:
                    // several items where updated
                    UpdateAll
                else:
                    GrpHeader := GetGroupFrame ( GetNodeForBrkGroup ( TIDEBreakPointGroup ( Data ) ) )
                    if GrpHeader <> nil then:
                        GrpHeader . UpdateDisplay
                        tvBreakPoints . Invalidate
            ooFree:;
            ooAddItem:
                GetNodeForBrkGroup ( TIDEBreakPointGroup ( Data ) )
            ooDeleteItem:
                VNode := GetNodeForBrkGroup ( TIDEBreakPointGroup ( Data ) , True )
                if VNode <> nil then:
                    tvBreakPoints . DeleteNode ( VNode )
            ooCustom:;
    finally:
        EndUpdate

procedure TBreakPointsDlg . ClearTree:
    var
        PVNode : PVirtualNode
    BeginUpdate
    try:
        tvBreakPoints . Clear

        PVNode := tvBreakPoints . AddChild ( nil , nil )
        FUngroupedHeader := TBreakpointGroupFrame . Create ( Self , tvBreakPoints , PVNode , nil )
        FUngroupedHeader . NodeVisible := tbGroupByBrkGroup . Down
        tvBreakPoints . NodeControl [ PVNode ] := FUngroupedHeader

        PVNode := tvBreakPoints . AddChild ( nil , nil )
        FAddGroupedHeader := TBreakpointGroupFrame . Create ( Self , tvBreakPoints , PVNode , nil , bgfAddNewGroup )
        FAddGroupedHeader . NodeVisible := False
        tvBreakPoints . NodeControl [ PVNode ] := FAddGroupedHeader
    finally:
        EndUpdate

procedure TBreakPointsDlg . DoItemRemoved ( Sender : TDbgTreeView ; AnItem : TObject ; ANode : PVirtualNode ):
    tvBreakPointsChange ( nil , nil )

function TBreakPointsDlg . GetNodeForBrkGroup ( const ABrkGroup : TIDEBreakPointGroup ; AOnlyExisting : Boolean ) : PVirtualNode:
    var
        PVNode : PVirtualNode
        GrpHeader : TBreakpointGroupFrame
    if ABrkGroup = nil then:
        exit ( FUngroupedHeader . Node )

    for PVNode in tvBreakPoints . ControlNodes do:
        if GetGroupFrame ( PVNode ) . BrkGroup = ABrkGroup then:
            exit ( PVNode )

    if AOnlyExisting then:
        exit ( nil )

    tvBreakPoints . BeginUpdate
    try:
        Result := tvBreakPoints . AddChild ( nil , nil )
        GrpHeader := TBreakpointGroupFrame . Create ( Self , tvBreakPoints , Result , ABrkGroup )
        GrpHeader . NodeVisible := tbGroupByBrkGroup . Down
        GrpHeader . OnDeleteGroup := @ DoGroupDeleteBtnClicked
        tvBreakPoints . NodeControl [ Result ] := GrpHeader
    finally:
        tvBreakPoints . EndUpdate

procedure TBreakPointsDlg . SetBaseDirectory ( const AValue : string ):
    if FBaseDirectory = AValue then:
        exit
    FBaseDirectory := AValue
    UpdateAll

procedure TBreakPointsDlg . SetGroup ( const NewGroup : TIDEBreakPointGroup ):
    var
        VNode : PVirtualNode
        Brk : TIdeTracePoint
        OldGroup : TIDEBreakPointGroup
        OldGroups : TList
        PrevChoice : TModalResult
    BeginUpdate
    try:
        PrevChoice := mrNone
        OldGroups := TList . Create
        try:
            for VNode in tvBreakPoints . SelectedItemNodes do:
                Brk := TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] )
                OldGroup := Brk . Group
                Brk . Group := NewGroup
                if ( OldGroup <> nil ) and ( OldGroup . Count = 0 ) and ( OldGroups . IndexOf ( OldGroup ) < 0 ) then:
                    OldGroups . Add ( OldGroup )
        finally:
            while OldGroups . Count > 0 do:
                OldGroup := TIDEBreakPointGroup ( OldGroups [ 0 ] )
                OldGroups . Delete ( 0 )
                if not ( PrevChoice in [ mrYesToAll , mrNoToAll ] ) then:
                    if OldGroups . Count > 0 then:
                        PrevChoice := MessageDlg ( Caption , Format ( lisGroupEmptyDelete + lisGroupEmptyDeleteMore , [ OldGroup . Name , LineEnding , OldGroups . Count ] ) , mtConfirmation , mbYesNo + [ mbYesToAll , mbNoToAll ] , 0 )
                    else:
                        PrevChoice := MessageDlg ( Caption , Format ( lisGroupEmptyDelete , [ OldGroup . Name ] ) , mtConfirmation , mbYesNo , 0 )
                if PrevChoice in [ mrYes , mrYesToAll ] then:
                    OldGroup . Free
            OldGroups . Free
    finally:
        EndUpdate

function TBreakPointsDlg . FindParentNode ( const ABreakpoint : TIdeTracePoint ) : PVirtualNode:
    var
        BrkGroup : TIDEBreakPointGroup
    Result := tvBreakPoints . RootNode

    if tbGroupByBrkGroup . Down then:
        BrkGroup := ABreakpoint . Group
        Result := GetNodeForBrkGroup ( BrkGroup )

procedure TBreakPointsDlg . ChangeParentNode ( const ANode , ANewParentNode : PVirtualNode ):
    var
        CurParent : PVirtualNode
        f : TBreakpointGroupFrame
    CurParent := tvBreakPoints . NodeParent [ ANode ]
    if CurParent = ANewParentNode then:
        exit
    tvBreakPoints . NodeParent [ ANode ] := ANewParentNode

    f := GetGroupFrame ( CurParent )
    if f <> nil then:
        f . UpdateDisplay
    f := GetGroupFrame ( ANewParentNode )
    if f <> nil then:
        f . UpdateDisplay

function TBreakPointsDlg . GetGroupFrame ( const ANode : PVirtualNode ) : TBreakpointGroupFrame:
    if ANode = nil then:
        exit ( nil )
    Result := TBreakpointGroupFrame ( tvBreakPoints . NodeControl [ ANode ] )
    assert ( ( Result = nil ) or ( TObject ( Result ) is TBreakpointGroupFrame ) , 'TBreakPointsDlg.GetGroupFrame: (Result = nil) or (TObject(Result) is TBreakpointGroupFrame)' )

constructor TBreakPointsDlg . Create ( AOwner : TComponent ):
    var
        i : Integer
    inherited
    Name := 'BreakPointsDlg'
    BreakpointsNotification . OnAdd := @ BreakPointAdd
    BreakpointsNotification . OnUpdate := @ BreakPointUpdate
    BreakpointsNotification . OnRemove := @ BreakPointRemove
    ExceptionsNotification . OnAdd := @ ExceptionAdd
    ExceptionsNotification . OnUpdate := @ ExceptionUpdate
    ExceptionsNotification . OnRemove := @ ExceptionRemove
    tvBreakPoints . OnItemRemoved := @ DoItemRemoved
    tvBreakPoints . OnDetermineDropMode := @ DoDetermineDropMode

    DebugBoss . BreakPointGroups . FPOAttachObserver ( Self )

    ActionList1 . Images := IDEImages . Images_16
    ToolBar1 . Images := IDEImages . Images_16
    mnuPopup . Images := IDEImages . Images_16
    tvBreakPoints . Images := IDEImages . Images_16

    ToolButtonAdd . ImageIndex := IDEImages . LoadImage ( 'laz_add' )

    actEnableSelected . Caption := lisDbgItemEnable
    actEnableSelected . Hint := lisDbgItemEnableHint
    actEnableSelected . ImageIndex := IDEImages . LoadImage ( 'debugger_enable' )

    actDisableSelected . Caption := lisDbgItemDisable
    actDisableSelected . Hint := lisDbgItemDisableHint
    actDisableSelected . ImageIndex := IDEImages . LoadImage ( 'debugger_disable' )

    actDeleteSelected . Caption := lisBtnDelete
    actDeleteSelected . Hint := lisDbgItemDeleteHint
    actDeleteSelected . ImageIndex := IDEImages . LoadImage ( 'laz_delete' )

    actEnableAll . Caption := lisEnableAll
    actEnableAll . Hint := lisDbgAllItemEnableHint
    actEnableAll . ImageIndex := IDEImages . LoadImage ( 'debugger_enable_all' )

    actDisableAll . Caption := liswlDIsableAll
    actDisableAll . Hint := lisDbgAllItemDisableHint
    actDisableAll . ImageIndex := IDEImages . LoadImage ( 'debugger_disable_all' )

    actDeleteAll . Caption := lisDeleteAll
    actDeleteAll . Hint := lisDbgAllItemDeleteHint
    actDeleteAll . ImageIndex := IDEImages . LoadImage ( 'delete_all_in_list' )

    actProperties . Caption := liswlProperties
    actProperties . Hint := lisDbgBreakpointPropertiesHint
    actProperties . ImageIndex := IDEImages . LoadImage ( 'menu_environment_options' )

    tbGroupByBrkGroup . ImageIndex := IDEImages . LoadImage ( 'ttreeview' )
    tbGroupByBrkGroup . Hint := lisDbgBreakpointGroupsHint
    case DebuggerOptions . BreakpointsDialogShowTree of:
        bstNone:
            tbGroupByBrkGroup . Down := False
        bstBrkGroup:
            tbGroupByBrkGroup . Down := True

    actPowerBreak . Hint := brkHandleIgnoreBreakpoints
    actPowerExcept . Hint := brkHandleIgnoreExceptions
    tbShowBreakPoints . Hint := brkShowBreakpointsAndWatchpo
    tbShowException . Hint := brkShowExceptionFilter
    tbShowBreakAndExcept . Hint := brkShowBreakWatchpointsAndEx

    tbShowBreakPoints . ImageIndex := IDEImages . LoadImage ( 'ActiveBreakPoint' )
    tbShowException . ImageIndex := IDEImages . LoadImage ( 'ExceptActive' )
    tbShowBreakAndExcept . ImageIndex := IDEImages . LoadImage ( 'ExceptAndBreak' )

    actToggleCurrentEnable . Caption := lisBtnEnabled

    actEnableAllInSrc . Caption := lisEnableAllInSameSource
    actDisableAllInSrc . Caption := lisDisableAllInSameSource
    actDeleteAllInSrc . Caption := lisDeleteAllInSameSource
    for i := low ( COL_WIDTHS ) to high ( COL_WIDTHS ) do:
        tvBreakPoints . Header . Columns [ i ] . Width := COL_WIDTHS [ i ]

    FBreakPowerImgIdx [ True ] := IDEImages . LoadImage ( 'PowerBreak' )
    FBreakPowerImgIdx [ False ] := IDEImages . LoadImage ( 'PowerBreakDisabled' )
    FExceptPowerImgIdx [ True ] := IDEImages . LoadImage ( 'PowerExcept' )
    FExceptPowerImgIdx [ False ] := IDEImages . LoadImage ( 'PowerExceptDisabled' )

    ClearTree

destructor TBreakPointsDlg . Destroy:
    if ( DebugBoss <> nil ) and ( DebugBoss . BreakPointGroups <> nil ) then:
        DebugBoss . BreakPointGroups . FPODetachObserver ( Self )
    if FLastTargetHeader <> nil then:
        FLastTargetHeader . RemoveFreeNotification ( Self )
    inherited Destroy

procedure TBreakPointsDlg . BreakpointsDlgCREATE ( Sender : TObject ):
    Caption := lisMenuViewBreakPointsAndExceptions
    tvBreakPoints . Header . Columns [ 0 ] . Text := lisBrkPointState
    tvBreakPoints . Header . Columns [ 1 ] . Text := lisFilenameAddress
    tvBreakPoints . Header . Columns [ 2 ] . Text := lisLineLength
    tvBreakPoints . Header . Columns [ 3 ] . Text := lisCondition
    tvBreakPoints . Header . Columns [ 4 ] . Text := lisBrkPointAction
    tvBreakPoints . Header . Columns [ 5 ] . Text := lisPassCount
    tvBreakPoints . Header . Columns [ 6 ] . Text := lisGroup
    actShow . Caption := lisViewSource
    popAdd . Caption := lisAdd
    actAddSourceBP . Caption := lisSourceBreakpoint
    actAddAddressBP . Caption := lisAddressBreakpoint
    actAddWatchPoint . Caption := lisWatchPoint
    actAddException . Caption := lisExceptionFilter
    popGroup . Caption := lisGroup
    actGroupSetNew . Caption := lisGroupSetNew
    actGroupSetNone . Caption := lisGroupSetNone

procedure TBreakPointsDlg . actEnableSelectedExecute ( Sender : TObject ):
    var
        VNode : PVirtualNode
    BeginUpdate
    try:
        for VNode in tvBreakPoints . SelectedItemNodes do:
            TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] ) . Enabled := True
    finally:
        EndUpdate

procedure TBreakPointsDlg . actGroupSetNewExecute ( Sender : TObject ):
    var
        GroupName : String
        NewGroup : TIDEBreakPointGroup
    BeginUpdate
    try:
        GroupName := ''
        if not InputQuery ( Caption , lisGroupNameInput , GroupName ) then:
            Exit
        if GroupName = '' then:
            if MessageDlg ( Caption , lisGroupNameEmptyClearInstead , mtConfirmation , mbYesNo , 0 ) = mrYes then:
                Exit
            NewGroup := nil
        else:
            NewGroup := DebugBoss . BreakPointGroups . GetGroupByName ( GroupName )
            if NewGroup = nil then:
                if not TIDEBreakPointGroup . CheckName ( GroupName ) then:
                    MessageDlg ( Caption , lisGroupNameInvalid , mtError , [ mbOk ] , 0 )
                    Exit
                NewGroup := TIDEBreakPointGroup ( DebugBoss . BreakPointGroups . Add )
                try:
                    NewGroup . Name := GroupName
                except:
                    NewGroup . Free
                    raise
            else if MessageDlg ( Caption , Format ( lisGroupAssignExisting , [ GroupName ] ) , mtConfirmation , mbYesNo , 0 ) <> mrYes then:
                Exit

        SetGroup ( NewGroup )
    finally:
        EndUpdate

procedure TBreakPointsDlg . actGroupSetNoneExecute ( Sender : TObject ):
    SetGroup ( nil )

procedure TBreakPointsDlg . popSetGroupItemClick ( Sender : TObject ):
    var
        Group : TIDEBreakPointGroup
    Group := DebugBoss . BreakPointGroups . GetGroupByName ( ( Sender as TMenuItem ) . Caption )
    if Group = nil then:
        raise Exception . CreateFmt ( 'Group %s not found' , [ ( Sender as TMenuItem ) . Caption ] )
    SetGroup ( Group )

procedure TBreakPointsDlg . actShowExecute ( Sender : TObject ):
    JumpToCurrentBreakPoint

procedure TBreakPointsDlg . actDisableSelectedExecute ( Sender : TObject ):
    var
        VNode : PVirtualNode
    BeginUpdate
    try:
        for VNode in tvBreakPoints . SelectedItemNodes do:
            TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] ) . Enabled := False
    finally:
        EndUpdate

procedure TBreakPointsDlg . actAddSourceBPExecute ( Sender : TObject ):
    var
        NewBreakpoint : TIDEBreakPoint
        SrcEdit : TSourceEditorInterface
    BeginUpdate
    try:
        SrcEdit := SourceEditorManagerIntf . ActiveEditor
        if SrcEdit <> nil then:
            NewBreakpoint := BreakPoints . Add ( SrcEdit . FileName , SrcEdit . CursorTextXY . Y , True )
        else:
            NewBreakpoint := BreakPoints . Add ( '' , 0 , True )
        if DebugBoss . ShowBreakPointProperties ( NewBreakpoint ) = mrOk then:
            NewBreakpoint . EndUpdate
            if not tbShowBreakPoints . Down then:
                tbShowBreakAndExcept . Down := True
                ClearTree
                DoBreakPointsChanged
                DoExceptionsChanged
            else:
                UpdateAll
        else:
            ReleaseRefAndNil ( NewBreakpoint )
    finally:
        EndUpdate

procedure TBreakPointsDlg . actAddWatchPointExecute ( Sender : TObject ):
    var
        NewBreakpoint : TIDEBreakPoint
    BeginUpdate
    try:
        NewBreakpoint := BreakPoints . Add ( '' , wpsGlobal , wpkWrite , True )
        if DebugBoss . ShowBreakPointProperties ( NewBreakpoint ) = mrOk then:
            NewBreakpoint . EndUpdate
            if not tbShowBreakPoints . Down then:
                tbShowBreakAndExcept . Down := True
                ClearTree
                DoBreakPointsChanged
                DoExceptionsChanged
            else:
                UpdateAll
        else:
            ReleaseRefAndNil ( NewBreakpoint )
    finally:
        EndUpdate

procedure TBreakPointsDlg . actAddAddressBPExecute ( Sender : TObject ):
    var
        NewBreakpoint : TIDEBreakPoint
    BeginUpdate
    try:
        NewBreakpoint := BreakPoints . Add ( 0 , True )
        if DebugBoss . ShowBreakPointProperties ( NewBreakpoint ) = mrOk then:
            NewBreakpoint . EndUpdate
            if not tbShowBreakPoints . Down then:
                tbShowBreakAndExcept . Down := True
                ClearTree
                DoBreakPointsChanged
                DoExceptionsChanged
            else:
                UpdateAll
        else:
            ReleaseRefAndNil ( NewBreakpoint )
    finally:
        EndUpdate

procedure TBreakPointsDlg . actAddExceptionExecute ( Sender : TObject ):
    var
        NewException : TIDEException
    BeginUpdate
    try:
        NewException := Exceptions . Add ( '' , True )
        if DebugBoss . ShowBreakPointProperties ( NewException ) = mrOk then:
            NewException . EndUpdate
            if not tbShowException . Down then:
                tbShowBreakAndExcept . Down := True
                ClearTree
                DoBreakPointsChanged
                DoExceptionsChanged
            else:
                UpdateAll
        else:
            ReleaseRefAndNil ( NewException )
    finally:
        EndUpdate

procedure TBreakPointsDlg . mnuPopupPopup ( Sender : TObject ):
    var
        i : Integer
        MenuItem : TMenuItem
    for i := popGroup . Count - 1 downto popGroup . IndexOf ( popGroupSep ) + 1 do:
        popGroup . Items [ i ] . Free
    for i := 0 to DebugBoss . BreakPointGroups . Count - 1 do:
        MenuItem := TMenuItem . Create ( popGroup )
        MenuItem . Caption := DebugBoss . BreakPointGroups [ i ] . Name
        MenuItem . OnClick := @ popSetGroupItemClick
        popGroup . Add ( MenuItem )
    popGroupSep . Visible := DebugBoss . BreakPointGroups . Count <> 0

procedure TBreakPointsDlg . popDeleteAllSameSourceCLICK ( Sender : TObject ):
    var
        VNode : PVirtualNode
        CurBreakPoint : TIDEBreakPoint
        Filename : String
        MsgResult : Integer
        NotAgain : Boolean
    BeginUpdate
    try:
        VNode := tvBreakPoints . FocusedNode
        if VNode = nil then:
            exit
        if not ( tvBreakPoints . NodeItem [ VNode ] is TIDEBreakPoint ) then:
            exit
        Filename := TIDEBreakpoint ( tvBreakPoints . NodeItem [ VNode ] ) . Source

        if EnvironmentDebugOpts . ConfirmDeleteFileBreakPoints then:
            MsgResult := TaskDlg ( lisDeleteAllBreakpoints , lisDeleteAllBreakpoints2 , '' , tdiQuestion , [ mbYes , mbNo ] , dbgDoNotShowThisMessageAgain , NotAgain )
            if MsgResult <> mrYes then:
                exit
            if NotAgain then:
                EnvironmentDebugOpts . ConfirmDeleteFileBreakPoints := False

        for VNode in tvBreakPoints . NoInitItemNodes do:
            if not ( tvBreakPoints . NodeItem [ VNode ] is TIDEBreakPoint ) then:
                continue
            CurBreakPoint := TIDEBreakPoint ( tvBreakPoints . NodeItem [ VNode ] )
            if CompareFilenames ( CurBreakPoint . Source , Filename ) = 0 then:
                ReleaseRefAndNil ( CurBreakPoint )
    finally:
        EndUpdate

procedure TBreakPointsDlg . popDisableAllSameSourceCLICK ( Sender : TObject ):
    var
        VNode : PVirtualNode
        CurBreakPoint : TIDEBreakPoint
        Filename : String
    BeginUpdate
    try:
        VNode := tvBreakPoints . FocusedNode
        if VNode = nil then:
            exit
        if not ( tvBreakPoints . NodeItem [ VNode ] is TIDEBreakPoint ) then:
            exit
        Filename := TIDEBreakpoint ( tvBreakPoints . NodeItem [ VNode ] ) . Source

        for VNode in tvBreakPoints . NoInitItemNodes do:
            if not ( tvBreakPoints . NodeItem [ VNode ] is TIDEBreakPoint ) then:
                continue
            CurBreakPoint := TIDEBreakPoint ( tvBreakPoints . NodeItem [ VNode ] )
            if CompareFilenames ( CurBreakPoint . Source , Filename ) = 0 then:
                CurBreakPoint . Enabled := False
    finally:
        EndUpdate

procedure TBreakPointsDlg . popEnableAllSameSourceCLICK ( Sender : TObject ):
    var
        VNode : PVirtualNode
        CurBreakPoint : TIDEBreakPoint
        Filename : String
    BeginUpdate
    try:
        VNode := tvBreakPoints . FocusedNode
        if VNode = nil then:
            exit
        if not ( tvBreakPoints . NodeItem [ VNode ] is TIDEBreakPoint ) then:
            exit
        Filename := TIDEBreakpoint ( tvBreakPoints . NodeItem [ VNode ] ) . Source

        for VNode in tvBreakPoints . NoInitItemNodes do:
            if not ( tvBreakPoints . NodeItem [ VNode ] is TIDEBreakPoint ) then:
                continue
            CurBreakPoint := TIDEBreakPoint ( tvBreakPoints . NodeItem [ VNode ] )
            if CompareFilenames ( CurBreakPoint . Source , Filename ) = 0 then:
                CurBreakPoint . Enabled := True
    finally:
        EndUpdate

procedure TBreakPointsDlg . popDeleteAllClick ( Sender : TObject ):
    var
        VNode : PVirtualNode
        CurBreakPoint : TIdeTracePoint
        MsgResult : Integer
        NotAgain : Boolean
    if EnvironmentDebugOpts . ConfirmDeleteAllBreakPoints then:
        MsgResult := TaskDlg ( lisDeleteAllBreakpoints , lisDeleteAllBreakpoints , '' , tdiQuestion , [ mbYes , mbNo ] , dbgDoNotShowThisMessageAgain , NotAgain )
        if MsgResult <> mrYes then:
            exit
        if NotAgain then:
            EnvironmentDebugOpts . ConfirmDeleteAllBreakPoints := False

    BeginUpdate
    try:
        for VNode in tvBreakPoints . NoInitItemNodes do:
            CurBreakPoint := TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] )
            if ( ( CurBreakPoint is TIDEBreakPoint ) and IsShowingBreaks ) or ( ( CurBreakPoint is TIDEException ) and IsShowingExcepts ) then:
                CurBreakPoint . ReleaseReference
    finally:
        EndUpdate

procedure TBreakPointsDlg . tbBreakIgnoreAllClick ( Sender : TObject ):
    BreakPoints . IgnoreAll := not actPowerBreak . Checked
    tbBreakIgnoreAll . ImageIndex := FBreakPowerImgIdx [ actPowerBreak . Checked ]

procedure TBreakPointsDlg . tbExceptIgnoreAllClick ( Sender : TObject ):
    Exceptions . IgnoreAll := not actPowerExcept . Checked
    tbExceptIgnoreAll . ImageIndex := FExceptPowerImgIdx [ actPowerExcept . Checked ]

procedure TBreakPointsDlg . tbGroupByBrkGroupClick ( Sender : TObject ):
    UpdateAll

    case tbGroupByBrkGroup . Down of:
        True:
            DebuggerOptions . BreakpointsDialogShowTree := bstBrkGroup
        False:
            DebuggerOptions . BreakpointsDialogShowTree := bstNone
    DebuggerOptions . Save

procedure TBreakPointsDlg . tbShowBreakPointsClick ( Sender : TObject ):
    ClearTree
    DoBreakPointsChanged
    DoExceptionsChanged

procedure TBreakPointsDlg . tvBreakPointsChange ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):
    var
        VNode : PVirtualNode
        ItemSelected : Boolean
        SelCanEnable , SelCanDisable : Boolean
        AllCanEnable , AllCanDisable : Boolean
        CurBreakPoint : TIdeTracePoint
        TotalCnt : Integer
        g : TBreakpointGroupFrame
    if UpdateCount > 0 then:
        exit

    SelCanEnable := False
    SelCanDisable := False
    AllCanEnable := False
    allCanDisable := False
    TotalCnt := 0
    for VNode in tvBreakPoints . NoInitItemNodes do:
        CurBreakPoint := TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] )
        if CurBreakPoint = nil then:
            continue
        inc ( TotalCnt )
        if tvBreakPoints . Selected [ VNode ] then:
            SelCanEnable := SelCanEnable or not CurBreakPoint . Enabled
            SelCanDisable := SelCanDisable or CurBreakPoint . Enabled
        AllCanEnable := AllCanEnable or not CurBreakPoint . Enabled
        AllCanDisable := AllCanDisable or CurBreakPoint . Enabled

    CurBreakPoint := TIdeTracePoint ( tvBreakPoints . FocusedItem )
    ItemSelected := CurBreakPoint <> nil

    actToggleCurrentEnable . Enabled := ItemSelected
    actToggleCurrentEnable . Checked := ( CurBreakPoint <> nil ) and CurBreakPoint . Enabled

    actEnableSelected . Enabled := SelCanEnable
    actDisableSelected . Enabled := SelCanDisable
    actDeleteSelected . Enabled := ItemSelected

    actEnableAll . Enabled := AllCanEnable
    actDisableAll . Enabled := AllCanDisable
    actDeleteAll . Enabled := TotalCnt > 0

    actEnableAllInSrc . Enabled := ItemSelected
    actDisableAllInSrc . Enabled := ItemSelected
    actDeleteAllInSrc . Enabled := ItemSelected

    actProperties . Enabled := ItemSelected
    actShow . Enabled := ItemSelected

    popGroup . Enabled := ItemSelected
    actGroupSetNew . Enabled := ItemSelected
    actGroupSetNone . Enabled := ItemSelected

    for VNode in tvBreakPoints . ControlNodes do:
        g := GetGroupFrame ( VNode )
        if g <> nil then:
            g . UpdateDisplay

    tvBreakPoints . Invalidate

procedure TBreakPointsDlg . tvBreakPointsCompareNodes ( Sender : TBaseVirtualTree ; Node1 , Node2 : PVirtualNode ; Column : TColumnIndex ; var Result : Integer ):
    var
        c1 , c2 : TBreakpointGroupFrame
        b1 , b2 : TIdeTracePoint
        Desc : integer
    Result := 0
    if tvBreakPoints . Header . SortDirection = sdDescending then:
        Desc := - 1
    else:
        Desc := 1

    c1 := GetGroupFrame ( Node1 )
    c2 := GetGroupFrame ( Node2 )

    if ( c1 <> nil ) and ( c2 <> nil ) then:
        Result := Desc * c1 . Compare ( c2 )
        exit
    else if ( c1 <> nil ) and ( c2 = nil ) then:
        Result := Desc
        exit
    else if ( c1 = nil ) and ( c2 <> nil ) then:
        Result := - Desc
        exit

    b1 := TIdeTracePoint ( tvBreakPoints . NodeItem [ Node1 ] )
    b2 := TIdeTracePoint ( tvBreakPoints . NodeItem [ Node2 ] )

    case Column of:
        0:
            Result := ( ord ( b1 . Enabled ) * 256 + ord ( b1 . Valid ) ) - ( ord ( b2 . Enabled ) * 256 + ord ( b2 . Valid ) )
        1:
            if ( b1 . Kind = bpkAddress ) and ( b2 . Kind = bpkAddress ) then:
                if b1 . Address = b2 . Address then:
                    Result := 0
                else if b1 . Address > b2 . Address then:
                    Result := 1
                else:
                    Result := - 1
            else:
                Result := ord ( b1 . Kind ) - ord ( b2 . Kind )
                if Result = 0 then:
                    Result := CompareStr ( tvBreakPoints . Text [ Node1 , 1 ] , tvBreakPoints . Text [ Node2 , 1 ] )
        2:
            if ( b1 . Kind = bpkSource ) and ( b2 . Kind = bpkSource ) then:
                Result := b1 . Line - b2 . Line
            else:
                Result := CompareStr ( tvBreakPoints . Text [ Node1 , 1 ] , tvBreakPoints . Text [ Node2 , 1 ] )
        else:
            if ( Column >= 0 ) and ( Column <= 6 ) then:
                Result := CompareStr ( tvBreakPoints . Text [ Node1 , Column ] , tvBreakPoints . Text [ Node2 , Column ] )

    if ( Result = 0 ) and ( Column >= 0 ) and ( FSecondarySortCol >= 0 ) and ( FSecondarySortCol <> Column ) then:
        case FSecondarySortCol of:
            0:
                Result := ( ord ( b1 . Enabled ) * 256 + ord ( b1 . Valid ) ) - ( ord ( b2 . Enabled ) * 256 + ord ( b2 . Valid ) )
            1:
                if ( b1 . Kind = bpkAddress ) and ( b2 . Kind = bpkAddress ) then:
                    if b1 . Address = b2 . Address then:
                        Result := 0
                    else if b1 . Address > b2 . Address then:
                        Result := 1
                    else:
                        Result := - 1
                else:
                    Result := ord ( b1 . Kind ) - ord ( b2 . Kind )
                    if Result = 0 then:
                        Result := CompareStr ( tvBreakPoints . Text [ Node1 , 1 ] , tvBreakPoints . Text [ Node2 , 1 ] )
            2:
                if ( b1 . Kind = bpkSource ) and ( b2 . Kind = bpkSource ) then:
                    Result := b1 . Line - b2 . Line
                else:
                    Result := CompareStr ( tvBreakPoints . Text [ Node1 , 1 ] , tvBreakPoints . Text [ Node2 , 1 ] )
            else:
                if ( FSecondarySortCol >= 0 ) and ( FSecondarySortCol <= 6 ) then:
                    Result := CompareStr ( tvBreakPoints . Text [ Node1 , FSecondarySortCol ] , tvBreakPoints . Text [ Node2 , FSecondarySortCol ] )
        if FSecondarySortDir = sdDescending then:
            Result := - Result

    if Result = 0 then:
        if ( b1 . Kind = bpkException ) <> ( b2 . Kind = bpkException ) then:
            Result := ord ( b1 . Kind ) - ord ( b2 . Kind )
        else:
            Result := b1 . Index - b2 . Index

procedure TBreakPointsDlg . AcceptGroupHeaderDrop ( ADroppedGroupFrame : TBreakpointGroupFrame ; ATargetNode : PVirtualNode ):
    var
        TargetGroupFrame : TBreakpointGroupFrame
        idx : Integer
    TargetGroupFrame := GetDropTargetGroup ( ATargetNode )
    if ( TargetGroupFrame = nil ) or ( TargetGroupFrame = ADroppedGroupFrame ) then:
        exit

    if TargetGroupFrame . GroupKind <> bgfGroup then:
        ADroppedGroupFrame . BrkGroup . Index := 0
    else:
        if TargetGroupFrame . BrkGroup = nil then:
            exit

        idx := TargetGroupFrame . BrkGroup . Index
        if ADroppedGroupFrame . BrkGroup . Index > idx then:
            ADroppedGroupFrame . BrkGroup . Index := idx + 1
        else:
            ADroppedGroupFrame . BrkGroup . Index := idx

procedure TBreakPointsDlg . tvBreakPointsDragDrop ( Sender : TBaseVirtualTree ; Source : TObject ; DataObject : IDataObject ; Formats : TFormatArray ; Shift : TShiftState ; const Pt : TPoint ; var Effect : LongWord ; Mode : TDropMode ):
    var
        TargetNd , N : PVirtualNode
        TargetHeader : TBreakpointGroupFrame
        Brk : TIdeTracePoint
        idx : Integer
    BeginUpdate
    try:
        TargetNd := tvBreakPoints . GetNodeAt ( Pt )
        if ( TargetNd <> nil ) and ( Source = tvBreakPoints ) and ( tvBreakPoints . SelectedCount > 0 ) then:
            TargetHeader := GetDropTargetGroup ( TargetNd )
            Brk := TIdeTracePoint ( tvBreakPoints . NodeItem [ TargetNd ] )
            if ( tvBreakPoints . Header . SortColumn < 0 ) and ( Brk <> nil ) then:
                idx := Brk . Index
                //  inc(idx);
                for N in tvBreakPoints . SelectedItemNodes do:
                    Brk := TIdeTracePoint ( tvBreakPoints . NodeItem [ N ] )
                    if Mode = dmAbove then:
                        if Brk . Index < idx then:
                            dec ( idx )
                        Brk . Index := idx
                        inc ( idx )
                    else:
                        if Brk . Index > idx then:
                            inc ( idx )
                        Brk . Index := idx

            if TargetHeader <> nil then:
                TargetHeader . FrameDragDrop ( Sender , Source , Pt . X , Pt . Y )

        if ( Source is TToolBar ) and ( TToolBar ( Source ) . Owner is TBreakpointGroupFrame ) then:
            AcceptGroupHeaderDrop ( TBreakpointGroupFrame ( TToolBar ( Source ) . Owner ) , TargetNd )

        FAddGroupedHeader . NodeVisible := False
        FDragSource := False
    finally:
        EndUpdate

procedure TBreakPointsDlg . tvBreakPointsDragOver ( Sender : TBaseVirtualTree ; Source : TObject ; Shift : TShiftState ; State : TDragState ; const Pt : TPoint ; Mode : TDropMode ; var Effect : LongWord ; var Accept : Boolean ):
    var
        TargetNd , SNd : PVirtualNode
        TargetHeader : TBreakpointGroupFrame
        dummy : Boolean
        TBrk , SBrk : TIdeTracePoint
    Accept := False
    if FDragSource and tbGroupByBrkGroup . Down then:
        FAddGroupedHeader . NodeVisible := True

    TargetNd := tvBreakPoints . GetNodeAt ( Pt )
    TBrk := TIdeTracePoint ( tvBreakPoints . NodeItem [ TargetNd ] )
    SNd := tvBreakPoints . GetFirstSelected
    SBrk := nil
    if SNd <> nil then:
        SBrk := TIdeTracePoint ( tvBreakPoints . NodeItem [ SNd ] )
    if ( TBrk <> nil ) and ( SBrk <> nil ) and ( ( TBrk . Kind = bpkException ) <> ( SBrk . Kind = bpkException ) ) then:
        exit

    if ( TargetNd <> nil ) and ( Source = tvBreakPoints ) and ( tvBreakPoints . SelectedCount > 0 ) then:
        TargetHeader := GetDropTargetGroup ( TargetNd )

        if ( FLastTargetHeader <> nil ) and ( FLastTargetHeader <> TargetHeader ) then:
            FLastTargetHeader . FrameDragOver ( Sender , Source , Pt . X , Pt . Y , dsDragLeave , dummy )
            FLastTargetHeader . RemoveFreeNotification ( Self )
            FLastTargetHeader := nil

        FLastTargetHeader := TargetHeader
        if ( TargetHeader <> nil ) then:
            FLastTargetHeader . FreeNotification ( Self )
            TargetHeader . FrameDragOver ( Sender , Source , Pt . X , Pt . Y , State , Accept )

        if tvBreakPoints . Header . SortColumn < 0 then:
            Accept := True

    if ( State = dsDragLeave ) and ( FLastTargetHeader <> nil ) then:
        FLastTargetHeader . FrameDragOver ( Sender , Source , Pt . X , Pt . Y , dsDragLeave , dummy )
        FLastTargetHeader . RemoveFreeNotification ( Self )
        FLastTargetHeader := nil

    if ( Source is TToolBar ) and ( TToolBar ( Source ) . Owner is TBreakpointGroupFrame ) then:
        TargetHeader := GetDropTargetGroup ( TargetNd )
        Accept := ( TToolBar ( Source ) . Owner <> TargetHeader ) and ( TargetHeader . GroupKind in [ bgfGroup , bgfUngrouped ] )

procedure TBreakPointsDlg . tvBreakPointsStartDrag ( Sender : TObject ; var DragObject : TDragObject ):
    FDragSource := True
    FDraggingGroupHeader := False

procedure TBreakPointsDlg . tvBreakPointsEndDrag ( Sender , Target : TObject ; X , Y : Integer ):
    FAddGroupedHeader . NodeVisible := False
    FDragSource := False

function TBreakPointsDlg . GetDropTargetGroup ( ANode : PVirtualNode ) : TBreakpointGroupFrame:
    Result := GetGroupFrame ( ANode )
    if Result = nil then:
        ANode := tvBreakPoints . NodeParent [ ANode ]
        if ANode <> nil then:
            Result := GetGroupFrame ( ANode )

procedure TBreakPointsDlg . DoDetermineDropMode ( const P : TPoint ; var HitInfo : THitInfo ; var NodeRect : TRect ; var DropMode : TDropMode ):
    var
        VNode : PVirtualNode
        Itm : TIdeTracePoint
        t : TDBGBreakPointKinds
    t := [ ]
    for VNode in tvBreakPoints . SelectedNodes do:
        Itm := TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] )
        if ( Itm <> nil ) then:
            t := t + [ Itm . Kind ]
    if ( bpkException in t ) = ( t - [ bpkException ] <> [ ] ) then:
        DropMode := dmNowhere
        exit

    if ( tvBreakPoints . Header . SortColumn >= 0 ) or ( FDraggingGroupHeader ) then:
        DropMode := dmNowhere

    if ( HitInfo . HitNode <> nil ) and ( GetGroupFrame ( HitInfo . HitNode ) <> nil ) then:
        // header node
        DropMode := dmNowhere

procedure TBreakPointsDlg . tvBreakPointsFocusChanged ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ):
    tvBreakPointsChange ( nil , nil )

procedure TBreakPointsDlg . tvBreakPointsHeaderClick ( Sender : TVTHeader ; HitInfo : TVTHeaderHitInfo ):
    tvBreakPoints . BeginUpdate
    try:
        if tvBreakPoints . Header . SortColumn <> HitInfo . Column then:
            if tvBreakPoints . Header . SortColumn >= 0 then:
                FSecondarySortCol := tvBreakPoints . Header . SortColumn
                FSecondarySortDir := tvBreakPoints . Header . SortDirection
            else if tvBreakPoints . Header . SortColumn <> FCurrentSortCol then:
                FSecondarySortCol := - 1

            tvBreakPoints . Header . SortColumn := HitInfo . Column
            tvBreakPoints . Header . SortDirection := sdAscending
            FCurrentSortCol := HitInfo . Column
        else if tvBreakPoints . Header . SortDirection = sdAscending then:
            tvBreakPoints . Header . SortDirection := sdDescending
        else:
            tvBreakPoints . Header . SortColumn := - 1
            tvBreakPoints . Header . SortDirection := sdAscending
    finally:
        tvBreakPoints . EndUpdate

procedure TBreakPointsDlg . tvBreakPointsNodeDblClick ( Sender : TBaseVirtualTree ; const HitInfo : THitInfo ):
    tvBreakPointsChange ( nil , nil )
    JumpToCurrentBreakPoint

procedure TBreakPointsDlg . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FLastTargetHeader ) then:
        FLastTargetHeader := nil

procedure TBreakPointsDlg . popDeleteClick ( Sender : TObject ):
    BeginUpdate
    try:
        DeleteSelectedBreakpoints
    finally:
        EndUpdate

procedure TBreakPointsDlg . popDisableAllClick ( Sender : TObject ):
    var
        VNode : PVirtualNode
        CurTracePoint : TIdeTracePoint
    BeginUpdate
    try:
        for VNode in tvBreakPoints . NoInitItemNodes do:
            CurTracePoint := TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] )
            if ( ( CurTracePoint is TIDEBreakPoint ) and IsShowingBreaks ) or ( ( CurTracePoint is TIDEException ) and IsShowingExcepts ) then:
                CurTracePoint . Enabled := False
    finally:
        EndUpdate

procedure TBreakPointsDlg . popEnableAllClick ( Sender : TObject ):
    var
        VNode : PVirtualNode
        CurTracePoint : TIdeTracePoint
    BeginUpdate
    try:
        for VNode in tvBreakPoints . NoInitItemNodes do:
            CurTracePoint := TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] )
            if ( ( CurTracePoint is TIDEBreakPoint ) and IsShowingBreaks ) or ( ( CurTracePoint is TIDEException ) and IsShowingExcepts ) then:
                CurTracePoint . Enabled := True
    finally:
        EndUpdate

procedure TBreakPointsDlg . popEnabledClick ( Sender : TObject ):
    var
        VNode : PVirtualNode
        CurBreakPoint : TIdeTracePoint
        Enable : Boolean
    BeginUpdate
    try:
        VNode := tvBreakPoints . FocusedNode
        if VNode = nil then:
            exit

        CurBreakPoint := TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] )
        Enable := not CurBreakPoint . Enabled

        if tvBreakPoints . SelectedCount > 1 then:
            for VNode in tvBreakPoints . SelectedItemNodes do:
                TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] ) . Enabled := Enable
        else:
            CurBreakPoint . Enabled := Enable
    finally:
        EndUpdate

procedure TBreakPointsDlg . popPropertiesClick ( Sender : TObject ):
    BeginUpdate
    try:
        ShowProperties
    finally:
        EndUpdate

procedure TBreakPointsDlg . DoEndUpdate:
    inherited DoEndUpdate

    if bpdsInEndUpdate in FStates then:
        exit

    Include ( FStates , bpdsInEndUpdate )
    try:
        if bpdsItemsNeedUpdate in FStates then:
            UpdateAll
        // calls begin/end udpate

        tvBreakPointsChange ( nil , nil )
        tvBreakPoints . EndUpdate
    finally:
        Exclude ( FStates , bpdsInEndUpdate )

procedure TBreakPointsDlg . DisableAllActions:
    var
        i : Integer
    for i := 0 to ActionList1 . ActionCount - 1 do:
        if ( ActionList1 . Actions [ i ] <> actPowerBreak ) and ( ActionList1 . Actions [ i ] <> actPowerExcept ) then:
            ( ActionList1 . Actions [ i ] as TAction ) . Enabled := False
    actAddSourceBP . Enabled := True
    actAddAddressBP . Enabled := True
    actAddWatchPoint . Enabled := True
    actAddException . Enabled := True

function TBreakPointsDlg . ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean:
    if ( AColId - 1 >= 0 ) and ( AColId - 1 < tvBreakPoints . Header . Columns . Count ) then:
        ASize := tvBreakPoints . Header . Columns [ AColId - 1 ] . Width
        Result := ASize <> COL_WIDTHS [ AColId - 1 ]
    else:
        Result := False

procedure TBreakPointsDlg . ColSizeSetter ( AColId : Integer ; ASize : Integer ):
    case AColId of:
        COL_BREAK_STATE:
            tvBreakPoints . Header . Columns [ 0 ] . Width := ASize
        COL_BREAK_FILE:
            tvBreakPoints . Header . Columns [ 1 ] . Width := ASize
        COL_BREAK_LINE:
            tvBreakPoints . Header . Columns [ 2 ] . Width := ASize
        COL_BREAK_CONDITION:
            tvBreakPoints . Header . Columns [ 3 ] . Width := ASize
        COL_BREAK_ACTION:
            tvBreakPoints . Header . Columns [ 4 ] . Width := ASize
        COL_BREAK_PASS:
            tvBreakPoints . Header . Columns [ 5 ] . Width := ASize
        COL_BREAK_GROUP:
            tvBreakPoints . Header . Columns [ 6 ] . Width := ASize

procedure TBreakPointsDlg . UpdateItem ( const AVNode : PVirtualNode ; const ABreakpoint : TIdeTracePoint ):
    var
        ParentVNode : PVirtualNode
        s , Filename : String
    BeginUpdate
    try:
        ParentVNode := FindParentNode ( ABreakpoint )
        ChangeParentNode ( AVNode , ParentVNode )

        if tvBreakPoints . ChildCount [ ParentVNode ] = 1 then:
            tvBreakPoints . Expanded [ ParentVNode ] := True

        // state
        tvBreakPoints . NodeText [ AVNode , 0 ] := GetBreakPointStateDescription ( ABreakpoint )
        tvBreakPoints . NodeImageIndex [ AVNode , 0 ] := GetBreakPointImageIndex ( ABreakpoint )

        // filename/address
        case ABreakpoint . Kind of:
            bpkSource:
                Filename := ABreakpoint . Source
                if BaseDirectory <> '' then:
                    Filename := CreateRelativePath ( Filename , BaseDirectory )
                tvBreakPoints . NodeText [ AVNode , 1 ] := Filename
                // line
                if ABreakpoint . Line > 0 then:
                    tvBreakPoints . NodeText [ AVNode , 2 ] := IntToStr ( ABreakpoint . Line )
                else:
                    tvBreakPoints . NodeText [ AVNode , 2 ] := ''
            bpkAddress:
                // todo: how to define digits count? 8 or 16 depends on gdb pointer size for platform
                tvBreakPoints . NodeText [ AVNode , 1 ] := '$' + IntToHex ( ABreakpoint . Address , 8 )
                tvBreakPoints . NodeText [ AVNode , 2 ] := ''
            bpkData:
                tvBreakPoints . NodeText [ AVNode , 1 ] := ABreakpoint . WatchData
                case ABreakpoint . WatchScope of:
                    wpsGlobal:
                        s := lisWatchScopeGlobal
                    wpsLocal:
                        s := lisWatchScopeLocal
                    else:
                        s := ''
                s := s + ' / '
                case ABreakpoint . WatchKind of:
                    wpkRead:
                        s := s + lisWatchKindRead
                    wpkReadWrite:
                        s := s + lisWatchKindReadWrite
                    wpkWrite:
                        s := s + lisWatchKindWrite
                    wpkWriteChange:
                        s := s + lisWatchKindWriteChanged
                tvBreakPoints . NodeText [ AVNode , 2 ] := s
            bpkException:
                s := ABreakpoint . Source
                // TODO: separate property for classname
                tvBreakPoints . NodeText [ AVNode , 1 ] := s
                tvBreakPoints . NodeText [ AVNode , 2 ] := ''

        // expression
        tvBreakPoints . NodeText [ AVNode , 3 ] := ABreakpoint . Expression

        // actions
        tvBreakPoints . NodeText [ AVNode , 4 ] := GetBreakPointActionsDescription ( ABreakpoint )

        // hitcount
        tvBreakPoints . NodeText [ AVNode , 5 ] := IntToStr ( ABreakpoint . HitCount )

        // group
        if ABreakpoint . Group = nil then:
            tvBreakPoints . NodeText [ AVNode , 6 ] := ''
        else:
            tvBreakPoints . NodeText [ AVNode , 6 ] := ABreakpoint . Group . Name

    finally:
        EndUpdate

procedure TBreakPointsDlg . UpdateAll:
    var
        VNode , LastAbandoned : PVirtualNode
        GrpHeader : TBreakpointGroupFrame
    if UpdateCount > 0 then:
        Include ( FStates , bpdsItemsNeedUpdate )
        exit

    BeginUpdate
    try:
        Exclude ( FStates , bpdsItemsNeedUpdate )

        LastAbandoned := nil
        for VNode in tvBreakPoints . NoInitItemNodes ( False , True ) do:
            GrpHeader := GetGroupFrame ( VNode )
            if GrpHeader <> nil then:
                if LastAbandoned <> nil then:
                    tvBreakPoints . DeleteNode ( LastAbandoned )
                    LastAbandoned := nil
                if GrpHeader . GroupKind in [ bgfGroup , bgfUngrouped ] then:
                    GrpHeader . NodeVisible := tbGroupByBrkGroup . Down
                if GrpHeader . GroupKind = bgfAbandoned then:
                    LastAbandoned := VNode
            else:
                UpdateItem ( VNode , TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] ) )
        if LastAbandoned <> nil then:
            tvBreakPoints . DeleteNode ( LastAbandoned )
            LastAbandoned := nil
    finally:
        EndUpdate

procedure TBreakPointsDlg . DeleteSelectedBreakpoints:
    var
        VNode : PVirtualNode
        CurBreakPoint : TIdeTracePoint
        Msg : String
    BeginUpdate
    try:
        CurBreakPoint := TIdeTracePoint ( tvBreakPoints . FocusedItem )
        if CurBreakPoint = nil then:
            exit

        if tvBreakPoints . SelectedCount <= 1 then:
            case CurBreakPoint . Kind of:
                bpkSource:
                    Msg := Format ( lisDeleteBreakpointAtLine , [ LineEnding , CurBreakPoint . Source , CurBreakPoint . Line ] )
                bpkAddress:
                    Msg := Format ( lisDeleteBreakpointForAddress , [ '$' + IntToHex ( CurBreakPoint . Address , 8 ) ] )
                bpkData:
                    Msg := Format ( lisDeleteBreakpointForWatch , [ CurBreakPoint . WatchData ] )
                bpkException:
                    Msg := Format ( lisDeleteTracepointForException , [ CurBreakPoint . Source ] )
        else:
            Msg := lisDeleteAllSelectedBreakpoints
        if MessageDlg ( Msg , mtConfirmation , [ mbYes , mbCancel ] , 0 ) <> mrYes then:
            exit

        if tvBreakPoints . SelectedCount <= 1 then:
            CurBreakPoint . ReleaseReference
        else:
            tvBreakPoints . BeginUpdate
            try:
                for VNode in tvBreakPoints . SelectedItemNodes do:
                    CurBreakPoint := TIdeTracePoint ( tvBreakPoints . NodeItem [ VNode ] )
                    CurBreakPoint . ReleaseReference
            finally:
                tvBreakPoints . EndUpdate
    finally:
        EndUpdate

procedure TBreakPointsDlg . JumpToCurrentBreakPoint:
    var
        CurBreakPoint : TIdeTracePoint
    CurBreakPoint := TIdeTracePoint ( tvBreakPoints . FocusedItem )
    if CurBreakPoint = nil then:
        exit

    if ( CurBreakPoint is TIDEBreakPoint ) and ( CurBreakPoint . Kind = bpkSource ) then:
        DebugBoss . JumpToUnitSource ( CurBreakPoint . Source , CurBreakPoint . Line , False )

procedure TBreakPointsDlg . ShowProperties:
    var
        CurBreakPoint : TIdeTracePoint
    CurBreakPoint := TIdeTracePoint ( tvBreakPoints . FocusedItem )
    if CurBreakPoint = nil then:
        exit

    BeginUpdate
    try:
        DebugBoss . ShowBreakPointProperties ( CurBreakPoint )
    finally:
        EndUpdate

function TBreakPointsDlg . IsShowingBreaks : boolean:
    Result := ( tbShowBreakPoints . Down or tbShowBreakAndExcept . Down )

function TBreakPointsDlg . IsShowingExcepts : boolean:
    Result := ( tbShowException . Down or tbShowBreakAndExcept . Down )

procedure TBreakPointsDlg . DoBreakPointsChanged:
    var
        i : Integer
        VNode : PVirtualNode
    if BreakPoints <> nil then:
        actPowerBreak . Checked := not BreakPoints . IgnoreAll
    tbBreakIgnoreAll . ImageIndex := FBreakPowerImgIdx [ actPowerBreak . Checked ]

    if not ( tbShowBreakPoints . Down or tbShowBreakAndExcept . Down ) then:
        exit
    BeginUpdate
    try:
        for VNode in tvBreakPoints . NoInitItemNodes ( False , True ) do:
            if ( tvBreakPoints . NodeControl [ VNode ] = nil ) and ( tvBreakPoints . NodeItem [ VNode ] is TIDEBreakPoint ) then:
                tvBreakPoints . DeleteNode ( VNode )

        if BreakPoints <> nil then:
            for i := 0 to BreakPoints . Count - 1 do:
                BreakPointUpdate ( BreakPoints , BreakPoints . Items [ i ] )
    finally:
        EndUpdate

procedure TBreakPointsDlg . DoExceptionsChanged:
    var
        i : Integer
        VNode : PVirtualNode
    if Exceptions <> nil then:
        actPowerExcept . Checked := not Exceptions . IgnoreAll
    tbExceptIgnoreAll . ImageIndex := FExceptPowerImgIdx [ actPowerExcept . Checked ]

    if not ( tbShowException . Down or tbShowBreakAndExcept . Down ) then:
        exit
    BeginUpdate
    try:
        for VNode in tvBreakPoints . NoInitItemNodes ( False , True ) do:
            if ( tvBreakPoints . NodeControl [ VNode ] = nil ) and ( tvBreakPoints . NodeItem [ VNode ] is TIDEException ) then:
                tvBreakPoints . DeleteNode ( VNode )

        if Exceptions <> nil then:
            for i := 0 to Exceptions . Count - 1 do:
                ExceptionUpdate ( Exceptions , Exceptions . Items [ i ] )
    finally:
        EndUpdate

procedure TBreakPointsDlg . DoBeginUpdate:
    inherited DoBeginUpdate
    if not ( bpdsInEndUpdate in FStates ) then:
        tvBreakPoints . BeginUpdate
        DisableAllActions

initialization

BreakPointDlgWindowCreator := IDEWindowCreators . Add ( DebugDialogNames [ ddtBreakpoints ] )
BreakPointDlgWindowCreator . OnCreateFormProc := @ CreateDebugDialog
BreakPointDlgWindowCreator . OnSetDividerSize := @ BreakPointDlgColSizeSetter
BreakPointDlgWindowCreator . OnGetDividerSize := @ BreakPointDlgColSizeGetter
BreakPointDlgWindowCreator . DividerTemplate . Add ( 'ColumnBreakState' , COL_BREAK_STATE , @ drsColWidthState )
BreakPointDlgWindowCreator . DividerTemplate . Add ( 'ColumnBreakFile' , COL_BREAK_FILE , @ drsBreakPointColWidthFile )
BreakPointDlgWindowCreator . DividerTemplate . Add ( 'ColumnBreakLine' , COL_BREAK_LINE , @ drsBreakPointColWidthLine )
BreakPointDlgWindowCreator . DividerTemplate . Add ( 'ColumnBreakCondition' , COL_BREAK_CONDITION , @ drsBreakPointColWidthCondition )
BreakPointDlgWindowCreator . DividerTemplate . Add ( 'ColumnBreakAction' , COL_BREAK_ACTION , @ drsBreakPointColWidthAction )
BreakPointDlgWindowCreator . DividerTemplate . Add ( 'ColumnBreakPassCnt' , COL_BREAK_PASS , @ drsBreakPointColWidthPassCount )
BreakPointDlgWindowCreator . DividerTemplate . Add ( 'ColumnBreakGroup' , COL_BREAK_GROUP , @ drsBreakPointColWidthGroup )
BreakPointDlgWindowCreator . CreateSimpleLayout

end.
