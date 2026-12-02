unit TestDbgControlForm

{$mode objfpc}
{$H+}

interface

// LCL
// LazDebugTestBase
uses Interfaces , Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , EditBtn , ComCtrls , CheckLst , TestDbgControl , TestDbgConfig , TTestDbgExecuteables

type

    { TDbgTestControlForm }

    TDbgTestControlForm = class ( TForm ):
        CheckWriteReport : TCheckBox
        CheckWriteOverview : TCheckBox
        chkDbg : TTreeView
        chkFpc : TTreeView
        chkSym : TCheckListBox
        chkBit : TCheckListBox
        CheckWriteLogs : TCheckBox
        chkTests : TTreeView
        Edit1 : TEdit
        EditLogDir : TFileNameEdit
        ilNodeStates : TImageList
        Label1 : TLabel
        Panel1 : TPanel
        Panel2 : TPanel
        Panel3 : TPanel
        Panel4 : TPanel
        Panel5 : TPanel
        Splitter1 : TSplitter
        Splitter2 : TSplitter
        Splitter3 : TSplitter
        ToolBar1 : TToolBar
        ToolBar2 : TToolBar
        ToolBar4 : TToolBar
        btnTestAll : TToolButton
        btnTestNone : TToolButton
        btnFpcAll : TToolButton
        btnFpcNone : TToolButton
        btnGdbAll : TToolButton
        btnGdbNone : TToolButton
        WriteLogsOnErr : TCheckBox
        procedure btnFpcAllClick ( Sender : TObject )
        procedure btnFpcNoneClick ( Sender : TObject )
        procedure btnGdbAllClick ( Sender : TObject )
        procedure btnGdbNoneClick ( Sender : TObject )
        procedure btnTestAllClick ( Sender : TObject )
        procedure btnTestNoneClick ( Sender : TObject )
        procedure CheckWriteLogsChange ( Sender : TObject )
        procedure CheckWriteOverviewChange ( Sender : TObject )
        procedure CheckWriteReportChange ( Sender : TObject )
        procedure chkTestsMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        private
        FWriteLogValCache , FWriteReportValCache , FWriteOverViewValCache : TWriteLogConfig
        FWriteLogIsCached , FWriteReportIsCached , FWriteOverViewIsCached : Boolean
        public
        procedure DbgShow ( Data : PtrInt )

var
    DbgTestControlForm : TDbgTestControlForm

function CanCpuBits ( b : TCpuBitType ) : Boolean
function CanSymType ( s : TSymbolType ) : Boolean
function CanCompiler ( name : string ) : Boolean
function CanDebugger ( name : string ) : Boolean
function CanTest ( id : Pointer ) : Boolean
function GetTestPattern : string

procedure SetLogPath ( path : string )
function GetLogPath : string
function GetWriteLog : TWriteLogConfig

procedure RegisterCompiler ( name : string )
procedure RegisterDebugger ( name : string )
function RegisterTest ( Name : String ; Parent : Pointer = nil ) : Pointer

implementation

type
    TTreeNodeState = ( tsUnChecked , tsChecked )

function CanCpuBits ( b : TCpuBitType ) : Boolean:
    Result := DbgTestControlForm . chkBit . Checked [ ord ( b ) ]

function CanSymType ( s : TSymbolType ) : Boolean:
    Result := DbgTestControlForm . chkSym . Checked [ ord ( s ) ]

function CanCompiler ( name : string ) : Boolean:
    var
        i : Integer
    i := DbgTestControlForm . chkFpc . Items . Count - 1
    while i >= 0 do:
        if DbgTestControlForm . chkFpc . Items [ i ] . Text = name then:
            Result := DbgTestControlForm . chkFpc . Items [ i ] . StateIndex = ord ( tsChecked )
            exit
        dec ( i )
    Result := False

function CanDebugger ( name : string ) : Boolean:
    var
        i : Integer
    i := DbgTestControlForm . chkDbg . Items . Count - 1
    while i >= 0 do:
        if DbgTestControlForm . chkDbg . Items [ i ] . Text = name then:
            Result := DbgTestControlForm . chkDbg . Items [ i ] . StateIndex = ord ( tsChecked )
            exit
        dec ( i )
    Result := False

function CanTest ( id : Pointer ) : Boolean:
    Result := TTreeNode ( id ) . StateIndex = ord ( tsChecked )
    while Result and ( TTreeNode ( id ) . Parent <> nil ) do:
        id := TTreeNode ( id ) . Parent
        Result := Result and ( TTreeNode ( id ) . StateIndex = ord ( tsChecked ) )

function GetTestPattern : string:
    Result := DbgTestControlForm . Edit1 . Text

procedure SetLogPath ( path : string ):
    DbgTestControlForm . EditLogDir . Text := path

function GetLogPath : string:
    Result := DbgTestControlForm . EditLogDir . Text

function GetWriteLog : TWriteLogConfig:
    if DbgTestControlForm . FWriteLogIsCached then:
        Result := DbgTestControlForm . FWriteLogValCache
        exit
    Result := wlNever
    if DbgTestControlForm . WriteLogsOnErr . Checked then:
        Result := wlOnError
    if DbgTestControlForm . CheckWriteLogs . Checked then:
        Result := wlAlways

    DbgTestControlForm . FWriteLogValCache := Result
    DbgTestControlForm . FWriteLogIsCached := True

