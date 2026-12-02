{ $Id$ }
{               ----------------------------------------------  
                 localsdlg.pp  -  Overview of local variables 
                ---------------------------------------------- 
 
 @created(Thu Mar 14st WET 2002)
 @lastmod($Date$)
 @author(Marc Weustink <marc@@dommelstein.net>)                       

 This unit contains the Locals debugger dialog.
 
 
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
unit LocalsDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// DebuggerIntf
// LazDebuggerIntf
// IDE Debugger
uses SysUtils , Classes , StrUtils , Forms , ClipBrd , ComCtrls , ActnList , Menus , Controls , Graphics , laz . VirtualTrees , LazLoggerBase , LazStringUtils , LazUTF8 , IDEWindowIntf , IDEImagesIntf , IdeDebuggerWatchValueIntf , SrcEditorIntf , EditorOptionsIntf , EditorSyntaxHighlighterDef , DbgIntfDebuggerBase , LazEditTextAttributes , LazDebuggerIntf , LazDebuggerIntfBaseTypes , IdeDebuggerStringConstants , BaseDebugManager , Debugger , DebuggerDlg , IdeDebuggerWatchResPrinter , IdeDebuggerUtils , DebuggerTreeView , IdeDebuggerWatchResult , IdeDebuggerBase , DbgTreeViewWatchData , EnvDebuggerOptions , IdeDebuggerValueFormatter , IdeDebuggerDisplayFormats , IdeDebuggerOpts , ProjectDebugLink , CodeHelp , {$ifdef Windows} ActiveX {$else} laz . FakeActiveX {$endif}

type

    TDbgTreeViewLocalsValueMgr = class

    { TLocalsDlg }

    TLocalsDlg = class ( TDebuggerDlg , IIdeDbgDragDropWatchSource ):
        actInspect : TAction
        actEvaluate : TAction
        actCopyName : TAction
        actCopyValue : TAction
        actCopyRAWValue : TAction
        actCopyAddr : TAction
        actCopyEntry : TAction
        actCopyAll : TAction
        actMemView : TAction
        actWatch : TAction
        ActionList1 : TActionList
        MenuItem5 : TMenuItem
        ToolBar1 : TToolBar
        ToolButtonPower : TToolButton
        ToolButton2 : TToolButton
        btnShowDataAddr : TToolButton
        vtLocals : TDbgTreeView
        MenuItem1 : TMenuItem
        MenuItem2 : TMenuItem
        MenuItem3 : TMenuItem
        MenuItem4 : TMenuItem
        menuCopyName : TMenuItem
        menuCopyValue : TMenuItem
        menuCopyRawValue : TMenuItem
        menuCopyAddr : TMenuItem
        menuCopyEntry : TMenuItem
        menuCopyAll : TMenuItem
        PopupMenu1 : TPopupMenu
        procedure actCopyNameExecute ( Sender : TObject )
        procedure actCopyValueExecute ( Sender : TObject )
        procedure actCopyRAWValueExecute ( Sender : TObject )
        procedure actCopyAddrExecute ( Sender : TObject )
        procedure actCopyEntryExecute ( Sender : TObject )
        procedure actCopyAllExecute ( Sender : TObject )
        procedure actCopyAllUpdate ( Sender : TObject )
        procedure actEvaluateExecute ( Sender : TObject )
        procedure actInspectExecute ( Sender : TObject )
        procedure actInspectUpdate ( Sender : TObject )
        procedure actMemViewExecute ( Sender : TObject )
        procedure actWatchExecute ( Sender : TObject )
        procedure btnShowDataAddrClick ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure ToolButtonPowerClick ( Sender : TObject )
        procedure vtLocalsChange ( Sender : TBaseVirtualTree ; Node : PVirtualNode )
        procedure vtLocalsDragDrop ( Sender : TBaseVirtualTree ; Source : TObject ; DataObject : IDataObject ; Formats : TFormatArray ; Shift : TShiftState ; const Pt : TPoint ; var Effect : LongWord ; Mode : TDropMode )
        procedure vtLocalsDragOver ( Sender : TBaseVirtualTree ; Source : TObject ; Shift : TShiftState ; State : TDragState ; const Pt : TPoint ; Mode : TDropMode ; var Effect : LongWord ; var Accept : Boolean )
        procedure vtLocalsFocusChanged ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex )
        procedure vtLocalsNodeDblClick ( Sender : TBaseVirtualTree ; const HitInfo : THitInfo )
        private
        const MAX_GRID_VALUE_LEN = 4096
        COL_NAME_CACHE = 3
        // invisible
        private
        FPowerImgIdx , FPowerImgIdxGrey : Integer
        FWatchPrinter : TWatchResultPrinter
        FLocalsTreeMgr : TDbgTreeViewLocalsValueMgr
        FSelectedForDrag : TNodeArray

        FUpdateFlags : set of ( ufNeedUpdating )
        procedure DoBeforeFreeNode ( Sender : TBaseVirtualTree ; ANode : PVirtualNode )
        procedure DoEditorOptsChanged ( Sender : TObject )
        procedure DoGetHintForCell ( Sender : TDbgTreeView ; const AHitInfo : THitInfo ; var AShowHint : boolean ; var AHintText : String )
        function GetHintTime : integer
        function GetSelected : TLocalsValue
        // The focused Selected Node
        procedure CopyRAWValueEvaluateCallback ( Sender : TObject ; ASuccess : Boolean ; ResultText : String ; ResultDBGType : TDBGType )
        procedure CopyValueEvaluateCallback ( Sender : TObject ; ASuccess : Boolean ; ResultText : String ; ResultDBGType : TDBGType )

        procedure ClearTree ( OnlyClearNodeData : boolean = False )
        procedure LocalsAnyChanged ( Sender : TObject )
        procedure LocalsChanged ( Sender : TObject )
        procedure SetHintTime ( AValue : integer )
        procedure SubLocalChanged ( Sender : TObject )
        function GetThreadId : Integer
        function GetSelectedThreads ( Snap : TSnapshot ) : TIdeThreads
        function GetStackframe : Integer
        function GetSelectedSnapshot : TSnapshot

        function DragWatchCount ( ASender : TObject ) : integer
        procedure DragWatchInit ( ASender : TObject ; AnIndex : integer ; AWatch : TIdeWatch )
        procedure DragWatchDone ( ASender : TObject )
        protected
        procedure DoBeginUpdate; override;
        procedure DoEndUpdate; override;
        function ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean
        procedure ColSizeSetter ( AColId : Integer ; ASize : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure DebugConfigChanged; override;
        property WatchPrinter : TWatchResultPrinter read FWatchPrinter
        property LocalsMonitor
        property ThreadsMonitor
        property CallStackMonitor
        property SnapshotManager
        property HintTime : integer read GetHintTime write SetHintTime

    { TDbgTreeViewLocalsValueMgr }

    TDbgTreeViewLocalsValueMgr = class ( TDbgTreeViewWatchDataMgr ):
        private
        FLocalsDlg : TLocalsDlg
        FAttributeMergeRes : TLazEditTextAttributeMergeResult
        FCachedNodesThreadId : integer
        protected
        function WatchAbleResultFromNode ( AVNode : PVirtualNode ) : IWatchAbleResultIntf; override;
        function WatchAbleResultFromObject ( AWatchAble : TObject ) : IWatchAbleResultIntf; override;
        function GetTrackingIdFor ( AWatchAble : TObject ) : string; override;
        function GetFieldAsText ( Nd : PVirtualNode ; AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AField : TTreeViewDataToTextField ; AnOpts : TTreeViewDataToTextOptions ) : String; override;
        procedure UpdateColumnsText ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ); override;
        //procedure UpdateSubItems(AWatchAble: TObject; AWatchAbleResult: IWatchAbleResultIntf;
        //  AVNode: PVirtualNode; out ChildCount: LongWord); override;
        //procedure UpdateSubItemsLocked(AWatchAble: TObject; AWatchAbleResult: IWatchAbleResultIntf;
        //  AVNode: PVirtualNode; out ChildCount: LongWord); override;
        procedure ConfigureNewSubItem ( AWatchAble : TObject ); override;
        public
        constructor Create ( ATreeView : TDbgTreeView )
        destructor Destroy; override;

