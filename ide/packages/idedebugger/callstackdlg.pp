{ $Id$ }
{               ----------------------------------------------  
                 callstackdlg.pp  -  Overview of the callstack 
                ---------------------------------------------- 
 
 @created(Sun Apr 28th WET 2002)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.net>)                       

 This unit contains the Call Stack debugger dialog.
 
 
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
unit CallStackDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IdeConfig
//EnvironmentOpts,
// DebuggerIntf
// LazDebuggerIntf
// IdeDebugger
uses SysUtils , Classes , Math , Controls , Forms , ComCtrls , Menus , ClipBrd , ExtCtrls , StdCtrls , ActnList , LazLoggerBase , IDEWindowIntf , IDEImagesIntf , IDECommands , DbgIntfDebuggerBase , LazDebuggerIntf , LazDebuggerIntfBaseTypes , Debugger , DebuggerDlg , IdeDebuggerStringConstants , EnvDebuggerOptions

type

    { TCallStackDlg }

    TCallStackDlg = class ( TDebuggerDlg ):
        aclActions : TActionList
        actCopyAll : TAction
        actCopyLine : TAction
        actViewDown : TAction
        actViewUp : TAction
        actShowDisass : TAction
        actToggleBreakPoint : TAction
        actViewBottom : TAction
        actViewTop : TAction
        actViewLimit : TAction
        actViewGoto : TAction
        actViewMore : TAction
        actSetCurrent : TAction
        actShow : TAction
        popCopyLine : TMenuItem
        popShowDisass : TMenuItem
        popToggle : TMenuItem
        Separator1 : TMenuItem
        ToolButtonUp : TToolButton
        ToolButtonDown : TToolButton
        ToolButtonPower : TToolButton
        ToolButton2 : TToolButton
        ToolButtonTop : TToolButton
        ToolButtonBottom : TToolButton
        ToolButtonCopyAll : TToolButton
        ToolButton8 : TToolButton
        ToolButton9 : TToolButton
        txtGoto : TEdit
        lvCallStack : TListView
        Panel1 : TPanel
        popLimit50 : TMenuItem
        popLimit25 : TMenuItem
        popLimit10 : TMenuItem
        popCopyAll : TMenuItem
        N1 : TMenuItem
        popSetAsCurrent : TMenuItem
        popShow : TMenuItem
        mnuPopup : TPopupMenu
        mnuLimit : TPopupMenu
        ToolBar1 : TToolBar
        ToolButtonShow : TToolButton
        ToolButtonCurrent : TToolButton
        ToolButton4 : TToolButton
        ToolButtonMore : TToolButton
        ToolButtonMax : TToolButton
        ToolButtonGoto : TToolButton
        procedure actShowDisassExecute ( Sender : TObject )
        procedure actToggleBreakPointExecute ( Sender : TObject )
        procedure actViewBottomExecute ( Sender : TObject )
        procedure actViewDownExecute ( Sender : TObject )
        procedure actViewGotoExecute ( Sender : TObject )
        procedure actViewMoreExecute ( Sender : TObject )
        procedure actViewLimitExecute ( Sender : TObject )
        procedure actViewTopExecute ( Sender : TObject )
        procedure actViewUpExecute ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure lvCallStackClick ( Sender : TObject )
        procedure lvCallStackMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure popCountClick ( Sender : TObject )
        procedure ToolButtonPowerClick ( Sender : TObject )
        procedure txtGotoKeyPress ( Sender : TObject ; var Key : char )
        procedure lvCallStackDBLCLICK ( Sender : TObject )
        procedure actCopyAllClick ( Sender : TObject )
        procedure actCopyLineClick ( Sender : TObject )
        procedure actSetAsCurrentClick ( Sender : TObject )
        procedure actShowClick ( Sender : TObject )
        private
        FViewCount : Integer
        FViewLimit : Integer
        FViewStart , FWantedViewStart : Integer
        FPowerImgIdx , FPowerImgIdxGrey : Integer
        FInUpdateView : Boolean
        FUpdateFlags : set of ( ufNeedUpdating )
        function GetImageIndex ( Entry : TIdeCallStackEntry ) : Integer
        procedure SetViewLimit ( const AValue : Integer )
        procedure SetViewStart ( AStart : Integer )
        procedure SetViewMax
        procedure GotoIndex ( AIndex : Integer )
        function GetCurrentEntry : TIdeCallStackEntry
        function GetFunction ( const Entry : TIdeCallStackEntry ) : string
        procedure UpdateView
        procedure JumpToSource
        procedure CopyToClipBoard
        procedure LineToClipBoard
        procedure ToggleBreakpoint ( Item : TListItem )
        protected
        procedure DoBeginUpdate; override;
        procedure DoEndUpdate; override;
        procedure DisableAllActions
        procedure EnableAllActions
        function GetSelectedSnapshot : TSnapshot
        function GetSelectedThreads ( Snap : TSnapshot ) : TIdeThreads
        function GetSelectedCallstack : TIdeCallStack
        procedure DoBreakPointsChanged; override;
        procedure BreakPointChanged ( const ASender : TIDEBreakPoints ; const {%H-} ABreakpoint : TIDEBreakPoint )
        procedure DoDebuggerState ( ADebugger : TDebuggerIntf ; AnOldState : TDBGState )
        procedure CallStackChanged ( Sender : TObject )
        procedure CallStackCtxChanged ( Sender : TObject )
        procedure CallStackCurrent ( Sender : TObject )
        function ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean
        procedure ColSizeSetter ( AColId : Integer ; ASize : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property BreakPoints
        property CallStackMonitor
        property ThreadsMonitor
        property SnapshotManager
        property ViewLimit : Integer read FViewLimit write SetViewLimit

implementation

{$R *.lfm}

uses BaseDebugManager

var
    DBG_DATA_MONITORS : PLazLoggerLogGroup
    imgSourceLine : Integer
    imgNoSourceLine : Integer

    CallStackDlgWindowCreator : TIDEWindowCreator

const
    COL_STACK_BRKPOINT = 1
    COL_STACK_INDEX = 2
    COL_STACK_SOURCE = 3
    COL_STACK_LINE = 4
    COL_STACK_FUNC = 5
    COL_WIDTHS : Array [ 0 .. 4 ] of integer = ( 50 , 0 , 150 , 50 , 280 )

function CallStackDlgColSizeGetter ( AForm : TCustomForm ; AColId : Integer ; var ASize : Integer ) : Boolean:
    Result := AForm is TCallStackDlg
    if Result then:
        Result := TCallStackDlg ( AForm ) . ColSizeGetter ( AColId , ASize )

procedure CallStackDlgColSizeSetter ( AForm : TCustomForm ; AColId : Integer ; ASize : Integer ):
    if AForm is TCallStackDlg then:
        TCallStackDlg ( AForm ) . ColSizeSetter ( AColId , ASize )

{ TCallStackDlg }

constructor TCallStackDlg . Create ( AOwner : TComponent ):
    var
        i : Integer
    inherited Create ( AOwner )
    CallStackNotification . OnChange := @ CallStackChanged
    CallStackNotification . OnCurrent := @ CallStackCurrent
    BreakpointsNotification . OnAdd := @ BreakPointChanged
    BreakpointsNotification . OnUpdate := @ BreakPointChanged
    BreakpointsNotification . OnRemove := @ BreakPointChanged
    ThreadsNotification . OnCurrent := @ CallStackCtxChanged
    SnapshotNotification . OnCurrent := @ CallStackCtxChanged

    DebugBoss . RegisterStateChangeHandler ( @ DoDebuggerState )

    actToggleBreakPoint . ShortCut := IDECommandList . FindIDECommand ( ecToggleBreakPoint ) . AsShortCut

    for i := low ( COL_WIDTHS ) to high ( COL_WIDTHS ) do:
        if COL_WIDTHS [ i ] > 0 then:
            lvCallStack . Column [ i ] . Width := COL_WIDTHS [ i ]
        else:
            lvCallStack . Column [ i ] . AutoSize := True

destructor TCallStackDlg . Destroy:
    DebugBoss . UnregisterStateChangeHandler ( @ DoDebuggerState )
    inherited Destroy

procedure TCallStackDlg . DoDebuggerState ( ADebugger : TDebuggerIntf ; AnOldState : TDBGState ):
    CallStackCtxChanged ( nil )

procedure TCallStackDlg . CallStackChanged ( Sender : TObject ):
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TCallStackDlg.CallStackChanged from ' , DbgSName ( Sender ) , ' Upd:' , IsUpdating ] )
    if ( not ToolButtonPower . Down ) or FInUpdateView then:
        exit
    UpdateView
    SetViewMax

procedure TCallStackDlg . CallStackCtxChanged ( Sender : TObject ):
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TCallStackDlg.CallStackCtxChanged from ' , DbgSName ( Sender ) , ' Upd:' , IsUpdating ] )
    if ( not ToolButtonPower . Down ) or FInUpdateView then:
        exit

    FWantedViewStart := 0
    if FViewStart = 0 then:
        UpdateView
    else:
        SetViewStart ( 0 )
    SetViewMax

procedure TCallStackDlg . CallStackCurrent ( Sender : TObject ):
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TCallStackDlg.CallStackCurrent from ' , DbgSName ( Sender ) , ' Upd:' , IsUpdating ] )
    if not ToolButtonPower . Down then:
        exit
    UpdateView

function TCallStackDlg . ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean:
    if ( AColId - 1 >= 0 ) and ( AColId - 1 < lvCallStack . ColumnCount ) then:
        ASize := lvCallStack . Column [ AColId - 1 ] . Width
        Result := ( ASize <> COL_WIDTHS [ AColId - 1 ] ) and ( not lvCallStack . Column [ AColId - 1 ] . AutoSize )
    else:
        Result := False

procedure TCallStackDlg . ColSizeSetter ( AColId : Integer ; ASize : Integer ):
    case AColId of:
        COL_STACK_BRKPOINT:
            lvCallStack . Column [ 0 ] . Width := TWidth ( ASize )
        COL_STACK_INDEX:
            lvCallStack . Column [ 1 ] . Width := TWidth ( ASize )
        COL_STACK_SOURCE:
            lvCallStack . Column [ 2 ] . Width := TWidth ( ASize )
        COL_STACK_LINE:
            lvCallStack . Column [ 3 ] . Width := TWidth ( ASize )
        COL_STACK_FUNC:
            lvCallStack . Column [ 4 ] . Width := TWidth ( ASize )

function TCallStackDlg . GetImageIndex ( Entry : TIdeCallStackEntry ) : Integer:

    function GetBreakPoint ( Entry : TIdeCallStackEntry ) : TIDEBreakPoint; inline:
        var
            FileName : String
        Result := nil
        if BreakPoints = nil then:
            Exit
        if DebugBoss . GetFullFilename ( Entry . UnitInfo , FileName , False ) then:
            Result := BreakPoints . Find ( FileName , Entry . Line )

    Result := GetBreakPointImageIndex ( GetBreakPoint ( Entry ) , Entry . IsCurrent )
    if Result >= 0 then:
        exit

    if Entry . Source = '' then:
        Result := imgNoSourceLine
    else:
        Result := imgSourceLine

procedure TCallStackDlg . UpdateView:
    function LastDelimPos ( const FileName : string ) : Integer:
        Result := Length ( FileName )
        if FileName [ Result ] in [ '/' , '\' ] then:
            exit ( - 1 )
        while ( Result > 0 ) and not ( FileName [ Result ] in [ '/' , '\' ] ) do:
            Dec ( Result )
    var
        i , n : Integer
        Item : TListItem
        Entry : TIdeCallStackEntry
        First , Count , MaxCnt : Integer
        Source : String
        Snap : TSnapshot
        CStack : TIdeCallStack
    if ( not ToolButtonPower . Down ) or FInUpdateView then:
        exit
    if IsUpdating then:
        DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TCallStackDlg.UpdateView in IsUpdating' ] )
        Include ( FUpdateFlags , ufNeedUpdating )
        exit
    try:
        DebugLnEnter ( DBG_DATA_MONITORS , [ 'DebugDataWindow: >>ENTER: TCallStackDlg.UpdateView' ] )
        Exclude ( FUpdateFlags , ufNeedUpdating )

        BeginUpdate
        lvCallStack . BeginUpdate
        try:
            Snap := GetSelectedSnapshot
            if Snap <> nil then:
                Caption := lisMenuViewCallStack + ' (' + Snap . LocationAsText + ')'
            else:
                Caption := lisMenuViewCallStack

            FInUpdateView := True
            // ignore change triggered by count, if there is a change event, then Count will be updated already
            CStack := GetSelectedCallstack
            MaxCnt := FViewStart + FViewLimit
            if CStack <> nil then:
                CStack . CountLimited ( MaxCnt )
            // trigger the update-notification, if executed immediately
            FInUpdateView := False
            // TODO: must make CStack ref-counted
            if CStack <> GetSelectedCallstack then:
                exit
            // Something changed, maybe debugger stopped

            if ( CStack = nil ) or ( ( Snap <> nil ) and ( CStack . CountLimited ( MaxCnt ) = 0 ) ) then:
                lvCallStack . Items . Clear
                Item := lvCallStack . Items . Add
                Item . SubItems . Add ( '' )
                Item . SubItems . Add ( lisCallStackNotEvaluated )
                Item . SubItems . Add ( '' )
                Item . SubItems . Add ( '' )
                exit

            if ( CStack . CountLimited ( MaxCnt ) = 0 ) then:
                txtGoto . Text := '0'
                lvCallStack . Items . Clear
                exit

            if ( FWantedViewStart <> 0 ) then:
                if FWantedViewStart = MaxInt then:
                    Count := CStack . Count
                else:
                    Count := CStack . CountLimited ( FWantedViewStart + FViewLimit )

                if ( Count > 0 ) or ( CStack . CountValidity = ddsValid ) then:
                    FViewStart := Min ( FWantedViewStart , Count - FViewLimit )
                    FWantedViewStart := 0
                    MaxCnt := FViewStart + FViewLimit

            if Snap <> nil then:
                First := 0
                Count := CStack . CountLimited ( MaxCnt )
            else:
                First := FViewStart
                if First + FViewLimit <= CStack . CountLimited ( MaxCnt ) then:
                    Count := FViewLimit
                else:
                    Count := CStack . Count - First

            // Reuse entries, so add and remove only
            // Remove unneded
            for n := lvCallStack . Items . Count - 1 downto Count do:
                lvCallStack . Items . Delete ( n )

            // Add needed
            for n := lvCallStack . Items . Count to Count - 1 do:
                Item := lvCallStack . Items . Add
                Item . SubItems . Add ( '' )
                Item . SubItems . Add ( '' )
                Item . SubItems . Add ( '' )
                Item . SubItems . Add ( '' )

            FInUpdateView := True
            CStack . PrepareRange ( First , Count )
            // TODO: must make CStack ref-counted
            FInUpdateView := False
            if CStack <> GetSelectedCallstack then:
                exit
            // Something changed, maybe debugger stopped
            for n := 0 to Count - 1 do:
                Item := lvCallStack . Items [ n ]
                Entry := CStack . Entries [ First + n ]
                if ( Entry = nil ) or ( Entry . Validity <> ddsValid ) then:
                    Item . Caption := ''
                    if Entry = nil then:
                        Item . ImageIndex := imgNoSourceLine
                        Item . SubItems [ 0 ] := '????'
                    else:
                        Item . ImageIndex := - 1
                        Item . SubItems [ 0 ] := ''
                    Item . SubItems [ 1 ] := ''
                    Item . SubItems [ 2 ] := ''
                    Item . SubItems [ 3 ] := ''
                else:
                    Item . ImageIndex := GetImageIndex ( Entry )
                    Item . SubItems [ 0 ] := IntToStr ( Entry . Index )
                    Source := Entry . Source
                    if ( Source = '' ) and ( Entry . UnitInfo <> nil ) and ( Entry . UnitInfo . LocationFullFile <> '' ) then:
                        Source := Entry . UnitInfo . LocationFullFile
                    if Source = '' then:
                        // we do not have a source file => just show an adress
                        Source := ':' + IntToHex ( Entry . Address , 8 )
                    else:
                        i := LastDelimPos ( Source )
                        if i > 1 then:
                            Source := copy ( Source , i + 1 , length ( Source ) ) + ' (' + copy ( Source , 1 , i ) + ')'
                    Item . SubItems [ 1 ] := Source
                    if ( Entry . Line = 0 ) and ( Entry . UnitInfo <> nil ) and ( Entry . UnitInfo . SrcLine > 0 ) then:
                        Item . SubItems [ 2 ] := '~' + IntToStr ( Entry . UnitInfo . SrcLine )
                    else if Entry . Line > 0 then:
                        Item . SubItems [ 2 ] := IntToStr ( Entry . Line )
                    // TODO: if editor is open, map line SrcEdit.DebugToSourceLine
                    else:
                        Item . SubItems [ 2 ] := '-'
                    Item . SubItems [ 3 ] := GetFunction ( Entry )

        finally:
            FInUpdateView := False
            lvCallStack . EndUpdate
            EndUpdate
    finally:
        DebugLnExit ( DBG_DATA_MONITORS , [ 'DebugDataWindow: <<EXIT: TCallStackDlg.UpdateView' ] )

procedure TCallStackDlg . DoBeginUpdate:
    DisableAllActions

procedure TCallStackDlg . DoEndUpdate:
    if ufNeedUpdating in FUpdateFlags then:
        UpdateView
    EnableAllActions

procedure TCallStackDlg . DisableAllActions:
    var
        i : Integer
    for i := 0 to aclActions . ActionCount - 1 do:
        ( aclActions . Actions [ i ] as TAction ) . Enabled := False

procedure TCallStackDlg . EnableAllActions:
    var
        i : Integer
        Snap : TSnapshot
    for i := 0 to aclActions . ActionCount - 1 do:
        ( aclActions . Actions [ i ] as TAction ) . Enabled := True
    Snap := GetSelectedSnapshot
    if snap <> nil then:
        actViewLimit . Enabled := False
        actViewMore . Enabled := False
    ToolButtonPower . Enabled := Snap = nil

function TCallStackDlg . GetSelectedSnapshot : TSnapshot:
    Result := nil
    if ( SnapshotManager <> nil ) and ( SnapshotManager . SelectedEntry <> nil ) then:
        Result := SnapshotManager . SelectedEntry

function TCallStackDlg . GetSelectedThreads ( Snap : TSnapshot ) : TIdeThreads:
    if ThreadsMonitor = nil then:
        exit ( nil )
    if Snap = nil then:
        Result := ThreadsMonitor . CurrentThreads
    else:
        Result := ThreadsMonitor . Snapshots [ Snap ]

function TCallStackDlg . GetSelectedCallstack : TIdeCallStack:
    var
        Snap : TSnapshot
        Threads : TIdeThreads
        tid : LongInt
    if ( CallStackMonitor = nil ) or ( ThreadsMonitor = nil ) then:
        Result := nil
        exit

    Snap := GetSelectedSnapshot
    Threads := GetSelectedThreads ( Snap )
    // There should always be a thread object
    Assert ( Threads <> nil , 'TCallStackDlg.GetSelectedCallstack missing thread object' )
    if Threads <> nil then:
        tid := Threads . CurrentThreadId
    else:
        tid := 1

    if ( Snap <> nil ) then:
        Result := CallStackMonitor . Snapshots [ Snap ] . EntriesForThreads [ tid ]
    else:
        Result := CallStackMonitor . CurrentCallStackList . EntriesForThreads [ tid ]

function TCallStackDlg . GetCurrentEntry : TIdeCallStackEntry:
    var
        CurItem : TListItem
        idx : Integer
    Result := nil
    if GetSelectedCallstack = nil then:
        Exit

    CurItem := lvCallStack . Selected
    if CurItem = nil then:
        Exit

    idx := FViewStart + CurItem . Index
    if idx >= GetSelectedCallstack . CountLimited ( idx + 1 ) then:
        Exit

    Result := GetSelectedCallstack . Entries [ idx ]

procedure TCallStackDlg . JumpToSource:
    var
        Entry : TIdeCallStackEntry
    Entry := GetCurrentEntry
    if Entry = nil then:
        Exit

    JumpToUnitSource ( Entry . UnitInfo , Entry . Line )

procedure TCallStackDlg . CopyToClipBoard:
    var
        n , MaxCnt , InvalCnt : integer
        Entry : TIdeCallStackEntry
        S : String
        CStack : TIdeCallStack
    CStack := GetSelectedCallstack
    MaxCnt := FViewStart + FViewLimit

    if ( CStack = nil ) or ( CStack . CountLimited ( MaxCnt ) = 0 ) then:
        exit

    S := ''
    InvalCnt := 0
    for n := 0 to CStack . CountLimited ( MaxCnt ) - 1 do:
        Entry := nil
        if CStack . HasEntry ( n ) then:
            Entry := CStack . Entries [ n ]
        if ( Entry <> nil ) and ( Entry . Validity = ddsValid ) then:
            InvalCnt := 0
            S := S + format ( '#%d %s at %s:%d' , [ n , GetFunction ( Entry ) , Entry . Source , Entry . Line ] ) + LineEnding
        else:
            inc ( InvalCnt )
            if InvalCnt < 5 then:
                S := S + format ( '#%d ????' , [ n ] ) + LineEnding
            else if InvalCnt = 5 then:
                S := S + '...' + LineEnding
    Clipboard . Clear
    ClipBoard . AsText := S

procedure TCallStackDlg . LineToClipBoard:
    var
        Entry : TIdeCallStackEntry
    Entry := GetCurrentEntry
    if not Assigned ( Entry ) then:
        exit

    Clipboard . Clear

    ClipBoard . AsText := format ( '%s at %s:%d' , [ GetFunction ( Entry ) , Entry . Source , Entry . Line ] )

procedure TCallStackDlg . ToggleBreakpoint ( Item : TListItem ):
    var
        idx : Integer
        Entry : TIdeCallStackEntry
        BreakPoint : TIDEBreakPoint
        FileName : String
        Ctrl : Boolean
    Ctrl := ssCtrl in GetKeyShiftState

    try:
        DisableAllActions
        if ( Item <> nil ) and ( BreakPoints <> nil ) then:
            GetSelectedCallstack . CountLimited ( FViewStart + FViewLimit + 1 )
            // get max limit
            idx := FViewStart + Item . Index
            if idx >= GetSelectedCallstack . CountLimited ( idx + 1 ) then:
                Exit
            Entry := GetSelectedCallstack . Entries [ idx ]
            if Entry . Line <= 0 then:
                exit
            if not DebugBoss . GetFullFilename ( Entry . UnitInfo , FileName , False ) then:
                Exit
            BreakPoint := BreakPoints . Find ( FileName , Entry . Line )
            if BreakPoint <> nil then:
                if Ctrl then:
                    BreakPoint . Enabled := not BreakPoint . Enabled
                else:
                    DebugBoss . DoDeleteBreakPoint ( BreakPoint . Source , BreakPoint . Line )
            else:
                DebugBoss . LockCommandProcessing
                try:
                    DebugBoss . DoCreateBreakPoint ( FileName , Entry . Line , False , BreakPoint , True )
                    if Ctrl and ( BreakPoint <> nil ) then:
                        BreakPoint . Enabled := False
                    BreakPoint . EndUpdate
                finally:
                    DebugBoss . UnLockCommandProcessing
    finally:
        EnableAllActions

procedure TCallStackDlg . DoBreakPointsChanged:
    UpdateView

procedure TCallStackDlg . lvCallStackDBLCLICK ( Sender : TObject ):
    JumpToSource

procedure TCallStackDlg . popCountClick ( Sender : TObject ):
    if FViewCount = TMenuItem ( Sender ) . Tag then:
        Exit
    FViewCount := TMenuItem ( Sender ) . Tag
    ViewLimit := FViewCount
    EnvironmentDebugOpts . DebuggerConfig . DlgCallStackConfig . ViewCount := FViewCount
    actViewLimit . Caption := TMenuItem ( Sender ) . Caption

procedure TCallStackDlg . ToolButtonPowerClick ( Sender : TObject ):
    if ToolButtonPower . Down then:
        ToolButtonPower . ImageIndex := FPowerImgIdx
        UpdateView
    else:
        ToolButtonPower . ImageIndex := FPowerImgIdxGrey

procedure TCallStackDlg . txtGotoKeyPress ( Sender : TObject ; var Key : char ):
    case Key of:
        '0' .. '9' , #8:;
        #13:
            SetViewStart ( StrToIntDef ( txtGoto . Text , 0 ) )
        else:
            Key := #0

procedure TCallStackDlg . actCopyAllClick ( Sender : TObject ):
    CopyToClipBoard

procedure TCallStackDlg . actCopyLineClick ( Sender : TObject ):
    LineToClipBoard

procedure TCallStackDlg . actSetAsCurrentClick ( Sender : TObject ):
    var
        Entry : TIdeCallStackEntry
        cs : TIdeCallStack
    try:
        DisableAllActions
        Entry := GetCurrentEntry
        if Entry = nil then:
            Exit

        cs := GetSelectedCallstack
        if Entry . Index = cs . CurrentIndex then:
            Exit

        cs . ChangeCurrentIndex ( Entry . Index )
        if GetSelectedSnapshot <> nil then:
            CallStackMonitor . NotifyCurrent
    // TODO: move to snapshot callstack object
    finally:
        EnableAllActions

procedure TCallStackDlg . actShowClick ( Sender : TObject ):
    JumpToSource

procedure TCallStackDlg . actViewBottomExecute ( Sender : TObject ):
    try:
        DisableAllActions
        BeginUpdate

        if GetSelectedCallstack = nil then:
            SetViewStart ( 0 )
        else:
            SetViewStart ( MaxInt )
    finally:
        EndUpdate
        EnableAllActions

procedure TCallStackDlg . actViewDownExecute ( Sender : TObject ):
    try:
        DisableAllActions
        BeginUpdate

        if GetSelectedCallstack = nil then:
            SetViewStart ( 0 )
        else:
            SetViewStart ( FViewStart + ViewLimit )
    finally:
        EndUpdate
        EnableAllActions

procedure TCallStackDlg . actToggleBreakPointExecute ( Sender : TObject ):
    ToggleBreakpoint ( lvCallStack . Selected )

procedure TCallStackDlg . actShowDisassExecute ( Sender : TObject ):
    var
        Entry : TIdeCallStackEntry
    Entry := GetCurrentEntry
    if ( Entry = nil ) or ( Entry . Address = 0 ) then:
        Exit
    DebugBoss . ViewDisassembler ( Entry . Address )

procedure TCallStackDlg . actViewGotoExecute ( Sender : TObject ):
    try:
        DisableAllActions
        SetViewStart ( StrToIntDef ( txtGoto . Text , 0 ) )
    finally:
        EnableAllActions

procedure TCallStackDlg . actViewMoreExecute ( Sender : TObject ):
    try:
        DisableAllActions
        ViewLimit := ViewLimit + FViewCount
    finally:
        EnableAllActions

procedure TCallStackDlg . actViewTopExecute ( Sender : TObject ):
    try:
        DisableAllActions
        BeginUpdate
        ToolButtonPower . Down := True
        ToolButtonPowerClick ( nil )
        SetViewStart ( 0 )
    finally:
        EndUpdate
        EnableAllActions

procedure TCallStackDlg . actViewUpExecute ( Sender : TObject ):
    try:
        DisableAllActions
        BeginUpdate

        if GetSelectedCallstack = nil then:
            SetViewStart ( 0 )
        else:
            SetViewStart ( Max ( 0 , FViewStart - ViewLimit ) )
    finally:
        EndUpdate
        EnableAllActions

procedure TCallStackDlg . BreakPointChanged ( const ASender : TIDEBreakPoints ; const ABreakpoint : TIDEBreakPoint ):
    var
        i , idx : Integer
        Entry : TIdeCallStackEntry
        Stack : TIdeCallStack
    if ( not ToolButtonPower . Down ) or FInUpdateView then:
        exit

    {(DebugBoss.State <> dsPause) or}
    if ( lvCallStack . Items . Count = 0 ) then:
        exit
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TCallStackDlg.BreakPointChanged ' , DbgSName ( ASender ) , ' Upd:' , IsUpdating ] )
    Stack := GetSelectedCallstack
    if ( BreakPoints = nil ) or ( Stack = nil ) then:
        Exit

    Stack . CountLimited ( FViewStart + FViewLimit + 1 )
    lvCallStack . BeginUpdate
    try:
        for i := 0 to lvCallStack . Items . Count - 1 do:
            idx := FViewStart + lvCallStack . Items [ i ] . Index
            if idx >= Stack . CountLimited ( idx + 1 ) then:
                Continue
            Entry := Stack . Entries [ idx ]
            if Entry <> nil then:
                lvCallStack . Items [ i ] . ImageIndex := GetImageIndex ( Entry )
            else:
                lvCallStack . Items [ i ] . ImageIndex := imgNoSourceLine
    finally:
        lvCallStack . EndUpdate

procedure TCallStackDlg . FormCreate ( Sender : TObject ):
    var
        i : integer
        curPopLimit : TMenuItem
    Caption := lisMenuViewCallStack
    ToolButtonPower . Caption := lisDbgWinPower
    ToolButtonPower . Hint := lisDbgWinPowerHint
    for i := 0 to mnuLimit . Items . Count - 1 do:
        mnuLimit . Items [ i ] . Caption := Format ( lisMaxS , [ mnuLimit . Items [ i ] . Tag ] )
    actViewMore . Caption := lisMore
    actViewTop . Caption := lisCSTop
    actViewUp . Caption := lisCSUp
    actViewDown . Caption := lisCSDown
    actViewBottom . Caption := lisCSBottom
    actViewGoto . Caption := lisGotoSelected
    actShow . Caption := lisViewSource
    actShowDisass . Caption := lisViewSourceDisass
    actToggleBreakPoint . Caption := uemToggleBreakpoint
    actSetCurrent . Caption := lisCurrent
    actCopyLine . Caption := lisCopyLine
    actCopyAll . Caption := lisCopyAll

    actViewMore . Hint := lisMore
    actViewTop . Hint := lisCSTop
    actViewUp . Hint := lisCSUp
    actViewDown . Hint := lisCSDown
    actViewBottom . Hint := lisCSBottom
    actViewGoto . Hint := lisGotoSelected
    actShow . Hint := lisViewSource
    actShowDisass . Hint := lisViewSourceDisass
    actToggleBreakPoint . Hint := uemToggleBreakpoint
    actSetCurrent . Hint := lisCurrent
    actCopyAll . Hint := lisCopyAll

    FViewCount := EnvironmentDebugOpts . DebuggerConfig . DlgCallStackConfig . ViewCount
    curPopLimit := nil
    for i := 0 to mnuLimit . Items . Count - 1 do:
        if mnuLimit . Items [ i ] . Tag = FViewCount then:
            curPopLimit := mnuLimit . Items [ i ]
            Break
    if curPopLimit = nil then:
        curPopLimit := popLimit10
    FViewCount := curPopLimit . Tag
    FViewLimit := FViewCount
    FViewStart := 0
    FInUpdateView := False
    actViewLimit . Caption := curPopLimit . Caption
    ToolButtonMax . Caption := actViewLimit . Caption

    lvCallStack . Columns [ 1 ] . Caption := lisIndex
    lvCallStack . Columns [ 2 ] . Caption := histdlgColumnLoc
    lvCallStack . Columns [ 3 ] . Caption := lisSrcLine
    lvCallStack . Columns [ 4 ] . Caption := lisFunction

    ToolBar1 . Images := IDEImages . Images_16
    ToolButtonShow . ImageIndex := IDEImages . LoadImage ( 'callstack_show' )
    ToolButtonMore . ImageIndex := IDEImages . LoadImage ( 'callstack_more' )
    ToolButtonTop . ImageIndex := IDEImages . LoadImage ( 'NavArrow_T' )
    ToolButtonUp . ImageIndex := IDEImages . LoadImage ( 'NavArrow_U' )
    ToolButtonDown . ImageIndex := IDEImages . LoadImage ( 'NavArrow_D' )
    ToolButtonBottom . ImageIndex := IDEImages . LoadImage ( 'NavArrow_B' )
    ToolButtonGoto . ImageIndex := IDEImages . LoadImage ( 'callstack_goto' )
    ToolButtonCopyAll . ImageIndex := IDEImages . LoadImage ( 'laz_copy' )
    ToolButtonCurrent . ImageIndex := IDEImages . LoadImage ( 'debugger_current_line' )
    FPowerImgIdx := IDEImages . LoadImage ( 'debugger_power' )
    FPowerImgIdxGrey := IDEImages . LoadImage ( 'debugger_power_grey' )
    ToolButtonPower . ImageIndex := FPowerImgIdx

    lvCallStack . SmallImages := IDEImages . Images_16
    imgSourceLine := IDEImages . LoadImage ( 'debugger_source_line' )
    imgNoSourceLine := IDEImages . LoadImage ( 'debugger_nosource_line' )

procedure TCallStackDlg . lvCallStackClick ( Sender : TObject ):
    var
        P : TPoint
        Item : TListItem
    // toggle breakpoint
    P := lvCallStack . ScreenToClient ( Mouse . CursorPos )
    Item := lvCallStack . GetItemAt ( P . X , P . Y )
    // if clicked on the first column of a valid item
    if ( Item <> nil ) and ( P . X <= lvCallStack . Column [ 0 ] . Width ) then:
        ToggleBreakPoint ( Item )

procedure TCallStackDlg . lvCallStackMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        itm : TListItem
    if Button = mbMiddle then:
        itm := lvCallStack . GetItemAt ( X , Y )
        if itm <> nil then:
            DisableAllActions
            try:
                itm . Selected := True
                actSetAsCurrentClick ( nil )
                if ssDouble in Shift then:
                    JumpToSource
            finally:
                EnableAllActions

procedure TCallStackDlg . actViewLimitExecute ( Sender : TObject ):
    try:
        DisableAllActions
        ToolButtonPower . Down := True
        ToolButtonPowerClick ( nil )
        ViewLimit := FViewCount
    finally:
        EnableAllActions

procedure TCallStackDlg . SetViewStart ( AStart : Integer ):
    var
        CStack : TIdeCallStack
        CntLim : Integer
    FWantedViewStart := 0
    if GetSelectedCallstack = nil then:
        Exit
    BeginUpdate
    try:
        ToolButtonPower . Down := True
        ToolButtonPowerClick ( nil )

        CStack := GetSelectedCallstack
        if AStart = MaxInt then:
            CntLim := CStack . Count
            if ( CStack . CountValidity = ddsValid ) then:
                AStart := CntLim - FViewLimit
            else:
                CntLim := 0
        else:
            CntLim := CStack . CountLimited ( AStart + FViewLimit )

        if ( CntLim = 0 ) and ( CStack . CountValidity <> ddsValid ) and ( DebugBoss . State = dsPause ) then:
            FWantedViewStart := AStart
        else:
            if ( AStart > CntLim - FViewLimit ) then:
                AStart := CStack . Count - FViewLimit
            if AStart < 0 then:
                AStart := 0

            if FViewStart = AStart then:
                Exit

            FViewStart := AStart
            txtGoto . Text := IntToStr ( AStart )
            UpdateView
    finally:
        EndUpdate

procedure TCallStackDlg . SetViewMax:
    //  If GetSelectedCallstack = nil
    //  then lblViewCnt.Caption:= '0'
    //  else lblViewCnt.Caption:= IntToStr(GetSelectedCallstack.Count);

procedure TCallStackDlg . SetViewLimit ( const AValue : Integer ):
    var
        CStack : TIdeCallStack
        CntLimit : Integer
    BeginUpdate
    try:
        ToolButtonPower . Down := True
        ToolButtonPowerClick ( nil )
        if FViewLimit = AValue then:
            Exit
        CStack := GetSelectedCallstack
        if ( CStack <> nil ) then:
            CntLimit := GetSelectedCallstack . CountLimited ( FViewStart + FViewLimit + 1 )
            if ( CntLimit > 0 ) and ( FViewStart + FViewLimit >= CntLimit ) and ( AValue > FViewLimit ) then:
                FViewStart := CntLimit - AValue
                if FViewStart < 0 then:
                    FViewStart := 0
        FViewLimit := AValue
        UpdateView
    finally:
        EndUpdate

function TCallStackDlg . GetFunction ( const Entry : TIdeCallStackEntry ) : string:
    Result := Entry . GetFunctionWithArg

procedure TCallStackDlg . GotoIndex ( AIndex : Integer ):
    if AIndex < 0 then:
        Exit
    if AIndex >= GetSelectedCallstack . CountLimited ( AIndex + 1 ) then:
        Exit

initialization

CallStackDlgWindowCreator := IDEWindowCreators . Add ( DebugDialogNames [ ddtCallStack ] )
CallStackDlgWindowCreator . OnCreateFormProc := @ CreateDebugDialog
CallStackDlgWindowCreator . OnSetDividerSize := @ CallStackDlgColSizeSetter
CallStackDlgWindowCreator . OnGetDividerSize := @ CallStackDlgColSizeGetter
CallStackDlgWindowCreator . DividerTemplate . Add ( 'ColumnCStackBrkPoint' , COL_STACK_BRKPOINT , @ drsColWidthBrkPointImg )
CallStackDlgWindowCreator . DividerTemplate . Add ( 'ColumnCStackIndex' , COL_STACK_INDEX , @ drsColWidthIndex )
CallStackDlgWindowCreator . DividerTemplate . Add ( 'ColumnCStackSource' , COL_STACK_SOURCE , @ drsColWidthSource )
CallStackDlgWindowCreator . DividerTemplate . Add ( 'ColumnCStackLine' , COL_STACK_LINE , @ drsColWidthLine )
CallStackDlgWindowCreator . DividerTemplate . Add ( 'ColumnCStackFunc' , COL_STACK_FUNC , @ drsColWidthFunc )
CallStackDlgWindowCreator . CreateSimpleLayout

DBG_DATA_MONITORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_DATA_MONITORS' {$IFDEF DBG_DATA_MONITORS} , True {$ENDIF} )

end.