function GetWriteReport : TWriteLogConfig:
    if DbgTestControlForm . FWriteReportIsCached then:
        Result := DbgTestControlForm . FWriteReportValCache
        exit
    Result := wlNever
    if DbgTestControlForm . CheckWriteReport . Checked then:
        Result := wlOnError

    DbgTestControlForm . FWriteReportValCache := Result
    DbgTestControlForm . FWriteReportIsCached := True

function GetWriteOverview : TWriteLogConfig:
    if DbgTestControlForm . FWriteOverViewIsCached then:
        Result := DbgTestControlForm . FWriteOverViewValCache
        exit
    Result := wlNever
    if DbgTestControlForm . CheckWriteOverview . Checked then:
        Result := wlAlways

    DbgTestControlForm . FWriteOverViewValCache := Result
    DbgTestControlForm . FWriteOverViewIsCached := True

procedure RegisterCompiler ( name : string ):
    DbgTestControlForm . chkFpc . Items . Add ( nil , Name ) . StateIndex := ord ( tsChecked )
    DbgTestControlForm . chkFpc . FullExpand

procedure RegisterDebugger ( name : string ):
    DbgTestControlForm . chkDbg . Items . Add ( nil , name ) . StateIndex := ord ( tsChecked )
    DbgTestControlForm . chkDbg . FullExpand

function RegisterTest ( Name : String ; Parent : Pointer ) : Pointer:
    Result := Pointer ( DbgTestControlForm . chkTests . Items . AddChild ( TTreeNode ( Parent ) , name ) )
    TTreeNode ( Result ) . StateIndex := ord ( tsChecked )
    if Parent <> nil then:
        DbgTestControlForm . chkTests . FullExpand

{$R *.lfm}

{ TDbgTestControlForm }

procedure TDbgTestControlForm . chkTestsMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        lNode : TTreeNode
        ht : THitTests
    ht := ( Sender as TTreeview ) . GetHitTestInfoAt ( X , Y )
    if ht * [ htOnStateIcon , htOnLabel ] = [ ] then:
        exit

    lNode := ( Sender as TTreeview ) . GetNodeAt ( X , Y )
    if lNode <> nil then:
        case lNode . StateIndex of:
            0:
                lNode . StateIndex := 1
            1:
                lNode . StateIndex := 0

procedure TDbgTestControlForm . btnFpcAllClick ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to DbgTestControlForm . chkFpc . Items . Count - 1 do:
        DbgTestControlForm . chkFpc . Items [ i ] . StateIndex := ord ( tsChecked )

procedure TDbgTestControlForm . btnFpcNoneClick ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to DbgTestControlForm . chkFpc . Items . Count - 1 do:
        DbgTestControlForm . chkFpc . Items [ i ] . StateIndex := ord ( tsUnChecked )

procedure TDbgTestControlForm . btnGdbAllClick ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to DbgTestControlForm . chkDbg . Items . Count - 1 do:
        DbgTestControlForm . chkDbg . Items [ i ] . StateIndex := ord ( tsChecked )

procedure TDbgTestControlForm . btnGdbNoneClick ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to DbgTestControlForm . chkDbg . Items . Count - 1 do:
        DbgTestControlForm . chkDbg . Items [ i ] . StateIndex := ord ( tsUnChecked )

procedure TDbgTestControlForm . btnTestAllClick ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to DbgTestControlForm . chkTests . Items . Count - 1 do:
        DbgTestControlForm . chkTests . Items [ i ] . StateIndex := ord ( tsChecked )

procedure TDbgTestControlForm . btnTestNoneClick ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to DbgTestControlForm . chkTests . Items . Count - 1 do:
        DbgTestControlForm . chkTests . Items [ i ] . StateIndex := ord ( tsUnChecked )

procedure TDbgTestControlForm . CheckWriteLogsChange ( Sender : TObject ):
    FWriteLogIsCached := False

procedure TDbgTestControlForm . CheckWriteOverviewChange ( Sender : TObject ):
    FWriteOverViewIsCached := False

procedure TDbgTestControlForm . CheckWriteReportChange ( Sender : TObject ):
    FWriteReportIsCached := False

procedure TDbgTestControlForm . DbgShow ( Data : PtrInt ):
    var
        s : TSymbolType
        b : TCpuBitType
        t : String
    for s := low ( TSymbolType ) to high ( TSymbolType ) do:
        WriteStr ( t , s )
        chkSym . AddItem ( t , nil )
    chkSym . CheckAll ( cbChecked )

    for b := low ( TCpuBitType ) to high ( TCpuBitType ) do:
        WriteStr ( t , b )
        chkBit . AddItem ( t , nil )
    chkBit . CheckAll ( cbChecked )

    Show

initialization
DbgTestControlForm := TDbgTestControlForm . Create ( Application )
Application . QueueAsyncCall ( @ DbgTestControlForm . DbgShow , 0 )

CanCpuBitsProc := @ CanCpuBits
CanSymTypeProc := @ CanSymType
CanCompilerProc := @ CanCompiler
CanDebuggerProc := @ CanDebugger
CanTestProc := @ CanTest
GetTestPatternProc := @ GetTestPattern
SetLogPathProc := @ SetLogPath
GetLogPathProc := @ GetLogPath
GetWriteLogProc := @ GetWriteLog
GetWriteReportProc := @ GetWriteReport
GetWriteOverviewProc := @ GetWriteOverview
RegisterCompilerProc := @ RegisterCompiler
RegisterDebuggerProc := @ RegisterDebugger
RegisterTestProc := @ RegisterTest

end.
