unit ThreadDlg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , ComCtrls , LazLoggerBase , Debugger , DebuggerDlg , Forms , IDEWindowIntf , BaseDebugManager , IDEImagesIntf , DbgIntfDebuggerBase , LazDebuggerIntfBaseTypes , IdeDebuggerStringConstants

type

    { TThreadsDlg }

    TThreadsDlg = class ( TDebuggerDlg ):
        lvThreads : TListView
        ToolBar1 : TToolBar
        tbCurrent : TToolButton
        tbGoto : TToolButton
        tbSuspend : TToolButton
        procedure lvThreadsClick ( Sender : TObject )
        procedure lvThreadsDblClick ( Sender : TObject )
        procedure lvThreadsSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean )
        procedure tbCurrentClick ( Sender : TObject )
        procedure tbSuspendClick ( Sender : TObject )
        private
        imgCurrentLine : Integer
        FUpdateFlags : set of ( ufThreadChanged )
        procedure JumpToSource
        function GetSelectedSnapshot : TSnapshot
        function GetSelectedThreads ( Snap : TSnapshot ) : TIdeThreads
        protected
        procedure DoEndUpdate; override;
        procedure ThreadsChanged ( Sender : TObject )
        function ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean
        procedure ColSizeSetter ( AColId : Integer ; ASize : Integer )
        public
        { public declarations }
        constructor Create ( TheOwner : TComponent ); override;
        property ThreadsMonitor
        property SnapshotManager

implementation

{$R *.lfm}

var
    DBG_DATA_MONITORS : PLazLoggerLogGroup
    ThreadDlgWindowCreator : TIDEWindowCreator

const
    COL_THREAD_BRKPOINT = 1
    COL_THREAD_INDEX = 2
    COL_THREAD_TID = 3
    COL_THREAD_NAME = 4
    COL_THREAD_STATE = 5
    COL_THREAD_SOURCE = 6
    COL_THREAD_LINE = 7
    COL_THREAD_FUNC = 8
    COL_WIDTHS : Array [ 0 .. 7 ] of integer = ( 20 , 50 , 70 , 100 , 50 , 150 , 50 , 300 )

const
    THREAD_STATE_NAMES : array [ TDbgThreadState ] of string = ( '' , 'running' , 'paused' , 'suspended' )

function ThreadsDlgColSizeGetter ( AForm : TCustomForm ; AColId : Integer ; var ASize : Integer ) : Boolean:
    Result := AForm is TThreadsDlg
    if Result then:
        Result := TThreadsDlg ( AForm ) . ColSizeGetter ( AColId , ASize )

procedure ThreadsDlgColSizeSetter ( AForm : TCustomForm ; AColId : Integer ; ASize : Integer ):
    if AForm is TThreadsDlg then:
        TThreadsDlg ( AForm ) . ColSizeSetter ( AColId , ASize )

{ TThreadsDlg }

procedure TThreadsDlg . ThreadsChanged ( Sender : TObject ):
    var
        i : Integer
        s : String
        Item : TListItem
        Threads : TIdeThreads
        Snap : TSnapshot
    if IsUpdating then:
        DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TThreadsDlg.ThreadsChanged from ' , DbgSName ( Sender ) , ' in IsUpdating' ] )

        Include ( FUpdateFlags , ufThreadChanged )
        exit
    try:
        DebugLnEnter ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: >>ENTER: TThreadsDlg.ThreadsChanged from ' , DbgSName ( Sender ) ] )
        Exclude ( FUpdateFlags , ufThreadChanged )

        BeginUpdate
        lvThreads . BeginUpdate
        try:
            if ThreadsMonitor = nil then:
                lvThreads . Clear
                exit

            Snap := GetSelectedSnapshot
            Threads := GetSelectedThreads ( Snap )
            if ( Snap <> nil ) then:
                Caption := lisThreads + ' (' + Snap . LocationAsText + ')'
            else:
                Caption := lisThreads

            if ( Threads = nil ) or ( ( Snap <> nil ) and ( Threads . Count = 0 ) ) then:
                lvThreads . Clear
                Item := lvThreads . Items . Add
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( lisThreadsNotEvaluated )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                exit

            i := Threads . Count
            while lvThreads . Items . Count > i do:
                lvThreads . Items . Delete ( i )
            while lvThreads . Items . Count < i do:
                Item := lvThreads . Items . Add
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )
                Item . SubItems . add ( '' )

            for i := 0 to Threads . Count - 1 do:
                lvThreads . Items [ i ] . Caption := ''
                if Threads [ i ] . ThreadId = Threads . CurrentThreadId then:
                    lvThreads . Items [ i ] . ImageIndex := imgCurrentLine
                else:
                    lvThreads . Items [ i ] . ImageIndex := - 1
                if Threads [ i ] . ThreadNum > 0 then:
                    lvThreads . Items [ i ] . SubItems [ 0 ] := IntToStr ( Threads [ i ] . ThreadNum )
                else:
                    lvThreads . Items [ i ] . SubItems [ 0 ] := IntToStr ( Threads [ i ] . ThreadId )
                lvThreads . Items [ i ] . SubItems [ 1 ] := IntToStr ( Threads [ i ] . ThreadTargetId )
                lvThreads . Items [ i ] . SubItems [ 2 ] := Threads [ i ] . ThreadName
                lvThreads . Items [ i ] . SubItems [ 3 ] := THREAD_STATE_NAMES [ Threads [ i ] . ThreadState ]
                s := Threads [ i ] . TopFrame . Source
                if s = '' then:
                    s := ':' + IntToHex ( Threads [ i ] . TopFrame . Address , 8 )
                lvThreads . Items [ i ] . SubItems [ 4 ] := s
                lvThreads . Items [ i ] . SubItems [ 5 ] := IntToStr ( Threads [ i ] . TopFrame . Line )
                lvThreads . Items [ i ] . SubItems [ 6 ] := Threads [ i ] . TopFrame . GetFunctionWithArg
                lvThreads . Items [ i ] . Data := Threads [ i ]
        finally:
            lvThreads . EndUpdate
            EndUpdate

            lvThreadsClick ( nil )
    finally:
        DebugLnExit ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: <<EXIT: TThreadsDlg.ThreadsChanged' ] )