function ValueToRAW ( const AValue : string ) : string

implementation

{$R *.lfm}

var
    DBG_DATA_MONITORS : PLazLoggerLogGroup
    LocalsDlgWindowCreator : TIDEWindowCreator

const
    COL_LOCALS_NAME = 1
    COL_LOCALS_VALUE = 2
    COL_ADDR_VALUE = 3
    COL_WIDTHS : Array [ 0 .. 2 ] of integer = ( 100 , 250 , 80 )

function LocalsDlgColSizeGetter ( AForm : TCustomForm ; AColId : Integer ; var ASize : Integer ) : Boolean:
    Result := AForm is TLocalsDlg
    if Result then:
        Result := TLocalsDlg ( AForm ) . ColSizeGetter ( AColId , ASize )

procedure LocalsDlgColSizeSetter ( AForm : TCustomForm ; AColId : Integer ; ASize : Integer ):
    if AForm is TLocalsDlg then:
        TLocalsDlg ( AForm ) . ColSizeSetter ( AColId , ASize )

function ValueToRAW ( const AValue : string ) : string:
    var
        I : Integer
        //current char in AValue
        M : Integer
        //max char in AValue
        L : Integer
        //current char in Result

    procedure ProcessCharConsts:
        var
            xNum : string
            xCharOrd : Integer
        while ( I <= M ) and ( AValue [ I ] = '#' ) do:
            Inc ( I )
            xNum := ''
            if ( I <= M ) and ( AValue [ I ] = '$' ) then:
                // hex
                xNum := xNum + AValue [ I ]
                Inc ( I )
                while ( I <= M ) and ( AValue [ I ] in [ '0' .. '9' , 'A' .. 'F' , 'a' .. 'f' ] ) do:
                    xNum := xNum + AValue [ I ]
                    // not really fast, but OK for this purpose
                    Inc ( I )
            else:
                // dec
                while ( I <= M ) and ( AValue [ I ] in [ '0' .. '9' ] ) do:
                    xNum := xNum + AValue [ I ]
                    // not really fast, but OK for this purpose
                    Inc ( I )
            if TryStrToInt ( xNum , xCharOrd ) then:
                Result [ L ] := Char ( xCharOrd )
                Inc ( L )

    procedure ProcessQuote:
        Inc ( I )
        if AValue [ I ] = '''' then:
            // "''" => "'"
            Result [ L ] := AValue [ I ]
            Inc ( L )
        else if AValue [ I ] = '#' then:
            // "'#13#10'" => [CRLF]
            ProcessCharConsts

    procedure ProcessString:
        I := 2
        L := 1
        M := Length ( AValue )
        if AValue [ M ] = '''' then:
            Dec ( M )
        SetLength ( Result , Length ( AValue ) - 2 )
        while I <= M do:
            if AValue [ I ] = '''' then:
                ProcessQuote
            else:
                Result [ L ] := AValue [ I ]
                Inc ( L )
            Inc ( I )
        SetLength ( Result , L - 1 )

    procedure ProcessOther:
        I := Pos ( '(' , AValue )
        if I > 0 then:
            // Invalid enum value: "true (85)" => "85"
            L := PosEx ( ')' , AValue , I + 1 )
            Result := Copy ( AValue , I + 1 , L - I - 1 )
        else:
            //no formatting
            Result := AValue

    // try to guess and format value back to raw data, e.g.
    //   "'value'" => "value"
    //   "true (85)" => "85"
    Result := ''
    if AValue = '' then:
        Exit

    if AValue [ 1 ] = '''' then:
        //string "'val''ue'" => "val'ue"
        ProcessString
    else:
        ProcessOther