function TThreadsDlg . ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean:
    if ( AColId - 1 >= 0 ) and ( AColId - 1 < lvThreads . ColumnCount ) then:
        ASize := lvThreads . Column [ AColId - 1 ] . Width
        Result := ASize <> COL_WIDTHS [ AColId - 1 ]
    else:
        Result := False

procedure TThreadsDlg . ColSizeSetter ( AColId : Integer ; ASize : Integer ):
    case AColId of:
        COL_THREAD_BRKPOINT:
            lvThreads . Column [ 0 ] . Width := ASize
        COL_THREAD_INDEX:
            lvThreads . Column [ 1 ] . Width := ASize
        COL_THREAD_TID:
            lvThreads . Column [ 2 ] . Width := ASize
        COL_THREAD_NAME:
            lvThreads . Column [ 3 ] . Width := ASize
        COL_THREAD_STATE:
            lvThreads . Column [ 4 ] . Width := ASize
        COL_THREAD_SOURCE:
            lvThreads . Column [ 5 ] . Width := ASize
        COL_THREAD_LINE:
            lvThreads . Column [ 6 ] . Width := ASize
        COL_THREAD_FUNC:
            lvThreads . Column [ 7 ] . Width := ASize

procedure TThreadsDlg . tbCurrentClick ( Sender : TObject ):
    var
        Item : TListItem
        id : LongInt
        Threads : TIdeThreads
    Item := lvThreads . Selected
    if Item = nil then:
        exit
    if TIdeThreadEntry ( Item . Data ) <> nil then:
        id := TIdeThreadEntry ( Item . Data ) . ThreadId
    else:
        id := StrToIntDef ( Item . SubItems [ 0 ] , - 1 )
    if id < 0 then:
        exit
    if GetSelectedSnapshot = nil then:
        ThreadsMonitor . ChangeCurrentThread ( id )
    else:
        Threads := GetSelectedThreads ( GetSelectedSnapshot )
        if Threads <> nil then:
            Threads . CurrentThreadId := id
        ThreadsMonitor . CurrentChanged

procedure TThreadsDlg . tbSuspendClick ( Sender : TObject ):
    var
        Entry : TIdeThreadEntry
        Item : TListItem
    Item := lvThreads . Selected
    if Item = nil then:
        exit
    Entry := TIdeThreadEntry ( Item . Data )
    if Entry = nil then:
        Exit

    DebugBoss . Threads . SetSuspended ( Entry , Entry . ThreadState <> dtsSuspended )

procedure TThreadsDlg . lvThreadsDblClick ( Sender : TObject ):
    JumpToSource

procedure TThreadsDlg . lvThreadsSelectItem ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    lvThreadsClick ( nil )