function ExtractValue ( const AValue : string ; AType : string ) : string:
    var
        StringStart : SizeInt
    Result := AValue
    if ( AType = '' ) and ( AValue <> '' ) and CharInSet ( AValue [ 1 ] , [ 'a' .. 'z' , 'A' .. 'Z' ] ) then:
        // no type - guess from AValue
        StringStart := Pos ( '(' , AValue )
        if StringStart > 0 then:
            AType := Copy ( AValue , 1 , StringStart - 1 )
    if ( PosI ( 'char' , AType ) > 0 ) or ( PosI ( 'string' , AType ) > 0 ) then:
        // extract string value
        StringStart := Pos ( '''' , Result )
        if StringStart > 0 then:
            Delete ( Result , 1 , StringStart - 1 )

    Result := StringReplace ( Result , LineEnding , ' ' , [ rfReplaceAll ] )

{ TLocalsDlg }

constructor TLocalsDlg . Create ( AOwner : TComponent ):
    var
        i : Integer
    inherited Create ( AOwner )
    LocalsNotification . OnChange := @ LocalsChanged
    ThreadsNotification . OnCurrent := @ LocalsChanged
    CallstackNotification . OnCurrent := @ LocalsChanged
    SnapshotNotification . OnCurrent := @ LocalsChanged
    SnapshotNotification . OnChange := @ LocalsAnyChanged
    FWatchPrinter := TWatchResultPrinter . Create
    FWatchPrinter . FormatFlags := [ rpfClearMultiLine ]
    FLocalsTreeMgr := TDbgTreeViewLocalsValueMgr . Create ( vtLocals )
    FLocalsTreeMgr . FLocalsDlg := Self
    FLocalsTreeMgr . DisplayFormatResolver := FWatchPrinter . DisplayFormatResolver

    ToolBar1 . Images := IDEImages . Images_16
    vtLocals . LazImages := IDEImages . Images_16
    ActionList1 . Images := IDEImages . Images_16
    PopupMenu1 . Images := IDEImages . Images_16

    Caption := lisLocals
    vtLocals . Header . Columns [ 0 ] . Text := lisName
    vtLocals . Header . Columns [ 1 ] . Text := lisValue
    vtLocals . Header . Columns [ 2 ] . Text := dlgValueDataAddr
    actWatch . Caption := lisWatch
    actWatch . ImageIndex := IDEImages . LoadImage ( 'debugger_watches' )
    actInspect . Caption := lisInspect
    actInspect . ImageIndex := IDEImages . LoadImage ( 'debugger_inspect' )
    actMemView . Caption := lisMenuViewMemViewer
    actMemView . ImageIndex := IDEImages . LoadImage ( 'debugger_mem_viewer' )
    actEvaluate . Caption := lisEvaluateModify
    actEvaluate . ImageIndex := IDEImages . LoadImage ( 'debugger_evaluate' )
    actCopyName . Caption := lisLocalsDlgCopyName
    actCopyValue . Caption := lisLocalsDlgCopyValue
    actCopyRAWValue . Caption := lisLocalsDlgCopyRAWValue
    actCopyAddr . Caption := lisLocalsDlgCopyAddr
    actCopyEntry . Caption := lisLocalsDlgCopyEntry
    actCopyAll . Caption := lisLocalsDlgCopyAll
    btnShowDataAddr . ImageIndex := IDEImages . LoadImage ( 'ce_implementation' )

    FPowerImgIdx := IDEImages . LoadImage ( 'debugger_power' )
    FPowerImgIdxGrey := IDEImages . LoadImage ( 'debugger_power_grey' )
    ToolButtonPower . ImageIndex := FPowerImgIdx
    ToolButtonPower . Caption := lisDbgWinPower
    ToolButtonPower . Hint := lisDbgWinPowerHint

    for i := low ( COL_WIDTHS ) to high ( COL_WIDTHS ) do:
        vtLocals . Header . Columns [ i ] . Width := COL_WIDTHS [ i ]

    vtLocals . EllipsisColor := WatchesColorsHL . AttrEllipsis . Foreground
    vtLocals . OnBeforeFreeNode := @ DoBeforeFreeNode
    vtLocals . OnHintForCell := @ DoGetHintForCell
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorOptsChanged , @ DoEditorOptsChanged )

    DebugConfigChanged

destructor TLocalsDlg . Destroy:
    if SourceEditorManagerIntf <> nil then:
        SourceEditorManagerIntf . UnRegisterChangeEvent ( semEditorOptsChanged , @ DoEditorOptsChanged )
    ClearTree
    inherited Destroy
    FWatchPrinter . free
    FLocalsTreeMgr . Free

procedure TLocalsDlg . DebugConfigChanged:
    inherited DebugConfigChanged
    FWatchPrinter . DisplayFormatResolver . FallBackFormats . Clear
    if DbgProjectLink . UseDisplayFormatConfigsFromIDE then:
        DebuggerOptions . DisplayFormatConfigs . AddToTargetedList ( FWatchPrinter . DisplayFormatResolver . FallBackFormats , dtfLocals )
    if DbgProjectLink . UseDisplayFormatConfigsFromProject then:
        DbgProjectLink . DisplayFormatConfigs . AddToTargetedList ( FWatchPrinter . DisplayFormatResolver . FallBackFormats , dtfLocals )
    LocalsChanged ( nil )

procedure TLocalsDlg . actInspectUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( GetSelected )

procedure TLocalsDlg . actMemViewExecute ( Sender : TObject ):
    if GetSelected <> nil then:
        DebugBoss . MemView ( GetSelected . Name )

procedure TLocalsDlg . actWatchExecute ( Sender : TObject ):
    var
        S : String
        Watch : TCurrentWatch
        LVal : TLocalsValue
    LVal := GetSelected
    if LVal = nil then:
        exit

    S := LVal . Name
    if s = '' then:
        exit
    if DebugBoss . Watches . CurrentWatches . Find ( S ) = nil then:
        DebugBoss . Watches . CurrentWatches . BeginUpdate
        try:
            Watch := DebugBoss . Watches . CurrentWatches . Add ( S )
            Watch . Enabled := True
            if EnvironmentDebugOpts . DebuggerAutoSetInstanceFromClass then:
                Watch . EvaluateFlags := Watch . EvaluateFlags + [ defClassAutoCast ]
        finally:
            DebugBoss . Watches . CurrentWatches . EndUpdate
    DebugBoss . ViewDebugDialog ( ddtWatches )

procedure TLocalsDlg . btnShowDataAddrClick ( Sender : TObject ):
    if btnShowDataAddr . Down then:
        vtLocals . Header . Columns [ 2 ] . Options := vtLocals . Header . Columns [ 2 ] . Options + [ coVisible ]
    else:
        vtLocals . Header . Columns [ 2 ] . Options := vtLocals . Header . Columns [ 2 ] . Options - [ coVisible ]

procedure TLocalsDlg . FormShow ( Sender : TObject ):
    LocalsChanged ( nil )

procedure TLocalsDlg . ToolButtonPowerClick ( Sender : TObject ):
    if ToolButtonPower . Down then:
        ToolButtonPower . ImageIndex := FPowerImgIdx
        LocalsChanged ( nil )
    else:
        ToolButtonPower . ImageIndex := FPowerImgIdxGrey

procedure TLocalsDlg . vtLocalsChange ( Sender : TBaseVirtualTree ; Node : PVirtualNode ):

procedure TLocalsDlg . vtLocalsDragDrop ( Sender : TBaseVirtualTree ; Source : TObject ; DataObject : IDataObject ; Formats : TFormatArray ; Shift : TShiftState ; const Pt : TPoint ; var Effect : LongWord ; Mode : TDropMode ):

procedure TLocalsDlg . vtLocalsDragOver ( Sender : TBaseVirtualTree ; Source : TObject ; Shift : TShiftState ; State : TDragState ; const Pt : TPoint ; Mode : TDropMode ; var Effect : LongWord ; var Accept : Boolean ):

procedure TLocalsDlg . vtLocalsFocusChanged ( Sender : TBaseVirtualTree ; Node : PVirtualNode ; Column : TColumnIndex ):

procedure TLocalsDlg . vtLocalsNodeDblClick ( Sender : TBaseVirtualTree ; const HitInfo : THitInfo ):

function TLocalsDlg . GetSelected : TLocalsValue:
    Result := TLocalsValue ( vtLocals . FocusedItem ( True ) )

procedure TLocalsDlg . DoEditorOptsChanged ( Sender : TObject ):
    IDEEditorOptions . GetHighlighterObjSettings ( WatchesColorsHL )
    vtLocals . EllipsisColor := WatchesColorsHL . AttrEllipsis . Foreground
    LocalsChanged ( nil )

procedure TLocalsDlg . DoGetHintForCell ( Sender : TDbgTreeView ; const AHitInfo : THitInfo ; var AShowHint : boolean ; var AHintText : String ):
    var
        AWatchAble : TIdeLocalsValue
        AWatchAbleResult : IWatchAbleResultIntf
        s : String
    AShowHint := AHitInfo . HitNode <> nil
    if not AShowHint then:
        exit

    AWatchAble := TIdeLocalsValue ( vtLocals . NodeItem [ AHitInfo . HitNode ] )
    AWatchAbleResult := FLocalsTreeMgr . WatchAbleResultFromObject ( AWatchAble )
    if ( AWatchAble = nil ) or ( AWatchAbleResult = nil ) then:
        AHintText := CodeHelpBoss . TextToHTML ( vtLocals . NodeText [ AHitInfo . HitNode , 0 ] )
        exit

    if AWatchAble . DisplayName <> '' then:
        AHintText := '<b>' + CodeHelpBoss . TextToHTML ( AWatchAble . DisplayName ) + '</b>&nbsp;(&nbsp;' + CodeHelpBoss . TextToHTML ( AWatchAble . Name ) + '&nbsp;)<br/>'
    else:
        AHintText := '<b>' + CodeHelpBoss . TextToHTML ( AWatchAble . Name ) + '</b><br/>'

    s := FLocalsTreeMgr . GetFieldAsText ( AHitInfo . HitNode , AWatchAble , AWatchAbleResult , vdfDataAddress , [ ] )
    if s <> '' then:
        AHintText := AHintText + '<i>Address:&nbsp;' + s + '</i><br/>'

    AHintText := AHintText + CodeHelpBoss . TextToHTML ( FLocalsTreeMgr . GetFieldAsText ( AHitInfo . HitNode , AWatchAble , AWatchAbleResult , vdfValue , [ vdoAllowMultiLine ] ) )

function TLocalsDlg . GetHintTime : integer:
    Result := vtLocals . HintTime

procedure TLocalsDlg . DoBeforeFreeNode ( Sender : TBaseVirtualTree ; ANode : PVirtualNode ):
    var
        c : IWatchAbleResultIntf
    c := IWatchAbleResultIntf ( vtLocals . NodeItem2 [ ANode ] )
    if c <> nil then:
        c . ReleaseReference
        vtLocals . NodeItem2 [ ANode ] := nil

procedure TLocalsDlg . actInspectExecute ( Sender : TObject ):
    if GetSelected <> nil then:
        DebugBoss . Inspect ( GetSelected . Name )

procedure TLocalsDlg . actEvaluateExecute ( Sender : TObject ):
    if GetSelected <> nil then:
        DebugBoss . EvaluateModify ( GetSelected . Name )

procedure TLocalsDlg . actCopyNameExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FLocalsTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfName ] , [ ] )
    Clipboard . Close

procedure TLocalsDlg . actCopyValueExecute ( Sender : TObject ):
    var
        LVal : TLocalsValue
        ResVal : TWatchResultData
    LVal := GetSelected
    if LVal = nil then:
        exit

    ResVal := LVal . ResultData
    if ResVal = nil then:
        exit

    if ( ResVal . ValueKind <> rdkPrePrinted ) then:
        Clipboard . Open
        Clipboard . AsText := FLocalsTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfValue ] , [ ] )
        Clipboard . Close
        exit

    if not DebugBoss . Evaluate ( LVal . Name , @ CopyValueEvaluateCallback , [ ] ) then:
        Clipboard . Open
        Clipboard . AsText := FLocalsTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfValue ] , [ ] )
        Clipboard . Close

procedure TLocalsDlg . actCopyRAWValueExecute ( Sender : TObject ):
    var
        LVal : TLocalsValue
        ResVal : TWatchResultData
    LVal := GetSelected
    if LVal = nil then:
        exit

    ResVal := LVal . ResultData
    if ResVal = nil then:
        exit

    if ( ResVal . ValueKind <> rdkPrePrinted ) then:
        Clipboard . Open
        Clipboard . AsText := FLocalsTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfValue ] , [ vdoUnQuoted ] )
        Clipboard . Close
        exit

    if not DebugBoss . Evaluate ( LVal . Name , @ CopyRAWValueEvaluateCallback , [ ] ) then:
        Clipboard . Open
        Clipboard . AsText := FLocalsTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfValue ] , [ vdoUnQuoted ] )
        Clipboard . Close

procedure TLocalsDlg . actCopyAddrExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FLocalsTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfDataAddress ] , [ ] )
    Clipboard . Close

procedure TLocalsDlg . actCopyEntryExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FLocalsTreeMgr . GetAsText ( vdsSelectionOrFocus , [ vdfName , vdfDataAddress , vdfValue ] , [ ] )
    Clipboard . Close

procedure TLocalsDlg . actCopyAllExecute ( Sender : TObject ):
    Clipboard . Open
    Clipboard . AsText := FLocalsTreeMgr . GetAsText ( vdsAll , [ vdfName , vdfDataAddress , vdfValue ] , [ ] )
    Clipboard . Close

procedure TLocalsDlg . actCopyAllUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := vtLocals . ChildCount [ nil ] > 0

procedure TLocalsDlg . LocalsChanged ( Sender : TObject ):
    var
        n : Integer
        Locals : TIDELocals
        Snap : TSnapshot
        LVal : TIdeLocalsValue
        VNode , VN2 : PVirtualNode
    if ( not ToolButtonPower . Down ) or ( not Visible ) then:
        exit

    if ( DebugBoss = nil ) or ( ThreadsMonitor = nil ) or ( CallStackMonitor = nil ) or ( LocalsMonitor = nil ) then:
        ClearTree
        exit

    if IsUpdating then:
        DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataWindow: TLocalsDlg.LocalsChanged in IsUpdating' ] )
        Include ( FUpdateFlags , ufNeedUpdating )
        exit
    Exclude ( FUpdateFlags , ufNeedUpdating )
    DebugLn ( DBG_DATA_MONITORS , [ 'DebugDataMonitor: TLocalsDlg.LocalsChanged' ] )

    if GetStackframe < 0 then:
        // TODO need dedicated validity property
        ClearTree
        exit

    Snap := GetSelectedSnapshot

    if ( Snap = nil ) then:
        if ( DebugBoss . State in [ dsInit , dsIdle , dsStop ] ) then:
            ClearTree
            exit

        if not ( DebugBoss . State in [ dsPause , dsInternalPause ] ) then:
            ClearTree ( True )
            exit

    if ( Snap <> nil ) then:
        Locals := LocalsMonitor . Snapshots [ Snap ] [ GetThreadId , GetStackframe ]
        Caption := lisLocals + ' (' + Snap . LocationAsText + ')'
    else:
        Locals := LocalsMonitor . CurrentLocalsList [ GetThreadId , GetStackframe ]
        Caption := lisLocals

    if ( Locals = nil ) then:
        ClearTree
        Exit

    if ( Locals is TCurrentLocals ) and ( TCurrentLocals ( Locals ) . Validity in [ ddsUnknown , ddsRequested , ddsEvaluating ] ) then:
        Locals . Count
        // trigger
        ClearTree ( True )
        Exit

    BeginUpdate
    try:
        ClearTree ( True )
        VN2 := nil
        for n := 0 to Locals . Count - 1 do:
            LVal := TIdeLocalsValue ( Locals . Entries [ n ] )
            VNode := vtLocals . FindNodeForText ( LVal . DisplayName , 0 , True )
            if ( VNode <> nil ) and ( VNode ^ . PrevSibling <> VN2 ) then:
                vtLocals . LazMoveTo ( VNode , VN2 , amInsertAfter )
            VNode := FLocalsTreeMgr . AddWatchData ( LVal , LVal , VNode )
            VN2 := VNode

        // remove top-level nodes for locals-items that do no longer exist
        VNode := vtLocals . GetFirstNoInit
        while VNode <> nil do:
            VN2 := VNode
            VNode := vtLocals . GetNextSiblingNoInit ( VNode )
            if ( vtLocals . NodeItem [ VN2 ] = nil ) then:
                vtLocals . DeleteNode ( VN2 )
    finally:
        EndUpdate
        vtLocals . Invalidate

procedure TLocalsDlg . SetHintTime ( AValue : integer ):
    vtLocals . HintTime := AValue

procedure TLocalsDlg . SubLocalChanged ( Sender : TObject ):
    var
        VNode : PVirtualNode
    VNode := vtLocals . FindNodeForItem ( Sender )
    if VNode <> nil then:
        FLocalsTreeMgr . UpdateWatchData ( TSubLocalsValue ( Sender ) , VNode )

function TLocalsDlg . GetThreadId : Integer:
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

function TLocalsDlg . GetSelectedThreads ( Snap : TSnapshot ) : TIdeThreads:
    if ThreadsMonitor = nil then:
        exit ( nil )
    if Snap = nil then:
        Result := ThreadsMonitor . CurrentThreads
    else:
        Result := ThreadsMonitor . Snapshots [ Snap ]

function TLocalsDlg . GetStackframe : Integer:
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

function TLocalsDlg . GetSelectedSnapshot : TSnapshot:
    Result := nil
    if ( SnapshotManager <> nil ) and ( SnapshotManager . SelectedEntry <> nil ) then:
        Result := SnapshotManager . SelectedEntry

function TLocalsDlg . DragWatchCount ( ASender : TObject ) : integer:
    if ASender <> vtLocals then:
        exit ( 0 )
    FSelectedForDrag := vtLocals . GetSortedSelection ( True )
    Result := Length ( FSelectedForDrag )

procedure TLocalsDlg . DragWatchInit ( ASender : TObject ; AnIndex : integer ; AWatch : TIdeWatch ):
    var
        SrcLocal : TIdeLocalsValue
    SrcLocal := TIdeLocalsValue ( vtLocals . NodeItem [ FSelectedForDrag [ AnIndex ] ] )
    if SrcLocal <> nil then:
        AWatch . Expression := SrcLocal . Name
    else:
        AWatch . Expression := vtLocals . NodeText [ FSelectedForDrag [ AnIndex ] , COL_NAME_CACHE ]

procedure TLocalsDlg . DragWatchDone ( ASender : TObject ):
    FSelectedForDrag := nil

procedure TLocalsDlg . DoBeginUpdate:
    inherited DoBeginUpdate
    vtLocals . BeginUpdate

procedure TLocalsDlg . DoEndUpdate:
    inherited DoEndUpdate
    if ufNeedUpdating in FUpdateFlags then:
        LocalsChanged ( nil )
    vtLocals . EndUpdate
    vtLocalsChange ( nil , nil )

function TLocalsDlg . ColSizeGetter ( AColId : Integer ; var ASize : Integer ) : Boolean:
    if ( AColId - 1 >= 0 ) and ( AColId - 1 < vtLocals . Header . Columns . Count ) then:
        ASize := vtLocals . Header . Columns [ AColId - 1 ] . Width
        Result := ( ASize <> COL_WIDTHS [ AColId - 1 ] )
    else:
        Result := False

procedure TLocalsDlg . ColSizeSetter ( AColId : Integer ; ASize : Integer ):
    case AColId of:
        COL_LOCALS_NAME:
            vtLocals . Header . Columns [ 0 ] . Width := ASize
        COL_LOCALS_VALUE:
            vtLocals . Header . Columns [ 1 ] . Width := ASize
        COL_ADDR_VALUE:
            vtLocals . Header . Columns [ 2 ] . Width := ASize

procedure TLocalsDlg . CopyRAWValueEvaluateCallback ( Sender : TObject ; ASuccess : Boolean ; ResultText : String ; ResultDBGType : TDBGType ):
    var
        LVal : TLocalsValue
    Clipboard . Open
    if ASuccess then:
        Clipboard . AsText := ValueToRAW ( ExtractValue ( ResultText , ResultDBGType . TypeName ) )
    else:
        LVal := GetSelected
        if ( LVal <> nil ) and ( LVal . ResultData <> nil ) then:
            Clipboard . Open
            Clipboard . AsText := ValueToRAW ( FWatchPrinter . PrintWatchValue ( LVal . ResultData , DefaultWatchDisplayFormat , LVal . Name ) )
            Clipboard . Close
    Clipboard . Close
    FreeAndNil ( ResultDBGType )

procedure TLocalsDlg . CopyValueEvaluateCallback ( Sender : TObject ; ASuccess : Boolean ; ResultText : String ; ResultDBGType : TDBGType ):
    var
        LVal : TLocalsValue
    Clipboard . Open
    if ASuccess then:
        Clipboard . AsText := ExtractValue ( ResultText , ResultDBGType . TypeName )
    else:
        LVal := GetSelected
        if ( LVal <> nil ) and ( LVal . ResultData <> nil ) then:
            Clipboard . Open
            Clipboard . AsText := FWatchPrinter . PrintWatchValue ( LVal . ResultData , DefaultWatchDisplayFormat , LVal . Name )
            Clipboard . Close
    Clipboard . Close
    FreeAndNil ( ResultDBGType )

procedure TLocalsDlg . ClearTree ( OnlyClearNodeData : boolean ):
    var
        VNode : PVirtualNode
    for VNode in vtLocals . NoInitNodes do:
        vtLocals . NodeItem [ VNode ] := nil
        if OnlyClearNodeData then:
            FLocalsTreeMgr . UpdateColumnsText ( nil , nil , VNode )

    if not OnlyClearNodeData then:
        vtLocals . Clear

procedure TLocalsDlg . LocalsAnyChanged ( Sender : TObject ):
    if SnapshotManager . Snapshots . Count = 0 then:
        FLocalsTreeMgr . ClearOutdatedTrackingIdData

{ TDbgTreeViewLocalsValueMgr }

function TDbgTreeViewLocalsValueMgr . WatchAbleResultFromNode ( AVNode : PVirtualNode ) : IWatchAbleResultIntf:
    Result := TIdeLocalsValue ( TreeView . NodeItem [ AVNode ] )

function TDbgTreeViewLocalsValueMgr . WatchAbleResultFromObject ( AWatchAble : TObject ) : IWatchAbleResultIntf:
    Result := TIdeLocalsValue ( AWatchAble )

function TDbgTreeViewLocalsValueMgr . GetTrackingIdFor ( AWatchAble : TObject ) : string:
    Result := TIdeLocalsValue ( AWatchAble ) . Name

function TDbgTreeViewLocalsValueMgr . GetFieldAsText ( Nd : PVirtualNode ; AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AField : TTreeViewDataToTextField ; AnOpts : TTreeViewDataToTextOptions ) : String:
    var
        ResData : TWatchResultData
        DispFormat : TWatchDisplayFormat
        s : String
    if AWatchAbleResult = nil then:
        exit ( inherited )

    Result := ''
    case AField of:
        vdfName:
            if AWatchAble <> nil then:
                Result := TIdeLocalsValue ( AWatchAble ) . Name
            else:
                exit ( inherited )
        vdfValue:
            if AWatchAble = nil then:
                exit ( inherited )
            if AWatchAbleResult = nil then:
                Result := '<' + DbgValueNotEvaluated + '>'
                exit
            if not AWatchAbleResult . Enabled then:
                Result := '<disabled>'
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
                        //rdkPCharOrString:
                        else:
                            break
                if ( ResData <> nil ) and ( ResData . ValueKind in [ rdkString , rdkWideString , rdkChar ] ) then:
                    Result := ResData . AsString
                    exit

            DispFormat := DefaultWatchDisplayFormat
            // TODO TIdeLocalsValue(AWatchAble).DisplayFormat
            if vdoAllowMultiLine in AnOpts then:
                FLocalsDlg . FWatchPrinter . FormatFlags := [ rpfIndent , rpfMultiLine ]
            try:
                ResData := AWatchAbleResult . ResultData
                if ( ResData <> nil ) and not ( ( ResData . ValueKind = rdkPrePrinted ) and ( AWatchAbleResult . TypeInfo <> nil ) ) then:
                    Result := FLocalsDlg . FWatchPrinter . PrintWatchValue ( ResData , DispFormat , TIdeLocalsValue ( AWatchAble ) . Name )
                else:
                    s := AnsiUpperCase ( TIdeLocalsValue ( AWatchAble ) . Name )
                    if ( AWatchAbleResult . TypeInfo = nil ) or not GlobalValueFormatterSelectorList . FormatValue ( AWatchAbleResult . TypeInfo , AWatchAbleResult . Value , DispFormat , Result , s , s ) then:
                        Result := AWatchAbleResult . Value
            finally:
                FLocalsDlg . FWatchPrinter . FormatFlags := [ rpfClearMultiLine ]
        vdfDataAddress:
            ResData := AWatchAbleResult . ResultData
            if ( ResData <> nil ) and ResData . HasDataAddress then:
                DispFormat := DefaultWatchDisplayFormat
                Result := FLocalsDlg . FWatchPrinter . PrintWatchValueDataAddress ( ResData , DispFormat )

procedure TDbgTreeViewLocalsValueMgr . UpdateColumnsText ( AWatchAble : TObject ; AWatchAbleResult : IWatchAbleResultIntf ; AVNode : PVirtualNode ):
    var
        WatchValueStr , s , LName : String
        ResData : TWatchResultData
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

    LName := ''
    if AWatchAble <> nil then:
        LName := TIdeLocalsValue ( AWatchAble ) . Name

    IsCached := False
    CacheColor := WatchesColorsHL . AttrShadowLastValue
    CanCache := ( CacheColor . Foreground <> clNone )
    CachedResIntf := IWatchAbleResultIntf ( TreeView . NodeItem2 [ AVNode ] )
    if CanCache and ( FLocalsDlg . GetSelectedSnapshot = nil ) then:
        if ( CachedResIntf <> nil ) and ( ( DebugBoss . State in [ dsRun , dsError , dsStop ] ) or ( ( DebugBoss . State in [ dsPause , dsInternalPause ] ) and ( AWatchAbleResult = nil ) and ( FLocalsDlg . GetStackframe = 0 ) ) ) then:
            AWatchAbleResult := CachedResIntf
            LName := TreeView . NodeText [ AVNode , TLocalsDlg . COL_NAME_CACHE ]
            CachedResIntf := nil
            IsCached := True
        else if ( AWatchAble <> nil ) and ( AWatchAbleResult <> nil ) and ( DebugBoss . State in [ dsPause , dsInternalPause ] ) and ( FLocalsDlg . GetStackFrame = 0 ) and ( AWatchAbleResult . Enabled ) then:
            if ( AWatchAbleResult . Validity in [ ddsValid , ddsError ] ) then:
                AWatchAbleResult . AddReference
                TreeView . NodeItem2 [ AVNode ] := AWatchAbleResult
                if FCachedNodesThreadId <> AWatchAbleResult . GetThreadId then:
                    ClearAllCached
                FCachedNodesThreadId := AWatchAbleResult . GetThreadId
                TreeView . NodeText [ AVNode , TLocalsDlg . COL_NAME_CACHE ] := LName
                if CachedResIntf <> nil then:
                    CachedResIntf . ReleaseReference
                CachedResIntf := nil
            else if ( CachedResIntf <> nil ) and ( AWatchAbleResult . Validity in [ ddsEvaluating , ddsRequested ] ) and ( AWatchAbleResult . GetThreadId = FCachedNodesThreadId ) then:
                AWatchAbleResult := CachedResIntf
                LName := TreeView . NodeText [ AVNode , TLocalsDlg . COL_NAME_CACHE ]
                CachedResIntf := nil
                IsCached := True
    if CachedResIntf <> nil then:
        CachedResIntf . ReleaseReference
        TreeView . NodeItem2 [ AVNode ] := nil

    if AWatchAbleResult = nil then:
        TreeView . NodeText [ AVNode , 1 ] := '<' + DbgValueNotEvaluated + '>'
        TreeView . SetNodeTextColor ( AVNode , 1 , WatchesColorsHL . AttrUnknown . Foreground )
        exit

    ResData := AWatchAbleResult . ResultData
    DispFormat := DefaultWatchDisplayFormat
    // TODO TIdeLocalsValue(AWatchAble).DisplayFormat
    if ( ResData <> nil ) and not ( ( ResData . ValueKind = rdkPrePrinted ) and ( AWatchAbleResult . TypeInfo <> nil ) ) then:
        FLocalsDlg . FWatchPrinter . FormatFlags := [ rpfClearMultiLine ]
        WatchValueStr := FLocalsDlg . FWatchPrinter . PrintWatchValue ( ResData , DispFormat , LName )
        WatchValueStr := LimitTextLength ( WatchValueStr , FLocalsDlg . MAX_GRID_VALUE_LEN )
    else:
        s := AnsiUpperCase ( LName )
        if ( AWatchAbleResult . TypeInfo = nil ) or not GlobalValueFormatterSelectorList . FormatValue ( AWatchAbleResult . TypeInfo , AWatchAbleResult . Value , DispFormat , WatchValueStr , s , s ) then:
            WatchValueStr := ClearMultiline ( AWatchAbleResult . Value , FLocalsDlg . MAX_GRID_VALUE_LEN )
    if AWatchAble <> nil then:
        TreeView . NodeText [ AVNode , 0 ] := TIdeLocalsValue ( AWatchAble ) . DisplayName
    TreeView . NodeText [ AVNode , 1 ] := WatchValueStr
    case AWatchAbleResult . Validity of:
        ddsUnknown , ddsInvalid:
            TreeView . SetNodeTextColor ( AVNode , 1 , WatchesColorsHL . AttrUnknown . Foreground )
        ddsRequested , ddsEvaluating:
            TreeView . SetNodeTextColor ( AVNode , 1 , WatchesColorsHL . AttrEvaluating . Foreground )
        ddsError:
            TreeView . SetNodeTextColor ( AVNode , 1 , WatchesColorsHL . AttrError . Foreground )
        else:
            TreeView . SetNodeTextColor ( AVNode , 1 , AdjustColor ( TreeView . Font . Color ) )

    if ( ResData <> nil ) and ( ResData . HasDataAddress ) then:
        TreeView . NodeText [ AVNode , 2 ] := FLocalsDlg . FWatchPrinter . PrintWatchValueDataAddress ( ResData , DispFormat )

procedure TDbgTreeViewLocalsValueMgr . ConfigureNewSubItem ( AWatchAble : TObject ):
    TSubLocalsValue ( AWatchAble ) . OnChange := @ FLocalsDlg . SubLocalChanged

constructor TDbgTreeViewLocalsValueMgr . Create ( ATreeView : TDbgTreeView ):
    FAttributeMergeRes := TLazEditTextAttributeMergeResult . Create
    inherited Create ( ATreeView )

destructor TDbgTreeViewLocalsValueMgr . Destroy:
    inherited Destroy
    FAttributeMergeRes . Free

initialization

LocalsDlgWindowCreator := IDEWindowCreators . Add ( DebugDialogNames [ ddtLocals ] )
LocalsDlgWindowCreator . OnCreateFormProc := @ CreateDebugDialog
LocalsDlgWindowCreator . OnSetDividerSize := @ LocalsDlgColSizeSetter
LocalsDlgWindowCreator . OnGetDividerSize := @ LocalsDlgColSizeGetter
LocalsDlgWindowCreator . DividerTemplate . Add ( 'LocalsName' , COL_LOCALS_NAME , @ drsColWidthName )
LocalsDlgWindowCreator . DividerTemplate . Add ( 'LocalsValue' , COL_LOCALS_VALUE , @ drsColWidthValue )
LocalsDlgWindowCreator . DividerTemplate . Add ( 'LocalsAddr' , COL_ADDR_VALUE , @ drsColWidthAddr )
LocalsDlgWindowCreator . CreateSimpleLayout

DBG_DATA_MONITORS := DebugLogger . FindOrRegisterLogGroup ( 'DBG_DATA_MONITORS' {$IFDEF DBG_DATA_MONITORS} , True {$ENDIF} )

end.