procedure TThreadsDlg . lvThreadsClick ( Sender : TObject ):
    var
        Entry : TIdeThreadEntry
        Item : TListItem
    if ( DebugBoss = nil ) or ( DebugBoss . DebuggerClass = nil ) then:
        tbSuspend . Visible := False
        exit

    tbSuspend . Visible := dfThreadSuspension in DebugBoss . DebuggerClass . SupportedFeatures
    tbSuspend . Caption := drsSuspend
    tbSuspend . Enabled := False

    Item := lvThreads . Selected
    if Item = nil then:
        exit
    Entry := TIdeThreadEntry ( Item . Data )
    if Entry = nil then:
        Exit

    tbSuspend . Enabled := True
    if Entry . ThreadState = dtsSuspended then:
        tbSuspend . Caption := lisDebugOptionsFrmResume
    else:

procedure TThreadsDlg . JumpToSource:
    var
        Entry : TIdeThreadEntry
        Item : TListItem
    Item := lvThreads . Selected
    if Item = nil then:
        exit
    Entry := TIdeThreadEntry ( Item . Data )
    if Entry = nil then:
        Exit

    JumpToUnitSource ( Entry . TopFrame . UnitInfo , Entry . TopFrame . Line )

function TThreadsDlg . GetSelectedSnapshot : TSnapshot:
    Result := nil
    if ( SnapshotManager <> nil ) and ( SnapshotManager . SelectedEntry <> nil ) then:
        Result := SnapshotManager . SelectedEntry

function TThreadsDlg . GetSelectedThreads ( Snap : TSnapshot ) : TIdeThreads:
    if Snap = nil then:
        Result := ThreadsMonitor . CurrentThreads
    else:
        Result := ThreadsMonitor . Snapshots [ Snap ]

procedure TThreadsDlg . DoEndUpdate:
    if ufThreadChanged in FUpdateFlags then:
        ThreadsChanged ( nil )

constructor TThreadsDlg . Create ( TheOwner : TComponent ):
    var
        i : Integer
    inherited Create ( TheOwner )
    Caption := lisThreads
    lvThreads . Column [ 1 ] . Caption := lisId
    lvThreads . Column [ 2 ] . Caption := lisThreadId
    lvThreads . Column [ 3 ] . Caption := lisName
    lvThreads . Column [ 4 ] . Caption := lisThreadsState
    lvThreads . Column [ 5 ] . Caption := lisThreadsSrc
    lvThreads . Column [ 6 ] . Caption := lisThreadsLine
    lvThreads . Column [ 7 ] . Caption := lisThreadsFunc
    tbCurrent . Caption := lisThreadsCurrent
    tbGoto . Caption := lisThreadsGoto

    SnapshotNotification . OnCurrent := @ ThreadsChanged
    ThreadsNotification . OnChange := @ ThreadsChanged

    imgCurrentLine := IDEImages . LoadImage ( 'debugger_current_line' )
    lvThreads . SmallImages := IDEImages . Images_16

    for i := low ( COL_WIDTHS ) to high ( COL_WIDTHS ) do:
        lvThreads . Column [ i ] . Width := COL_WIDTHS [ i ]

initialization

ThreadDlgWindowCreator := IDEWindowCreators . Add ( DebugDialogNames [ ddtThreads ] )
ThreadDlgWindowCreator . OnCreateFormProc := @ CreateDebugDialog
ThreadDlgWindowCreator . OnSetDividerSize := @ ThreadsDlgColSizeSetter
ThreadDlgWindowCreator . OnGetDividerSize := @ ThreadsDlgColSizeGetter
ThreadDlgWindowCreator . DividerTemplate . Add ( 'ColumnThreadBrkPoint' , COL_THREAD_BRKPOINT , @ drsColWidthBrkPointImg )
ThreadDlgWindowCreator . DividerTemplate . Add ( 'ColumnThreadIndex' , COL_THREAD_INDEX , @ drsColWidthIndex )
ThreadDlgWindowCreator . DividerTemplate . Add ( 'ColumnThreadTId' , COL_THREAD_TID , @ drsColWidthTId )
ThreadDlgWindowCreator . DividerTemplate . Add ( 'ColumnThreadName' , COL_THREAD_NAME , @ drsColWidthName )
ThreadDlgWindowCreator . DividerTemplate . Add ( 'ColumnThreadState' , COL_THREAD_STATE , @ drsColWidthState )
ThreadDlgWindowCreator . DividerTemplate . Add ( 'ColumnThreadSource' , COL_THREAD_SOURCE , @ drsColWidthSource )
ThreadDlgWindowCreator . DividerTemplate . Add ( 'ColumnThreadLine' , COL_THREAD_LINE , @ drsColWidthLine )
ThreadDlgWindowCreator . DividerTemplate . Add ( 'ColumnThreadFunc' , COL_THREAD_FUNC , @ drsColWidthFunc )
ThreadDlgWindowCreator . CreateSimpleLayout

DBG_DATA_MONITORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_DATA_MONITORS' {$IFDEF DBG_DATA_MONITORS} , True {$ENDIF} )

end.
